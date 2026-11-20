## SUPERSEDING V1 CLASS ACTIVATION DEFAULTS — 2026-11-20

This catalog remains the canonical logical key inventory, but its older 'all values absent/owner approval required' status is superseded by `PHASE1_PHASE4_ENGINEERING_DEFAULTS_AND_SIMPLIFICATION_DECISIONS_V1_2026-11-20_FA.md`. Activate only classes required by the currently enabled Phase 1/Phase 4 capabilities. Keep durable intake answer/decision classes, source-event/binding/sync classes and Qdrant catalog projection disabled until their respective feature is implemented and its deletion path is verified.

---
# Phase 1 M005 — Canonical Retention Record-Class Catalog

**Date:** 2026-11-17  
**Status:** CLASS-NAME RECONCILIATION DRAFT — NO OWNER APPROVAL / NO POLICY VALUES / NO IMPLEMENTATION  
**Purpose:** Establish one consistent candidate key inventory for M005 Business retention and Platform governance retention, resolving naming drift across the original M005 matrix and the later Business Registry/M006 design addenda.

## 1. Naming rule

Use one stable machine key per retention class. The key identifies a logical data class, not a physical table name and not a permission.

- Class keys are exact, case-sensitive constants in the approved schema.
- Physical SQL tables may be singular/plural or change in future migrations without changing the logical key unless a controlled schema-version migration says otherwise.
- Every class requires its own owner-approved duration, clock-start event, expiry disposition, minimum retained metadata and legal-hold scope. No default is inherited.
- A Business class resolves only through the Business retention namespace for the same Business_ID.
- A Platform class resolves only through the separate Platform policy namespace.
- MAPPED/registered class does not itself grant source access, read/write, External-AI, Qdrant, provider, template or send permission.

## 2. Canonical Business-scoped class candidates

The following keys preserve the existing M005 owner matrix names and add the newly identified Business Registry / Phase 4 history classes.

| Canonical class key | Candidate source table / content | Scope | Notes |
|---|---|---|---|
| provider_update_payload | crm_runtime.provider_update_journal.canonical_payload | BUSINESS | Existing M003 canonical provider update payload |
| provider_update_conflict_detail | crm_runtime.provider_update_conflicts conflicting payload/metadata | BUSINESS | Requires explicit conflict disposition/fingerprint |
| inbound_canonical_payload | crm_runtime.inbound_messages.canonical_payload / payload_reference | BUSINESS | Customer inbound body and payload reference |
| inbound_conflict_detail | crm_runtime.inbound_conflicts payload/diagnostic/identity conflict detail | BUSINESS | Requires explicit conflict disposition/fingerprint |
| response_content | crm_runtime.response_results.response_text/response_payload/guard content | BUSINESS | Guard and response evidence; terminal outbound linkage required |
| outbound_message_content | crm_runtime.outbound_outbox.message_payload | BUSINESS | Never purge pending/attempting/unknown sends |
| provider_receipt_detail | crm_runtime.outbound_delivery_receipts.receipt_payload | BUSINESS | Normalized receipt metadata may have a different retention rule |
| customer_state_delta_detail | crm_runtime.customer_state_events extraction_delta/field_provenance/warnings | BUSINESS | Only eligible after terminal event disposition |
| customer_state_event_conflict_detail | crm_runtime.customer_state_event_conflicts detail fields | BUSINESS | Requires conflict disposition/fingerprint |
| identity_history | crm_identity.customer_channel_identities historical bindings | BUSINESS | Separate from message payload TTL; revoke is not erase |
| identity_operation_audit | crm_identity.identity_operations operation/evidence data | BUSINESS | Separate from identity mapping content |
| provider_update_operation_audit | crm_runtime.provider_update_operations operator/provisioning evidence | BUSINESS | Account-scoped operator journal |
| provider_poll_failure_detail | Proposed M006 crm_runtime.provider_poll_failures sanitized diagnostics/page hashes | BUSINESS | **Canonical name**; do not create a second key named provider_poll_failure |
| provider_poll_operation_audit | Proposed M006 crm_runtime.provider_poll_operations operation/baseline/gap evidence | BUSINESS | Exact poll cursor operation audit |
| purge_operation_audit | Proposed M005 per-business purge-run ledger | BUSINESS | Business purge run counts/policy version/outcome; platform policy administration is separate |
| customer_state_snapshot | crm_runtime.customer_state.state_document | BUSINESS | Not generic TTL; separate snapshot archive/erasure contract |
| source_event_receipt | Proposed source principal/event receipt replay ledger | BUSINESS | No raw source rows or credentials |
| source_binding_audit | Proposed source_connections/business_source_bindings lifecycle evidence | BUSINESS | Resource and principal binding history |
| source_sync_job | Proposed source_sync_jobs status/lease/fence/fingerprints/counts | BUSINESS | No raw Sheet rows or secrets |
| catalog_projection_content | External Qdrant product/service projection content/vectors | BUSINESS | Requires separate external delete/read-back and backup treatment |
| business_lifecycle_audit | Proposed crm_control.business_lifecycle_events | BUSINESS | Per-business Business_Status transitions/approval evidence |
| business_config_revision_snapshot | Proposed immutable Business Config revision snapshot | BUSINESS | Separate from message/customer-state payloads |
| business_config_revision_audit | Proposed config draft/validate/approve/activate/supersede/rollback/redact event evidence | BUSINESS | Separate retention from snapshots |
| business_config_projection | Current Business Config Sheet/mirror payload, only if it stores independently retained content | BUSINESS | Conditional; omit as a distinct payload class if projection is pointer/hash-only |
| business_intake_answer_snapshot | Versioned questionnaire answers and question-bank version; minimize original text and exclude credentials/unnecessary personal data | BUSINESS | Conditional candidate; include only if intake answers are durably retained beyond the controlled short-lived operator process |
| business_intake_decision_audit | Operator classification/normalization, clarification, confirmation, guard and activation decision metadata | BUSINESS | Conditional candidate; separate from Config revision audit; retained fields and policy values remain open |

## 3. Canonical Platform-scoped class candidate

| Canonical class key | Candidate source table / content | Scope | Notes |
|---|---|---|---|
| retention_governance_audit | Proposed crm_control.retention_governance_audit policy/hold/disposition/purge-control administration evidence | PLATFORM | Uses only platform_retention_policies; no Business_ID policy scope; no tenant fallback |

This is a Platform class, not a fake/system Business_ID. An affected_business_id may be a separate optional FK on an audit row, but does not change its retention scope.

## 4. Naming correction

Earlier 2026-11-17 drafts used both `provider_poll_failure` and `provider_poll_failure_detail` to describe the same proposed M006 failure ledger. Adopt `provider_poll_failure_detail` as the single candidate key because it is already present in the original M005 owner matrix and accurately describes the sanitized diagnostic metadata (not the raw provider Update payload).

Do not add both names to the policy registry. M006's physical table may be called provider_poll_failures while each row's retention_record_class is the fixed logical key provider_poll_failure_detail.

All references to the shorter provider_poll_failure label in other design drafts are superseded by this naming clarification. No other class key is created implicitly.

## 5. Retention policy assignment rule

For every Business row:
- the Business retention policy registry must expose the exact unique candidate key (policy_id, business_id, record_class);
- the row must reference (retention_policy_id, its own Business_ID, its exact retention_record_class);
- a fixed table-to-class mapping or generated constant prevents callers selecting arbitrary classes;
- direct table DML is denied to Runtime and ordinary config-editor roles;
- the resolver must fail closed on missing, inactive, expired, unapproved, duplicate or mismatched policies.

For every Platform governance row:
- use platform_policy_id + fixed platform record class to the Platform policy registry;
- no Business policy row can be used;
- no Platform policy can be used to write Business-scoped content.

See PHASE1_M005_RETENTION_POLICY_ASSIGNMENT_COMPOSITE_FK_AND_TENANT_ISOLATION_DRAFT_2026-11-17.md.

## 6. Policy values intentionally absent

This catalog does not choose:
- retention_days;
- clock start;
- archive/redaction/delete disposition;
- legal-hold applicability/authority/release;
- identifiers/hashes preserved after content redaction;
- external copies/backup treatment;
- owner approver or worker role.

Those values must be approved per canonical key and scope before M005 SQL is frozen. A missing Business policy blocks the applicable Business content write; a missing Platform policy blocks the applicable Platform governance audit write. Neither namespace falls back to the other.

## 7. Required checks before M005 SQL

1. Confirm every canonical key has one owner-approved meaning and no duplicate alias.
2. Confirm physical source table/fields and exact Business_ID scope.
3. Confirm M006 table names map to the existing canonical keys; do not invent a second failure class.
4. Confirm the Business vs Platform policy namespace and seed requirements.
5. Confirm composite assignment FK per row.
6. Confirm every existing row can be backfilled to the exact policy before NOT NULL/FK validation.
7. Confirm retention/hold/purge roles are separate and exact.
8. Confirm external copies are accounted for where PostgreSQL redaction cannot reach them.

## 8. Current state

Catalog reconciliation only. No M005/M006 SQL, policy row, duration, legal hold, database object, role/grant, source row, customer data, Sheet, Qdrant, provider/SMS call, Docker or runtime change occurred. The canonical class names remain owner-review candidates until the M005 matrix is approved.


## 9. Questionnaire/intake evidence — additional candidate classes (2026-11-17)

The questionnaire-only onboarding model introduces two potential durable Business-scoped record classes if intake answers and internal decisions are retained beyond a controlled short-lived operator process:

| Candidate key | Logical contents | Required separation |
|---|---|---|
| `business_intake_answer_snapshot` | Versioned respondent answers, question-bank version, source/provenance and correction links; exclude credentials and unnecessary personal/customer data | Distinct from the final Config snapshot because an intake answer and the normalized/active configuration are not the same record |
| `business_intake_decision_audit` | Operator classification, normalization, clarification, platform guard result, confirmation, approval and change/activation decision metadata | Distinct from respondent wording and Config lifecycle audit; actor/evidence fields need minimization |

These keys are now listed in §2 for completeness, but remain **conditional candidates, not approved/frozen M005 classes**. Before persistent production storage, the platform owner must decide whether each is needed, its clock start, positive duration, expiry/disposition, retained metadata and legal-hold handling. Both are Business-scoped and require exact Business_ID + record_class assignment; Platform governance policy is not a fallback. Do not collect passwords, access tokens or real customer datasets through the questionnaire.


## 10. Bounded intake response snapshots — versioned questionnaire evidence

The V2 form now has stable Q01–Q38 identifiers with explicit answer bounds. A stored answer record should retain the question-bank version and the selected enum/numeric values in normalized structure, along with the original respondent answer needed for audit. An answer rejected for an out-of-range value should be retained only to the extent approved by the eventual retention/privacy policy; do not keep unbounded raw text by default.

The proposed Business-scoped classes `business_intake_answer_snapshot` and `business_intake_decision_audit` must preserve the questionnaire version and the normalized decision/result. This does not set their durations or approve storage.
