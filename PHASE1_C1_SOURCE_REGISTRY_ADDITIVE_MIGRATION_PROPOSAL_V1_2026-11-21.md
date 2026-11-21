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
| `crm_control.business_config_domain_catalog` / `business_config_domain_schema_catalog` (M006) | Platform-owned domain/schema catalog | Binding domain must reference a catalog key, not a user alias |
| `crm_control.business_config_revisions` (M006) | Immutable, tenant-scoped Config snapshots | Config remains separate; it does not supply a workbook locator or grant |
| `crm_control.business_config_activation_evidence` (M006/M007/M008) | Tenant-scoped evidence tied to Config revision and Money Unit profile hash | Existing `source_binding_id` is UUID-only today; Package D needs a later composite FK to the C1 Binding |

Migration order, when later approved, should be the next additive Phase 1 migration after the verified 001–008 chain: **candidate 009**. Do not edit or rewrite 004a or M005–M008. The actual filename/checksum and preflight checks must be generated only after this proposal is reviewed and the target migration chain is re-read.

C1 must fail its migration preflight if the expected predecessor migration IDs/checksums, Business Registry, retention catalog or Platform Domain Catalog are absent or mismatched. Never run this proposal against live `crm_state`.

## 3. Proposed logical schema

### 3.1 Source Connection

Candidate table: `crm_control.source_connections`.

One row identifies one exact Business-owned source resource and its static credential boundary.

| Candidate field | Contract |
|---|---|
| `source_connection_id` | UUID primary key |
| `business_id` | Required immutable FK to `business_registry.business_id` |
| `source_system_key` | Exact platform source-system key; no caller-created provider names |
| `external_resource_id` | Exact opaque resource identifier (for example, workbook ID), not a guessed URL and not a secret |
| `credential_binding_mode` | Finite deployment contract. V1 allows only `STATIC_PER_BUSINESS_WORKFLOW_CREDENTIAL`; shared adapter/broker modes are deferred and require separate approval |
| `credential_profile_ref` | Opaque administrative reference to the approved fixed credential profile; never an access token, secret or runtime-selectable n8n credential ID |
| `source_owner_authority_ref` | Opaque evidence reference to the source owner/authority record |
| `verified_source_account_principal_ref` | Opaque reference to the verified source account/principal that can access this resource; no OAuth token, n8n credential ID or incremental-event secret is stored here |
| `verification_status` | Finite fail-closed state: PENDING_VERIFICATION, VERIFIED, REJECTED, REVIEW_REQUIRED, DISABLED or REVOKED |
| `enabled` | Boolean, default false; separate from verification status |
| `verified_by / verified_at` | Set only by the verifier capability after manifest and permission evidence pass |
| `disabled_by / disabled_at / disable_reason / disable_evidence_ref` | Required when status becomes DISABLED; status DISABLED always implies enabled=false |
| `revoked_by / revoked_at / revoked_reason / revocation_evidence_ref` | Required for REVOKED; revocation is terminal for this connection version and always implies enabled=false |
| `effective_from / effective_until` | Explicit valid-time interval. `effective_from` is mandatory; `effective_until` may be NULL only when the owner-approved source contract explicitly states no end date. No TTL or expiry is inferred |
| `created_at / updated_at` | Database-generated timestamps |

Required relational keys and invariants:

- `source_connection_id` is the primary key.
- Add an explicit candidate key `UNIQUE(source_connection_id, business_id)`. This is intentionally redundant with the single-column primary key; PostgreSQL requires a unique constraint over the exact referenced column pair for the Binding's composite tenant FK.
- The Business Source Binding FK must reference `source_connections(source_connection_id, business_id)`, not only source_connection_id.
- A new connection is always PENDING_VERIFICATION and enabled=false; VERIFIED never auto-enables it. A separate enable action is required after verification and policy checks.
- enabled=true is legal only when verification_status=VERIFIED and database time is inside the explicit effective interval.
- `verification_status=DISABLED` or `REVOKED` always implies enabled=false. A revoked connection version can never be re-enabled; create a new connection version after new owner evidence.
- Disabling a Source Connection makes every child Binding unusable at resolver time even if the child's stored status remains VERIFIED; revoking the Connection likewise blocks all child bindings. Child records are not silently rewritten.
- `effective_from` is mandatory. A NULL `effective_until` is accepted only when the exact owner manifest/contract carries explicit no-expiry evidence; no default duration is invented.
- Business_ID is immutable; deletion is RESTRICTed. Revocation/disablement is a state change, not a DELETE.
- V1 resource ownership is exclusive: the same source_system_key + external_resource_id must not be silently registered to two businesses. A future shared-workbook model requires an explicit row-level tenant mapping and a separate acceptance contract; it is not inferred here.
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
| `max_rows` / `max_pages` | Explicit positive upper bounds for one snapshot; no implicit/unbounded read |
| `pagination_mode` | Exact fixed pagination strategy supported by the approved source adapter |
| `completeness_policy_key` | Exact platform-owned completeness rule used to decide whether a snapshot is complete |
| `empty_source_policy_key` | Explicit empty-source policy; empty is not treated as success unless the approved policy explicitly allows it |
| `verification_status` | Same fail-closed status vocabulary as Source Connection |
| `enabled` | Boolean, default false; separate from verification status |
| `verified_by / verified_at` | Verifier-owned evidence |
| `disabled_by / disabled_at / disable_reason / disable_evidence_ref` | Required for DISABLED; DISABLED always implies enabled=false |
| `revoked_by / revoked_at / revoked_reason / revocation_evidence_ref` | Required for REVOKED; terminal for this Binding version and enabled=false |
| `effective_from / effective_until` | Explicit valid-time interval; NULL end requires explicit no-expiry owner evidence |
| `created_at / updated_at` | Database-generated timestamps |

Required constraints:

- FK `business_id → business_registry.business_id`.
- Composite FK `(source_connection_id, business_id) → source_connections(source_connection_id, business_id)`. A Binding cannot point at another Business's Connection.
- Composite FK `(domain_key, canonical_domain_schema_version) → crm_control.business_config_domain_schema_catalog(domain_key, schema_version)`. This uses Migration 006's exact composite candidate key; domain key and canonical target schema version cannot drift apart.
- The verifier must reject a Binding when the referenced domain schema is missing, inactive or unsupported. A valid FK to an inactive schema row does not itself make that schema eligible.
- The physical source `schema_version` and `schema_fingerprint_sha256` remain independent source-provenance values; neither substitutes for the canonical target schema key.
- Unique candidate key `(source_binding_id, business_id)` for the later Package D Evidence composite FK.
- Unique `(business_id, domain_key, binding_version)`.
- At most one enabled + VERIFIED + currently effective Binding per Business_ID + domain. This is a deliberately narrow V1 simplification; multiple resources/operations/bindings per domain require a separately reviewed schema and must not be inferred from the general resolver contract.
- `DISABLED` and `REVOKED` always imply enabled=false. A revoked Binding version is terminal and cannot return to VERIFIED; create a new version after new owner evidence. A disabled or REVIEW_REQUIRED Binding may return to PENDING_VERIFICATION only through an explicit verifier recheck; any later VERIFIED state remains disabled until a separate enable action.
- A Binding is unusable whenever its parent Connection is not enabled, not VERIFIED, revoked or outside its effective interval.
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

Candidate state transition policy:

| Current state | Requested state | Allowed only when |
|---|---|---|
| PENDING_VERIFICATION | VERIFIED | exact owner manifest, source resource/tab, source + canonical schema versions/fingerprint, stable record ID, operation/field/filter allowlists, read-only permission, fixed credential binding mode, effective interval and active audit-retention policy are all present and checked |
| PENDING_VERIFICATION | REJECTED | operator records an exact reason and evidence reference |
| PENDING_VERIFICATION | DISABLED | operator pauses the exact pending object with reason/evidence; enabled remains false |
| VERIFIED | REVIEW_REQUIRED | a material mismatch, schema drift, freshness or permission uncertainty is found; enabled=false immediately |
| VERIFIED | DISABLED | authorized operator disables the exact Connection/Binding, with disable reason/evidence; enabled=false |
| VERIFIED | REVOKED | authorized verifier records source-owner revocation or resource/principal loss; revocation reason/evidence is mandatory and status is terminal for that version |
| DISABLED / REVIEW_REQUIRED | PENDING_VERIFICATION | explicit re-verification is requested; exact authority/schema/permission evidence is rechecked; no auto-enable occurs |
| REJECTED / REVOKED | VERIFIED | prohibited as an in-place transition; create a fresh version after new owner evidence and approval |

`verification_status` and `enabled` are separate controls. A VERIFIED Connection does not automatically verify or enable every child Binding. A VERIFIED Binding does not create Source Reader permission or imply External-AI disclosure, Qdrant projection, price evidence, customer persistence or outbound permission.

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
5. Validate migration + rollback in CI and on an explicitly authorized isolated Phase 1 stage target only. Never use `crm_state` or `n8n_core`.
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