# Phase 1 M005 — Retention Policy Assignment Composite FK and Tenant Isolation

**Date:** 2026-11-17  
**Status:** SCHEMA HARDENING DRAFT — NOT OWNER-APPROVED / NOT IMPLEMENTED  
**Scope:** Business-scoped and platform-scoped retention policy assignment to durable rows.  
**Purpose:** Ensure the database itself rejects assigning another Business_ID's policy or a policy for the wrong record class, rather than relying only on application lookup logic.

## 1. Gap

The current M005 design proposes:
- a per-business retention policy row keyed by a policy UUID and Business_ID + record_class + policy_version;
- a row-level retention_policy_id FK on each content-bearing row;
- a controlled resolver that calculates retention_until inside PostgreSQL.

A simple FK on retention_policy_id proves only that the referenced policy row exists. It does not, by itself, prove that:
- the policy belongs to the same Business_ID as the content row;
- the policy record_class is the class assigned to that table/row;
- a platform policy is not accidentally attached to a tenant row, or vice versa.

A resolver can check these conditions, but the relational schema should enforce them as well. The absence of this composite integrity contract would permit a future bug or privileged write path to attach Business A's retention policy to Business B's content.

## 2. Required Business policy key

The Business retention policy table remains strictly Business-scoped.

In addition to its primary key and version uniqueness, the final schema must expose an exact candidate key:

- PRIMARY KEY (policy_id)
- UNIQUE (policy_id, business_id, record_class)
- UNIQUE (business_id, record_class, policy_version)
- one active approved version per (business_id, record_class)

The second UNIQUE key is not redundant for FK purposes: it allows governed rows to reference the exact policy UUID together with their own Business_ID and record class.

The policy table must have a real FK from business_id to the canonical Business Registry. No platform row is allowed here.

## 3. Required row-level assignment

Every Business-scoped content/audit row governed by M005 must have:
- retention_policy_id;
- its existing Business_ID column;
- a stable retention_record_class value that cannot be caller-selected arbitrarily;
- retention_until calculated by a controlled database function;
- content_purged_at and permitted content fingerprint/hash fields where applicable.

Recommended assignment integrity:

FOREIGN KEY (retention_policy_id, business_id, retention_record_class)
REFERENCES crm_control.retention_policies (policy_id, business_id, record_class)

The record_class value must be constrained:
- For a table that belongs to one logical class, prefer a generated constant column or a CHECK-constrained constant.
- For a table that legitimately contains multiple record classes, use a separately validated allowlisted column and include it in the composite FK.
- Never accept a dynamic table name or free-form record class from n8n/LLM/caller input to choose a retention policy.
- The resolver must use a fixed table/operation-to-class mapping.

The FK means a policy assigned to Business A cannot be used by a row in Business B, and a policy for inbound content cannot be assigned to a customer-state delta record.

## 4. Platform policy assignment remains separate

Platform-scoped records such as retention_governance_audit do not have a Business_ID as their policy scope.

Recommended separate FK:
- platform_policy_id REFERENCES crm_control.platform_retention_policies(platform_policy_id, record_class) through an exact UNIQUE candidate key.

Do not put a nullable Business_ID into the tenant policy FK to encode platform scope. Do not create a fake Business_ID. Do not allow a Business row to point at platform_policy_id or a platform row to point at retention_policy_id.

Where a platform governance event references an affected Business_ID, that field is a separate optional FK to Business Registry; it does not change which retention policy namespace governs the audit row.

## 5. Policy version immutability and row assignment

- Policy version rows are immutable after activation/use. A policy change creates a new policy_id/policy_version row.
- Existing content rows keep their exact retention_policy_id and retention_until under the policy version assigned at insert unless a separately approved retroactive correction operation is performed.
- A new policy affects only newly accepted rows after its effective time.
- The composite FK is not updated automatically when a new policy becomes active.
- Direct UPDATE/DELETE on policy assignment metadata is revoked from runtime and config-editor principals; only exact approved resolver/correction/purge APIs may perform controlled writes.
- An expired, inactive or unapproved policy cannot be assigned to a new row.
- A Business-scoped row with no exact Business_ID + class policy fails closed even if an active platform policy exists.

## 6. Existing-row migration and rollout

M005 cannot simply add NOT NULL retention_policy_id columns to existing content tables unless every existing row has a valid policy assignment.

Required staged preflight:
1. Enumerate every existing governed row by Business_ID and logical record class in the approved disposable target.
2. Reconcile each distinct Business_ID to the canonical Business Registry.
3. Obtain the owner-approved initial policy for every required Business_ID + record_class pair.
4. Assign each existing row to the exact policy version and calculate retention_until from the approved clock-start rule.
5. Verify no row is attached to a different business/class policy.
6. Verify terminal/unresolved/hold eligibility before any content redaction.
7. Only after every row is assigned and read-back verified may the new FK/NOT NULL constraints be validated and the content-writing APIs be enabled.
8. If any Business_ID or policy is missing, stop. Do not use an unlimited retention default or a platform policy fallback.

If the live table contains no production rows, the migration may still include a synthetic preflight/fixture, but the absence of rows must be proven on the approved disposable target; do not infer it from a design document or Sheet audit.

## 7. Conflict records and child scope

Conflict tables generally inherit Business_ID through their parent content/event reference. The exact retention class must still be assigned according to the M005 conflict-disposition matrix.

Where a conflict table carries Business_ID itself, enforce a composite parent FK for both parent identity and Business_ID where the current schema does not already do so. Do not add a retention policy that can outlive or cross the scope of the parent record.

The policy-assignment FK does not replace:
- existing event/inbound/customer-state composite FKs;
- explicit conflict disposition before redaction;
- legal-hold target resolution;
- external object/Qdrant delete read-back controls.

## 8. Required targeted tests

1. Business A policy cannot be assigned to Business B inbound row.
2. Business A policy cannot be assigned to Business B customer-state event.
3. Correct Business_ID but wrong record_class policy is rejected.
4. Correct record_class but wrong Business_ID is rejected.
5. Inactive/unapproved policy is rejected by resolver before persistence.
6. Missing Business policy fails closed even when platform policy is active.
7. Platform governance row cannot reference a Business policy ID.
8. Business content row cannot reference a platform policy ID.
9. Policy replacement leaves existing rows assigned to the original policy version.
10. Retention assignment cannot be changed directly by crm_runtime or config-editor roles.
11. A policy correction is idempotent/audited and cannot cross Business_ID scope.
12. Existing-row backfill stops if any Business_ID/class policy is missing.

These are future M005 implementation tests, not existing PASS evidence.

## 9. Relationship to other design artifacts

- PHASE1_RETENTION_005_SCHEMA_AND_PURGE_DESIGN_2026-11-10.md
- PHASE1_M005_RETENTION_OWNER_DECISION_MATRIX_2026-11-10.md
- PHASE1_M005_POLICY_CLASS_EXTENSION_BUSINESS_REGISTRY_AND_PHASE4_CONFIG_DRAFT_2026-11-17.md
- PHASE1_M005_PLATFORM_VS_BUSINESS_RETENTION_SCOPE_AND_BOOTSTRAP_CONTRACT_DRAFT_2026-11-17.md
- PHASE1_BUSINESS_ID_TENANT_FK_LINEAGE_MATRIX_DRAFT_2026-11-17.md
- PHASE4_BUSINESS_CONFIG_HISTORY_M005_RETENTION_AND_ROLE_ALIGNMENT_DRAFT_2026-11-17.md

## 10. Current state

Design correction only. No M005 SQL, table, constraint, policy row, retention duration, backfill, redaction, role/grant, database object, Business_ID, workflow, provider request, Qdrant operation, Docker change or runtime mutation occurred.
