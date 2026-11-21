# Phase 1 — C1 Source Connection / Binding Additive Migration Proposal V1

**Date:** 2026-11-21  
**Operation ID:** COORD-2026-11-21-P1-008  
**Classification:** DOCS-ONLY / MIGRATION PROPOSAL / NOT APPROVED FOR DDL  
**Status:** PROPOSED — source-owner manifest, read permission and retention gate remain open  
**Architecture authority:** PHASE1_PHASE4_CANONICAL_SHARED_RUNTIME_CONTRACT_V1_FINAL_2026-11-18.md  
**Prior art:** PHASE1_BUSINESS_SOURCE_BINDING_DESIGN_2026-11-10.md; PHASE1_PACKAGE_C1_SOURCE_BINDING_PREFLIGHT_GATE_AUDIT_2026-11-20_FA.md

## 1. Executive decision

The smallest compatible C1 foundation is an additive control-plane registry with three logical layers:

1. **Source Connection** — a business-owned source resource and its fixed credential-profile boundary.
2. **Business Source Binding** — one exact source tab/resource slice for one platform domain and Business_ID.
3. **Binding Field Permissions** — the exact source fields that may be read as values, used as narrowing filters, or used as the stable record identifier.

The registry is separate from Business Profile, Business Config, customer identity, customer state, Qdrant and provider/contact permission. A Config alias or field mapping is not resource authorization.

The initial ingestion mode remains read-only snapshot/reconcile. Incremental source events, source principals, sync scheduler/reader jobs, Qdrant projection and customer-triggered source reads are later capabilities with separate contracts and gates.

**No SQL migration is defined or applied by this proposal.** This document establishes the design needed to write a bounded additive migration after the required source authority evidence exists.

## 2. Verified repository baseline and exact insertion point

The following schema lineage is already present in the canonical migration chain:

| Existing object | Established responsibility | C1 use |
|---|---|---|
| `crm_control.business_registry` (004a) | Canonical immutable Business_ID root | Every connection and binding references this tenant root |
| `crm_control.retention_policies` and `retention_record_class_catalog` (M005) | Business-scoped retention policy assignment | Source-binding audit needs its own policy class before verification transitions are enabled |
| `crm_control.business_config_domain_catalog` / `business_config_domain_schema_catalog` (M006) | Platform-owned domain capability catalog plus a Config-settings schema catalogue (`allowed_setting_keys`) | C1 references the exact domain key only. M006's `business_config_domain_schema_catalog` validates Config settings; it is not the canonical source/domain-record data-schema registry |
| `crm_control.business_config_revisions` (M006) | Immutable, tenant-scoped Config snapshots | Config remains separate; it does not supply a workbook locator or grant |
| `crm_control.business_config_activation_evidence` (M006/M007/M008) | Tenant-scoped evidence tied to Config revision and Money Unit profile hash | Existing `source_binding_id` is UUID-only today; Package D needs a later composite FK to the C1 Binding |

Migration order, when later approved, should be the next additive Phase 1 migration after the verified 001–008 chain: **candidate 009**. Do not edit or rewrite 004a or M005–M008. The actual filename/checksum and preflight checks must be generated only after this proposal is reviewed and the canonical migration manifest plus exact 001–008 checksums are re-read.

**Legacy 005 quarantine:** the repository also contains the unmanifested `database/migrations/005_phase1_provider_update_poll_state.sql`, which writes a separate `005_phase1_provider_update_poll_state` ledger ID and conflicts with the current M006 safe-ack design. It is a superseded prototype candidate and remains unchanged pending an explicit migration-owner disposition. It must never be auto-discovered, applied, renumbered or silently included in the executable migration chain. Candidate 009 is not permission to resolve, delete or rewrite this legacy file.

**Current explicit tooling inventory (read-only repository check, 2026-11-21):** the repository already enumerates the full 001–008 chain. The GitHub Actions workflow `.github/workflows/phase1-postgres-validation.yml` contains explicit checksum and apply lists in both PostgreSQL jobs, one explicit smoke-fixture list, and an explicit reverse rollback list. `database/sandbox/Sandbox.Common.ps1` contains the expected-checksum map, migration-path map, checksum iteration and installed-ledger verification list; `Apply-Phase1Migrations.ps1` has the 001–008 apply array; `Rollback-Phase1.ps1` has the 008→001 rollback map; `Run-Phase1SmokeTests.ps1` has an explicit fixture list; `Verify-Phase1MigrationFiles.ps1` delegates to the common checksum verifier; and the sandbox README describes the current nine-migration chain. This replaces the stale claim that the current tooling only knows 001–004.

When candidate 009 is eventually authorized and implemented, it must be added explicitly to every applicable checksum map/path/iteration, installed-ledger count and expected-row comparison, apply array, reverse rollback map, GitHub Actions checksum/apply/rollback sequence and documentation. There is no directory auto-discovery. Add a dedicated 009 rollback-only smoke fixture and include it in each explicit smoke-fixture runner where appropriate; do not imply that the current smoke list already has individual 007/008 fixtures. Update all these files as one reviewed toolchain package and verify both CI jobs and Windows PowerShell 5.1/7 checksums. No tooling, manifest or migration file is changed by this proposal.

C1 must fail its migration preflight if the expected predecessor migration IDs/checksums, Business Registry, retention catalog or Platform Domain Catalog are absent or mismatched. Never run this proposal against live `crm_state`.

## 3. Proposed logical schema

**Tenant key SQL type:** every C1 column named `business_id` in Source Connection, Binding, Binding Operations, readable Binding Fields and FILTER_ONLY Fields is `TEXT NOT NULL`, matching `crm_control.business_registry.business_id` in Migration 004a. Every child composite key/FK must use the same exact TEXT type and column order; do not use UUID, VARCHAR aliases or nullable tenant columns.

### 3.1 Source Connection

Candidate table: `crm_control.source_connections`.

One row identifies one exact Business-owned source resource and its static credential boundary.

| Candidate field | Contract |
|---|---|
| `source_connection_id` | UUID primary key |
| `business_id` | Required immutable FK to `business_registry.business_id` |
| `source_system_key` | Exact platform source-system key; no caller-created provider names |
| `external_resource_id` | Exact opaque resource identifier (for example, workbook ID), not a guessed URL and not a secret |
| `resource_identity_scope` | Finite source-adapter-contract value: PROVIDER_GLOBAL or ACCOUNT_SCOPED; not selected by a caller |
| `external_resource_namespace_key` | Server-derived stable namespace. PROVIDER_GLOBAL uses one canonical provider-global namespace for that exact source_system_key; ACCOUNT_SCOPED uses the opaque stable identity reference of the exact verified source-account principal. The adapter contract must attest the scope; unknown/ambiguous scope fails closed |
| `credential_binding_mode` | Finite deployment contract. V1 allows only `STATIC_PER_BUSINESS_WORKFLOW_CREDENTIAL`; shared adapter/broker modes are deferred and require separate approval |
| `credential_profile_ref` | Opaque administrative reference to the approved fixed credential profile; never an access token, secret or runtime-selectable n8n credential ID |
| `source_owner_authority_ref` | Opaque evidence reference to the source owner/authority record |
| `verified_source_account_principal_ref` | Opaque reference to the verified source account/principal that can access this resource; no OAuth token, n8n credential ID or incremental-event secret is stored here |
| `verification_status` | Finite fail-closed state: PENDING_VERIFICATION, VERIFIED, REJECTED, REVIEW_REQUIRED, DISABLED or REVOKED |
| `enabled` | Boolean, default false; separate from verification status |
| `verified_by / verified_at` | Actor is derived from the authenticated database capability/session (for example `session_user::text`) when the verifier function runs; never accepted as caller-supplied text |
| `disabled_by / disabled_at / disable_reason / disable_evidence_ref` | Required when status becomes DISABLED; actor is session-derived, status DISABLED always implies enabled=false |
| `revoked_by / revoked_at / revoked_reason / revocation_evidence_ref` | Required for REVOKED; actor is session-derived, revocation is terminal for this connection version and always implies enabled=false |
| `effective_from / effective_until` | Explicit valid-time interval. `effective_from` is mandatory; `effective_until` may be NULL only when the owner-approved source contract explicitly states no end date. No TTL or expiry is inferred. Physical row check: `effective_until IS NULL OR effective_until > effective_from` |
| `created_at / updated_at` | Database-generated timestamps |

Required relational keys and invariants:

- `source_connection_id` is the primary key.
- Add an explicit candidate key `UNIQUE(source_connection_id, business_id)`. This is intentionally redundant with the single-column primary key; PostgreSQL requires a unique constraint over the exact referenced column pair for the Binding's composite tenant FK.
- The Business Source Binding FK must reference `source_connections(source_connection_id, business_id)`, not only source_connection_id.
- A new connection is always PENDING_VERIFICATION and enabled=false; VERIFIED never auto-enables it. A separate enable action is required after verification and policy checks.
- enabled=true is legal only when verification_status=VERIFIED, the linked canonical Business Registry row has business_status='ACTIVE', and database time is inside the explicit effective interval. Business lifecycle remains a separate gate at every resolver call; connection verification never overrides a suspended/offboarding/terminated Business.
- `verification_status=DISABLED` or `REVOKED` always implies enabled=false. A revoked connection version can never be re-enabled; create a new connection version after new owner evidence.
- Disabling a Source Connection makes every child Binding unusable at resolver time even if the child's stored status remains VERIFIED; revoking the Connection likewise blocks all child bindings. Child records are not silently rewritten.
- `effective_from` is mandatory. A NULL `effective_until` is accepted only when the exact owner manifest/contract carries explicit no-expiry evidence; no default duration is invented.
- Business_ID is immutable; deletion is RESTRICTed. Revocation/disablement is a state change, not a DELETE.
- V1 resource ownership is exclusive and physically enforced: add `UNIQUE(source_system_key, external_resource_namespace_key, external_resource_id)`. Namespace derivation is deterministic and owned by the platform adapter contract; it is not a new assumed physical table. For PROVIDER_GLOBAL, use one canonical provider-global namespace for the exact source_system_key. For ACCOUNT_SCOPED, use an opaque stable identity reference for the exact verified source-account principal. Never derive namespace from display name/email, credential profile, raw secret, caller or LLM. The adapter must attest the resource identity scope; if it cannot, reject registration. The same external resource cannot be silently registered to two Businesses within its true provider identity namespace.
- A future shared-workbook model requires an explicit row-level tenant mapping and a separate acceptance contract; it is not inferred here.
- Credential profile identity is deployment/admin metadata only. The per-business workflow/node keeps its credential statically attached. PostgreSQL does not ask n8n to switch credentials dynamically.

### 3.2 Business Source Binding

Candidate table: `crm_control.business_source_bindings`.

A Binding narrows one verified Source Connection to one exact tab/data resource, one platform domain and one schema version.

| Candidate field | Contract |
|---|---|
| `source_binding_id` | UUID primary key |
| `business_id` | Required tenant key |
| `domain_key` | Exact FK to `business_config_domain_catalog.domain_key`; no assumed Product/Service/Price alias |
| `source_connection_id` | Connection reference with composite tenant FK |
| `binding_version` | Monotonic positive version per Business_ID + domain |
| `source_tab_id` / `source_tab_name` | Exactly one exact locator; stable ID preferred; no case-insensitive/fuzzy matching |
| `schema_version` | Exact source schema contract version |
| `schema_fingerprint_sha256` | Fresh 64-character lowercase SHA-256 of the approved schema/header contract |
| `canonical_domain_schema_version` | Exact target/platform domain schema version from the approved domain/schema catalog; separate from the physical source `schema_version` |
| `record_id_field_key` | Stable unique identifier field; must be present in the Binding Field Permissions as RECORD_ID |
| `field_map_version` | Version reference for the exact allowlist/mapping set |
| `ingestion_mode` | V1 allows only the canonical read-only snapshot/reconcile mode; incremental event mode remains disabled |
| `max_rows` / `max_pages` | Explicit positive per-Binding limits for one snapshot; each must be at or below the finite platform source-adapter policy ceilings. No implicit/unbounded read; the exact numeric ceilings remain OPEN until the adapter policy catalogue is frozen |
| `pagination_mode` | Exact fixed pagination strategy supported by the approved source adapter |
| `completeness_policy_key` | Exact platform-owned completeness rule used to decide whether a snapshot is complete |
| `empty_source_policy_key` | Explicit empty-source policy; empty is not treated as success unless the approved policy explicitly allows it |
| `verification_status` | Same fail-closed status vocabulary as Source Connection |
| `enabled` | Boolean, default false; separate from verification status |
| `verified_by / verified_at` | Verifier-owned evidence; actor is derived from the authenticated database capability/session (for example `session_user::text`), never supplied in request data |
| `disabled_by / disabled_at / disable_reason / disable_evidence_ref` | Required for DISABLED; actor is session-derived; DISABLED always implies enabled=false |
| `revoked_by / revoked_at / revoked_reason / revocation_evidence_ref` | Required for REVOKED; actor is session-derived; terminal for this Binding version and enabled=false |
| `effective_from / effective_until` | Explicit valid-time interval; NULL end requires explicit no-expiry owner evidence. Physical row check: `effective_until IS NULL OR effective_until > effective_from` |
| `created_at / updated_at` | Database-generated timestamps |

Required constraints:

- FK `business_id → business_registry.business_id`.
- Composite FK `(source_connection_id, business_id) → source_connections(source_connection_id, business_id)`. A Binding cannot point at another Business's Connection.
- Exact domain FK: `domain_key → crm_control.business_config_domain_catalog(domain_key)`. The FK prevents caller aliases or unregistered domain names from becoming Binding.
- `canonical_domain_schema_version` is a separate platform-owned canonical domain-data schema version. It is not M006's Config-settings schema version (`business-config/v1` or `business_config_domain_schema_catalog.schema_version`). Migration 006's `business_config_domain_schema_catalog` stores `allowed_setting_keys` for Config validation and is **not** the canonical Product/Service/CRM source-record data-schema registry; C1 must not FK this field to that table.
- The canonical domain-data schema must be validated against its own platform-owned versioned contract/registry. Its exact physical registry, candidate key and FK are OPEN and must be reviewed before DDL; do not invent/populate domain keys or canonical schema rows in C1. Until an exact active/supported canonical data-schema version is available, Binding verification and enablement are blocked.
- The verifier must reject a Binding when its canonical domain-data schema reference is missing, inactive or unsupported. A valid domain-key FK alone does not make an unregistered canonical data schema eligible.
- Setting Connection or Binding enabled=true additionally requires the linked business_registry row to be ACTIVE; a registered-but-not-active or suspended/offboarding/terminated Business cannot have operational source access. Business lifecycle is checked again at every resolver call.
- The physical source `schema_version` and `schema_fingerprint_sha256`, canonical domain-data schema version, and `field_map_version` remain three distinct provenance/version dimensions. None substitutes for another.
- Unique candidate key `(source_binding_id, business_id)` for the later Package D Evidence composite FK.
- Unique `(business_id, domain_key, binding_version)`.
- At most one enabled + VERIFIED Binding per Business_ID + domain. Enforce with a partial unique index over the immutable row predicate `(business_id, domain_key) WHERE enabled AND verification_status='VERIFIED'`; do not include time expressions or `now()`/`clock_timestamp()` in CHECK or index predicates. This is a deliberately narrow V1 simplification; multiple resources/operations/bindings per domain require a separately reviewed schema and must not be inferred from the general resolver contract.
- Valid-time evaluation is separate from uniqueness: a trusted verifier/resolver captures one database evaluation timestamp once per transaction (for example, one local `v_as_of := clock_timestamp()`) and uses that same value to check both Connection and Binding windows. A row CHECK only guarantees `effective_until IS NULL OR effective_until > effective_from`; it does not auto-expire when wall-clock time advances.
- An expired but still enabled+VERIFIED Binding continues to occupy the unique V1 slot until an authorized, audited transaction sets it DISABLED/enabled=false. Only then may a replacement Binding be enabled. The enable/replacement transaction first locks the canonical Business Registry row for that Business_ID (`SELECT ... FOR UPDATE`) before reading/updating enabled Bindings in that tenant/domain; this serializes attempts even when no Binding row yet exists. It captures one trusted DB evaluation timestamp (`v_as_of`) and checks Connection + Binding effective intervals against that same value. The partial unique index remains the final integrity guard; a concurrent uniqueness conflict returns a deterministic conflict/blocked result and is never auto-retried by silently choosing another Binding.
- `DISABLED` and `REVOKED` always imply enabled=false. A revoked Binding version is terminal and cannot return to VERIFIED; create a new version after new owner evidence. A disabled or REVIEW_REQUIRED Binding may return to PENDING_VERIFICATION only through an explicit verifier recheck; any later VERIFIED state remains disabled until a separate enable action.
- A Binding is unusable whenever its Business Registry row is not ACTIVE, its parent Connection is not enabled/not VERIFIED/revoked/outside its effective interval, or its own status/effective interval fails. Binding enablement requires Business ACTIVE + Binding VERIFIED + Connection enabled/VERIFIED + both effective intervals valid at one trusted DB timestamp.
- Binding resource, tab, domain, source schema, canonical domain schema and field-map identity become immutable once VERIFIED. A change is a new Binding version, not an in-place rewrite of trusted evidence.
- V1 has no write operation, no delete operation and no incremental event mode. A source snapshot is always read-only.

The domain catalog is platform-owned and currently has no approved price/inventory key established by the C1/D gap review. This proposal deliberately inserts no domain key and does not infer one from old sheet tab names or the Config alias.

### 3.3 Separate operation, value-field and filter-field permissions

The canonical Resource Binding baseline requires operation keys, field keys and filter keys to be separately maintained. They must not collapse into one caller-controlled JSON allowlist.

#### Binding operations

Candidate table: `crm_control.business_source_binding_operations`.

- `business_id`, `source_binding_id`: composite FK to the exact Binding.
- `operation_key`: exact key from a platform-owned finite operation vocabulary.
- `operation_version`: contract/catalogue version.
- V1 may grant only approved read-only record/snapshot operations. No create/update/delete/upsert, arbitrary SQL, formula or endpoint operation is permitted.
- The exact machine keys and whether snapshot-read and record-search are one or separate operation keys remain a schema-freeze item; do not invent or fuzzy-map them in this proposal.

#### Readable source fields

Candidate table: `crm_control.business_source_binding_fields`.

- `business_id`, `source_binding_id`: composite FK to the exact Binding.
- `source_field_key`: exact source column/property key.
- `field_role`: VALUE or RECORD_ID only.
- `canonical_field_key`: required for VALUE; RECORD_ID must match the Binding's stable record-id field.
- `transform_key`: fixed deterministic transform catalogue key only; never executable SQL/JavaScript/expression text.
- `field_map_version`: exact map revision.

#### Filter-only fields

Candidate table: `crm_control.business_source_binding_filter_fields`.

- `business_id`, `source_binding_id`: composite FK to the exact Binding.
- `source_field_key`: exact source column/property key.
- `canonical_filter_key`: exact canonical filter key where the platform contract defines one.
- `allowed_operator_keys`: bounded set from a fixed operator vocabulary; no arbitrary SQL/JSONPath/expression input.
- `field_map_version`: exact map revision.

A filter-only field is not automatically a readable/model-visible field. A readable field is not automatically allowed as a filter. A source field may be listed in both permissions only through two explicit records and independent policy approval.

#### Cross-row invariants

- Unique source_field_key per Binding/permission role; no duplicate permission rows.
- At most one RECORD_ID field per Binding; a valid Binding must have exactly one RECORD_ID field and at least one VALUE field. The verifier must check these cross-row cardinalities before VERIFIED; a partial unique index alone cannot enforce "at least one".
- The Binding's `record_id_field_key` must exactly equal the child row marked RECORD_ID for the same (source_binding_id, business_id, field_map_version). The final DDL must enforce this by an exact composite FK/constraint design or verifier-only transition guard; never rely on a free-standing text field.
- Every requested field/filter/operator must be present in the exact Binding/version permissions before any source I/O. Missing permission means denied, not an empty result.
- The resolver rejects max_rows/max_pages values that are non-positive, absent, or above the approved platform source-adapter ceiling, even if the Binding row itself contains a positive number.
- No WRITE, UPDATE, DELETE, UPSERT or arbitrary operation permissions exist in V1.
- No field is readable merely because it appears in a source header, Config mapping or source-schema catalog.
- Once verified, Binding permission sets are immutable; a change creates a new Binding version.

#### Exact alias resolution

The resolver must map each legacy/logical Config alias to exactly one canonical domain key and then to one active Source Binding under trusted Business_ID. This mapping must be explicit, versioned and auditable; no case-insensitive/fuzzy matching or fallback by tab/display name is allowed. The mapping may be carried by a versioned Config/schema alias contract or a separately normalized alias relation, but the exact physical choice is OPEN until the Config schema and Platform Domain Catalog contract are frozen. A Config alias is never itself a permission or resource locator.

The final physical schema may use a different normalized table split if it preserves these separate grants and integrity checks. Do not merge operation, value-field and filter-field permissions into one broad JSON object.

## 4. Credential, tenant and resource authority boundary

The owner-approved deployment model is one dedicated workflow bundle per Business_ID with an exact static source credential attached to its Google Sheets adapter/node. The registry may retain an opaque credential-profile reference for administrative matching/audit, but:

- n8n saved credentials are statically selected on the workflow/node;
- no Sheet, Config, request body or LLM output may supply an n8n credential ID;
- the source resolver may return only the non-secret resource/tab/schema/allowlist data required by the fixed adapter;
- it never returns credential secret material or the stored administrative credential reference to the model;
- a caller or LLM cannot choose Business_ID, Source_Connection_ID, Source_Binding_ID, resource ID, tab ID, source principal, credential profile or Qdrant collection;
- Business_ID is derived from the trusted server/deployment or durable job context;
- Source Binding authority is checked before any source I/O.

### 4.1 Source read does not grant downstream disclosure or use

The C1 registry in this first slice authorizes only a narrowly bounded, server-side read of the exact bound source fields for the approved operation. It does **not** grant:

- disclosure of the field/value to an external AI model, LLM prompt or Answer Core context;
- Qdrant indexing, projection, search, recommendation or external vector/content storage;
- customer-state enrichment or durable customer-state persistence;
- source write/update/delete/upsert;
- contact/recipient consent, channel eligibility, SMS, Outbox, dispatch or provider permission.

External-AI disclosure and Qdrant projection remain independent purpose/consumer/field authorization decisions. The resolver and downstream adapter must check their own trusted tenant scope, active Config/purpose, exact consumer, field classification, allowlist, permission status and effective interval. A field that is source-readable but lacks a separate disclosure/projection grant must remain absent from model-facing and Qdrant-facing payloads.

This first C1 migration proposal creates or seeds **none** of those downstream grants. It creates no implicit permission from a successful source read, a VALUE field row, Data_Dictionary ACTIVE, PUBLIC classification, Config domain enablement, or a valid Binding. The same principle applies to price evidence: a verified source price fact does not grant purchase, contact, SMS or dispatch authority.

Customer identity and source authorization remain different trust paths. `read_customer_state_for_inbound` proves a claimed customer conversation/lease; it does not authorize a Google Sheets resource. A future scheduled Source Reader must use its own database-owned claimed sync job and worker lease, with Business_ID/domain/binding derived from that job. That job/scheduler/reader is not created by this first registry proposal.

## 5. Verifier and lifecycle API boundary

The first verifier is an operator/control-plane capability, not a customer request capability.

Candidate state transition policy. Actor identity in verified_by / disabled_by / revoked_by is populated only from the authenticated database session/capability (for example `session_user::text`); no API parameter or caller text may set it. The source-owner manifest/evidence reference is evidence to validate, not proof that the requester is authorized to verify or revoke.

| Current state | Requested state | Allowed only when |
|---|---|---|
| PENDING_VERIFICATION | VERIFIED | exact owner manifest, source resource/tab, source + canonical schema versions/fingerprint, stable record ID, operation/field/filter allowlists, read-only permission, fixed credential binding mode, effective interval and active audit-retention policy are all present and checked |
| PENDING_VERIFICATION | REJECTED | operator records an exact reason and evidence reference |
| PENDING_VERIFICATION | DISABLED | operator pauses the exact pending object with reason/evidence; enabled remains false |
| VERIFIED | REVIEW_REQUIRED | a material mismatch, schema drift, freshness or permission uncertainty is found; enabled=false immediately |
| VERIFIED | DISABLED | authorized operator disables the exact Connection/Binding, with disable reason/evidence; enabled=false |
| VERIFIED | REVOKED | authorized verifier records source-owner revocation or resource/principal loss; revocation reason/evidence is mandatory and status is terminal for that version |
| DISABLED / REVIEW_REQUIRED | PENDING_VERIFICATION | explicit re-verification is requested; exact authority/schema/permission evidence is rechecked; no auto-enable occurs. REVIEW_REQUIRED cannot be cleared by an operator-only status flip |
| REJECTED / REVOKED | VERIFIED | prohibited as an in-place transition; these states are terminal for that object version. Create a fresh version after new owner evidence and approval |

`verification_status` and `enabled` are separate controls. A REVIEW_REQUIRED object stays blocked until a new verification pass (or a fresh version where its immutable identity/evidence changed) satisfies the original gate. REJECTED and REVOKED are terminal for the specific object version. A VERIFIED Connection does not automatically verify or enable every child Binding. A VERIFIED Binding does not create Source Reader permission or imply External-AI disclosure, Qdrant projection, price evidence, customer persistence or outbound permission.

Reuse the existing `crm_source_verifier` capability only after its role membership/grants are rechecked in the approved target. Do not create login credentials or grant direct table DML to `crm_runtime`. New scheduler and reader capabilities require a separate least-privilege design and are not part of this first registry proposal.

### 5.1 Retention/audit gate

M005's current physical `retention_record_class_catalog` does not contain `source_binding_audit` or `source_sync_job`. The canonical retention class design lists source_binding_audit only as a candidate and intentionally does not set policy values.

Therefore a complete verifier/audit API cannot be enabled until an additive retention decision is approved:

- add the exact Business-scoped `source_binding_audit` class;
- approve its retention clock, positive duration, redaction disposition and required retained metadata;
- seed/validate one active per-Business policy through the existing M005 retention namespace;
- connect every verification/status event to the exact Business_ID + record_class policy assignment;
- fail closed when the policy/hold lookup is missing or ambiguous.

Do not invent a 30/90/365-day duration. Until that gate is closed, C1 may retain pending design/preflight artifacts only; it must not claim a fully audited verified-binding lifecycle.

## 6. Package D linkage — later additive migration, not part of C1

Package B Evidence already contains:

- Business_ID and immutable Config revision references;
- Source_Binding_ID as a UUID;
- source_system_key, source_schema_version, source_field_key;
- Money Unit Profile hash and unit_definition_id;
- evidence reference and verification status.

But there is no C1 composite FK today, and M007's trigger verifies the profile hash without independently comparing submitted unit_definition_id to the exact member in the immutable Config snapshot.

After C1 schema and Binding verification exist, a separate additive Package D migration must:

1. Add and validate a same-Business composite FK from Evidence (Source_Binding_ID, Business_ID) to the C1 Binding key.
2. Compare the Binding's exact domain, source system, schema version/fingerprint and source field against the Evidence values.
3. Derive unit_definition_id from the pinned Config snapshot and compare exact identity before VERIFIED.
4. Require overlapping Config Revision, Binding and Evidence effective intervals and trusted freshness metadata.
5. Require exact item/SKU/variant/location/effective-period scope.
6. preserve explicit zero vs null/missing and use decimal-safe string/integer arithmetic, never binary float or silent rounding.
7. produce a locked VerifiedPriceFact projection and an independent price-aware Guard.
8. keep stock/availability, orderability/purchase, contact permission, SMS, Outbox and dispatch as separate capabilities.

Do not rewrite 006/007/008. The previously accepted 48/48 MU/CG/CE decisions remain frozen; only new cross-package integration cases are added after the exact implementation exists.

## 7. Ordered implementation sequence after owner/source gate

1. Obtain the exact source-owner manifest and explicit read-only permission for the first Business/source principal. No technical schema form needs to be filled by the owner; the required artifact is actual authority evidence.
2. Resolve the canonical Domain Catalog key and exact source schema/record-ID/allowlist from that manifest. No legacy tab alias or guessed key is accepted.
3. Approve the source_binding_audit retention class/policy; do not invent duration or expiry.
4. Review/freeze the additive 009 DDL + rollback and its deterministic PostgreSQL 17.11 synthetic fixtures.
5. Validate migration + rollback in CI and, only after a separate CLAIM and target identity preflight, the explicitly authorized Phase 1 stage lane: `n8n_pg_stage` / database `n8n_migration_test` / volume `n8n_pg_stage_storage`. Any later n8n runtime integration test uses the stage runtime identity `n8n_runtime` only after verifying its actual container/database/role mapping. DDL/migration apply must use a separately approved migration identity, never `n8n_runtime`. Never use Phase 4 `crm_state`, its `crm_app` role, or operational `n8n_core` / `automation_project_n8n_storage`.
6. Create only PENDING_VERIFICATION / disabled records from the approved manifest; run the verifier under its separate capability; read back exact status and audit.
7. Only after verified Binding and Source Reader gates, implement the exact read-only source adapter.
8. Then apply Package D composite Evidence linkage/profile check/price Adapter/Guard as a separate additive slice.
9. Keep Source Sync, Qdrant indexing, customer-state persistence, durable Outbox and dispatch as later separately gated releases.

## 8. Explicit non-actions and current blocker

This proposal does not authorize or perform:

- Source Connection/Binding DDL or rows;
- source-owner/permission changes in Data Dictionary or Schema_Crosswalk;
- real workbook/tab/row reads or Google credential creation;
- source principal, sync job, Source Reader/Scheduler or Qdrant adapter;
- Package D Evidence DDL, real Money Unit Profile, real price/stock or Config activation;
- n8n workflow edits/execution/activation/publication;
- Docker/host/volume/backup/restore operation;
- PostgreSQL connection or SQL DDL/DML;
- customer state, Outbox, SMS/provider, sender or dispatch operation.

The decisive blocker is still the exact source-owner manifest plus explicit read-only permission for the selected source/principal/resource. MAPPED Crosswalk rows and logical Data_Sources aliases are not access grants. The 13-case reference-model CI pass is policy-model evidence only; implementation acceptance remains 0/13.

**Conclusion:** C1 can be implemented additively without redesigning Business Registry or Config Engine, but the first physical migration and verifier release must remain behind source authority and retention gates.