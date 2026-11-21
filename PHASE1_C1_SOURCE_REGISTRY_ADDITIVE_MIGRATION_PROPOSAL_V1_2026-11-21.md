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

**Tenant key SQL type:** every C1 column named `business_id` in Source Resource Claim, Source Connection, Binding, Binding Operations, readable Binding Fields and FILTER_ONLY Fields is `TEXT NOT NULL`, matching `crm_control.business_registry.business_id` in Migration 004a. Every child composite key/FK must use the same exact TEXT type and column order; do not use UUID, VARCHAR aliases or nullable tenant columns.

### 3.1 Resource Claim and versioned Source Connection

C1 separates the **identity/ownership claim for an external resource** from the **versioned authority record used to access it**. This resolves the difference between a resource's stable identity and revocable/renewable credentials or source-principal authority.

#### 3.1.1 Stable Business-scoped Resource Claim

Candidate table: `crm_control.source_resource_claims`.

One claim row reserves one exact external resource identity for one Business across all Source Connection versions.

| Candidate field | Contract |
|---|---|
| `resource_claim_id` | UUID primary key |
| `business_id` | `TEXT NOT NULL`, immutable FK to `business_registry.business_id` |
| `predecessor_resource_claim_id` | Nullable self-reference to the immediately preceding RELEASED claim; cross-Business reference is restricted control-plane provenance only, not a tenant/data permission |
| `predecessor_transfer_evidence_ref` | Required when predecessor_resource_claim_id is non-NULL; evidence must link the predecessor release to this new claim/identity |
| `source_owner_authority_ref` | Opaque evidence reference proving owner authority to assign/release this Business claim |
| `source_system_key` | Exact platform source-adapter key; no caller-created provider names |
| `resource_identity_scope` | Finite adapter-contract value: PROVIDER_GLOBAL or ACCOUNT_SCOPED |
| `external_resource_namespace_key` | Deterministic server-derived namespace. PROVIDER_GLOBAL uses one canonical namespace for the exact source_system_key; ACCOUNT_SCOPED uses the opaque stable identity of the verified source-account principal |
| `external_resource_id` | Exact opaque resource identifier; never a guessed URL, display label or secret |
| `claim_status` | PENDING_VERIFICATION, ACTIVE, REVIEW_REQUIRED, REJECTED or RELEASED |
| `claimed_by / claimed_at` | Actor derived from the authenticated database capability/session; timestamp generated by the database |
| `claim_activated_by / claim_activated_at` | Set on first PENDING_VERIFICATION → ACTIVE transition; actor is session-derived and the timestamp is immutable |
| `release_mode` | Finite release mode: UNVERIFIED_ABANDONMENT or OWNER_RELEASE_TRANSFER; set only by the authorized release transition, never caller-selected |
| `release_reason_code` | Finite code: UNVERIFIED_ABANDONED, UNVERIFIED_REJECTED or OWNER_RELEASE_TRANSFER; constrained to the matching release_mode and activation history below |
| `released_by / released_at / release_reason / release_evidence_ref` | Required for RELEASED; actor is session-derived. UNVERIFIED_ABANDONMENT is allowed only before first activation; OWNER_RELEASE_TRANSFER is mandatory for any claim that was ever ACTIVE |
| `created_at / updated_at` | Database-generated timestamps |

Required keys and invariants:

- `resource_claim_id` is the primary key; add `UNIQUE(resource_claim_id,business_id)` as the exact candidate key for child composite tenant FKs.
- `predecessor_resource_claim_id` is a self-FK to `source_resource_claims(resource_claim_id)` with ON DELETE RESTRICT and a unique non-NULL successor key. This permits only one immediate successor per predecessor claim and prevents a replay from branching one released claim into multiple successors. The verifier must confirm the predecessor is RELEASED.
- A first-ever claim has no predecessor. Any re-claim after a prior RELEASED reservation records the immediately preceding claim ID and transfer/disposition evidence. The predecessor link is control-plane history only; it does not grant access to any former Business's data.
- A cross-Business OWNER_RELEASE_TRANSFER is one indivisible database transaction with this mandatory lock order; no claim/hold check, state transition, successor insert or audit write starts before both exact Business policy locks are held:
  1. Lock both exact `crm_control.business_registry` parent rows `FOR UPDATE`, ascending by immutable Business_ID. Validate both exact Business_IDs and the required Business lifecycle state.
  2. Resolve exactly one active `crm_control.retention_policies` row for `source_binding_audit` for each Business, then lock both exact policy rows using `SELECT ... FOR UPDATE`, also ascending by Business_ID. Revalidate each returned `policy_id`, Business_ID, `record_class='source_binding_audit'` and `policy_status='active'` after the lock. Missing, inactive, duplicate, mismatched or ambiguous policy fails closed.
  3. While both policy locks are held, check each Business's active `retention_holds` row for `source_binding_audit`. If either Business is held, unknown, unavailable or has an ambiguous hold result, abort before any Claim mutation.
  4. Lock all existing predecessor/successor Resource Claim rows participating in the transfer `FOR UPDATE` in ascending `resource_claim_id` order, then validate the predecessor is ACTIVE or previously-ACTIVE REVIEW_REQUIRED, has no prior successor, and has the exact OWNER_RELEASE_TRANSFER evidence. If a same-identity successor row cannot exist before release because the partial unique reservation is occupied, mark the predecessor RELEASED only inside this still-uncommitted transaction, insert the successor as PENDING_VERIFICATION (the inserting transaction owns its row lock), then re-read/validate the exact predecessor/successor pair in ascending `resource_claim_id` order before writing events. The unique resource reservation and one-successor-per-predecessor constraints remain final guards.
  5. Write predecessor RELEASED + successor PENDING_VERIFICATION + the two Business-scoped audit events, then commit once. The ordinary verifier may activate the successor only in a later guarded transition after the new principal/namespace/resource evidence is independently verified.

  The lock order is globally fixed as Business Registry row → Business retention policy row → Claim row → audit/event row. Every C1 transfer and C1 purge path follows the same order; lock timeout, deadlock, policy revalidation or hold-check errors abort the whole transaction. No partial predecessor release or successor creation is allowed.
- In that same transaction, write two separate source_binding_audit events: (1) predecessor release under the predecessor Business_ID and its own active source_binding_audit retention_policy_id; (2) successor assignment/pending event under the successor Business_ID and its own active source_binding_audit retention_policy_id. Both carry one shared opaque transfer_operation_id, paired predecessor/successor Resource_Claim_ID references, and the same validated transfer-evidence reference. Each event row has exactly one Business_ID. Never create one cross-tenant audit row or borrow one Business's retention policy for the other.
- Each side independently validates its Business Registry row, exact active Business retention policy and hold state under the policy-row locks described above. If either policy/hold lookup is missing, inactive, duplicate, ambiguous, held, or unavailable to the exact audit capability, the whole transaction fails closed. No predecessor release, successor insertion or audit event may commit partially.
- The predecessor state change, successor PENDING_VERIFICATION insert, both tenant-scoped audit events and transfer provenance commit atomically. Any failure rolls back all of them; the predecessor remains reserved/not RELEASED and no successor claim is created. Deterministic parent/claim/policy lock order plus the existing unique predecessor-successor/resource keys prevents overlapping or branching transfer races.
- Paired claim references and transfer_operation_id are privileged Control Plane provenance only. Neither event nor predecessor FK creates a data-read permission, row visibility, resource capability or cross-Business runtime access.
- Enforce `UNIQUE(source_system_key, external_resource_namespace_key, external_resource_id)` with an immutable partial unique index predicate `WHERE claim_status <> 'RELEASED'`. No time-dependent function is allowed in the index predicate.
- PENDING_VERIFICATION, ACTIVE, REVIEW_REQUIRED and REJECTED all continue to reserve the exact resource identity. An unverified, disputed or rejected claim cannot let another Business register the same resource.
- REJECTED is terminal for that claim version and can never be reactivated to ACTIVE; it may only proceed to RELEASED through a separately authorized disposition.
- RELEASED is terminal for that claim row and is the **only** state that releases the resource identity key for a later claim row. The finite release pair is: (a) release_mode=UNVERIFIED_ABANDONMENT with release_reason_code=UNVERIFIED_ABANDONED for an abandoned PENDING_VERIFICATION claim or release_reason_code=UNVERIFIED_REJECTED for a never-activated REJECTED claim; or (b) release_mode=OWNER_RELEASE_TRANSFER with release_reason_code=OWNER_RELEASE_TRANSFER for a claim that has ever been ACTIVE (including one currently REVIEW_REQUIRED). The database invariant must reject every other mode/reason/activation-history combination. An unverified release requires an authenticated verifier, exact disposition reason/evidence and claim_activated_at IS NULL; it does not imply source-owner transfer. A previously active claim requires explicit source-owner release/transfer authority, claim_activated_at IS NOT NULL, session-derived actor, timestamp, reason and evidence. Absence of a current Connection credential, Connection revocation, Connection expiry, Binding disablement or a failed source read does not release an ACTIVE claim.
- Business_ID and the exact resource identity tuple are immutable in a claim row. A later transfer creates a new claim row only after the former claim is explicitly RELEASED; the partial unique index prevents overlapping non-released claims across Businesses.
- If the predecessor and successor use the same canonical resource identity tuple, the verifier requires exact equality of source_system_key + resource_identity_scope + external_resource_namespace_key + external_resource_id. If an ACCOUNT_SCOPED principal transfer changes the namespace, simple resource-ID equality is insufficient: predecessor_transfer_evidence_ref must explicitly attest that the new account principal and new namespace refer to the same transferred external resource. The verifier must not infer equivalence from matching display names, account emails or coincident IDs.
- For ACCOUNT_SCOPED resources, namespace must be the opaque stable identity of the exact verified provider account/principal, not email/display name, credential profile, raw token/secret, caller or LLM. The adapter must attest the scope. Unknown/ambiguous scope fails closed. No additional physical namespace catalogue is assumed by this proposal.
- A shared-workbook/shared-resource tenant model remains excluded. A resource claim belongs to one Business_ID; sharing requires a separate row-level tenant mapping and reviewed authorization model.

#### 3.1.2 Versioned Source Connection authority

Candidate table: `crm_control.source_connections`.

One Source Connection row is one immutable version of the approved integration principal/credential authority for an already claimed resource. Resource identity is inherited through the exact Resource Claim; it is not duplicated as an independently unique resource on every Connection version.

| Candidate field | Contract |
|---|---|
| `source_connection_id` | UUID primary key |
| `business_id` | `TEXT NOT NULL`, immutable tenant FK |
| `resource_claim_id` | Exact Resource Claim reference with composite same-Business FK |
| `connection_version` | Positive monotonic version within one resource claim |
| `credential_binding_mode` | Finite deployment contract. V1 allows only `STATIC_PER_BUSINESS_WORKFLOW_CREDENTIAL`; shared adapter/broker modes are deferred |
| `credential_profile_ref` | Opaque administrative reference to the approved fixed credential profile; never an access token, secret or runtime-selectable n8n credential ID |
| `verified_source_account_principal_ref` | Opaque reference to the exact verified source account/principal that can access the claimed resource; no OAuth token, n8n credential ID or incremental-event secret |
| `connection_authority_evidence_ref` | Evidence that this exact principal/credential boundary is authorized to access the exact parent Resource Claim |
| `verification_status` | PENDING_VERIFICATION, VERIFIED, REJECTED, REVIEW_REQUIRED, DISABLED or REVOKED |
| `enabled` | Boolean, default false; independent from verification status |
| `verified_by / verified_at` | Actor derived from the authenticated database capability/session (for example `session_user::text`); never caller-supplied |
| `disabled_by / disabled_at / disable_reason / disable_evidence_ref` | Required for DISABLED; actor is session-derived and enabled=false |
| `revoked_by / revoked_at / revoked_reason / revocation_evidence_ref` | Required for REVOKED; actor is session-derived; terminal for this Connection version and enabled=false |
| `effective_from / effective_until` | Explicit valid-time interval. `effective_from` mandatory; NULL `effective_until` only with exact owner-approved no-expiry evidence. Physical row check: `effective_until IS NULL OR effective_until > effective_from` |
| `created_at / updated_at` | Database-generated timestamps |

Required keys and invariants:

- `source_connection_id` is the primary key; add `UNIQUE(source_connection_id,business_id)` for the Binding's exact composite tenant FK.
- Composite FK `(resource_claim_id,business_id) → source_resource_claims(resource_claim_id,business_id)`; a Connection can never reference another Business's claim.
- Unique `(resource_claim_id,business_id,connection_version)`; Connection version is positive and monotonic for the exact claim.
- At most one enabled + VERIFIED Connection version per Resource Claim, enforced by a partial unique index on `resource_claim_id WHERE enabled AND verification_status='VERIFIED'`. No time expression in the index predicate.
- A new Connection version starts PENDING_VERIFICATION/enabled=false. It can be enabled only when its parent Resource Claim is ACTIVE, its Business Registry row is ACTIVE, its own status is VERIFIED, and both claim/Connection authority evidence and effective-time checks pass.
- For ACCOUNT_SCOPED claims, the Connection version's verified_source_account_principal_ref must be resolved by the same versioned platform adapter identity contract to the exact canonical stable principal identity key used by the parent claim's external_resource_namespace_key. Reference-string equality is required only where that contract defines both references as the same canonical key; otherwise an authenticated verifier must prove exact identity equivalence. Unknown/non-comparable identity fails closed.
- Credential rotation for the same verified ACCOUNT_SCOPED principal identity may create a new Connection version under the existing ACTIVE claim. A genuinely different account principal cannot inherit the old claim by changing the namespace reference; it requires OWNER_RELEASE_TRANSFER of the old claim and a new claim under the newly adapter-attested namespace. The new claim must retain the prior resource_claim_id and release evidence as transfer provenance.
- For PROVIDER_GLOBAL claims, the adapter-attested global resource identity remains stable; a different accessing principal may create a new Connection version only after evidence proves that it can access the exact same global resource identity.
- A Connection version in REVOKED is terminal and cannot be re-enabled. New principal/credential/authority evidence for the **same Business and same still-ACTIVE Resource Claim** may create the next Connection version. This does not create a second Resource Claim and does not violate resource identity exclusivity.
- Revoking/disabling/expiring a Connection version does **not** release the Resource Claim. If ownership is disputed, set the claim to REVIEW_REQUIRED; if a transfer is authorized, release the old claim under the explicit release process before creating a new Business claim.
- A Binding references the exact `source_connection_id` version. When a new Connection version is created, an exact new Binding version must be verified/enabled against it before resolver use; an old Binding remains fenced to the previous disabled/revoked Connection version.
- Business_ID, resource_claim_id, connection_version, principal and credential-boundary identity are immutable after verification. A change creates a new Connection version; no in-place rewrite of trusted authority.
- Business lifecycle remains independent: enabled=true requires `business_registry.business_status='ACTIVE'`; every resolver call rechecks Business status, claim ACTIVE, Connection state and both effective intervals using one trusted database evaluation timestamp.
- No Source Connection row stores raw resource tokens, OAuth secrets, n8n credential IDs or caller-selected resource locators.

This model preserves an immutable resource identity/ownership claim across Connection authority rotations, while a Connection revocation remains terminal only for that exact authority version. Cross-Business transfer is possible only through explicit non-overlapping claim release/assignment, never by deleting/reusing a Connection row.
 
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

Candidate Resource Claim transition policy (separate from Connection/Binding verification). Claim actors are derived from the authenticated database capability/session; the exact evidence references are validated data and never confer authority to the caller.

| Current claim state | Requested claim state | Allowed only when |
|---|---|---|
| PENDING_VERIFICATION | ACTIVE | authenticated verifier validates exact resource identity, adapter-attested namespace scope, Business ownership, source-owner authority, ACCOUNT_SCOPED principal identity and absence of another non-RELEASED claim; set claim_activated_by/at |
| PENDING_VERIFICATION | REJECTED | verifier records exact rejection reason/evidence; claim_activated_at remains NULL and REJECTED continues to reserve the resource identity |
| PENDING_VERIFICATION | RELEASED | authenticated verifier records release_mode=UNVERIFIED_ABANDONMENT and release_reason_code=UNVERIFIED_ABANDONED with exact abandonment/disposition evidence; claim_activated_at must be NULL; no owner-transfer authority is implied |
| REJECTED | RELEASED | authenticated verifier records release_mode=UNVERIFIED_ABANDONMENT and release_reason_code=UNVERIFIED_REJECTED with exact rejection/disposition evidence; claim_activated_at must be NULL; REJECTED can never be reactivated in place |
| ACTIVE | REVIEW_REQUIRED | authenticated verifier records exact source-owner revocation, principal mismatch, resource identity conflict or other cited uncertainty evidence; all source use is blocked immediately, claim_activated_at remains set and the claim continues reserving the identity |
| ACTIVE | RELEASED | release_mode=OWNER_RELEASE_TRANSFER and release_reason_code=OWNER_RELEASE_TRANSFER; source owner explicitly authorizes release/transfer; exact owner evidence, reason, actor and timestamp are recorded |
| REVIEW_REQUIRED | ACTIVE | a fresh authenticated verifier pass revalidates exact owner authority, resource identity and principal continuity; no operator-only status flip |
| REVIEW_REQUIRED | RELEASED | if claim_activated_at is set, release_mode=OWNER_RELEASE_TRANSFER and release_reason_code=OWNER_RELEASE_TRANSFER with explicit source-owner release/transfer authority are mandatory; record exact evidence/reason/actor/time |
| RELEASED | any other state | prohibited; create a new claim row only after a new source-owner grant/transfer or a separately verified new unclaimed identity. The partial unique claim key prevents overlap |

A claim remains reserved in PENDING_VERIFICATION, ACTIVE, REVIEW_REQUIRED and REJECTED. Only RELEASED removes it from the unique reservation predicate. Enforce the finite release_mode/release_reason_code pairing and its compatibility with claim_activated_at as a database invariant. No deadline, effective_until expiry, missing heartbeat, failed read or elapsed time automatically releases a claim; every release is an explicit audited state transition under one of the two release modes. A never-active claim may be released only through UNVERIFIED_ABANDONMENT; a formerly active claim requires OWNER_RELEASE_TRANSFER and source-owner release/transfer evidence. Releasing a claim atomically disables every enabled child Connection version; all child Bindings become unusable because the resolver requires the parent claim to remain ACTIVE. Connection version revocation alone does not change claim status or free the resource identity.

Candidate Connection/Binding state transition policy. Actor identity in claimed_by / released_by / verified_by / disabled_by / revoked_by is populated only from the authenticated database session/capability (for example `session_user::text`); no API parameter or caller text may set it. Source-owner manifest/evidence references are data to validate, not proof that the requester is an authorized verifier or releaser.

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
- **Preserve the existing M005 hold API's actual concurrent outcome:** frozen `place_business_retention_hold` performs a plain, non-locking active-hold pre-read before INSERT. The C1 `BEFORE INSERT` trigger is therefore the first shared Business/policy lock in that legacy call path. Sequential duplicates normally return the existing `duplicate_noop` pre-read result. Two concurrent calls may both pass that pre-read; after the C1 trigger serializes their INSERT paths, the second may receive the active-hold unique-constraint SQLSTATE rather than `duplicate_noop`. The unique index remains the final guard and must prevent a second active row. Do not claim the generic frozen M005 function guarantees an idempotent `duplicate_noop` response under contention.
- If a stable idempotent outcome is required at the future C1 API boundary, use one of two explicit choices: (a) a C1-specific wrapper acquires Business Registry parent `FOR UPDATE` → exact active policy `FOR UPDATE` before its own active-hold re-read, then returns `duplicate_noop` when present and calls the authorized insert path only when absent; or (b) leave the M005 call path unchanged and map only the exact known active-hold unique-constraint conflict in the trusted caller to a bounded duplicate/blocked result. Do not change the generic M005 function body or broaden direct table grants.
- add a C1-only `BEFORE INSERT` trigger on `crm_control.retention_holds` scoped strictly to `record_class='source_binding_audit'`. It first locks the exact existing `business_registry` parent row for `NEW.business_id` with `SELECT ... FOR UPDATE` (existence/scope only; do not require Business ACTIVE because a hold must remain possible for suspended/offboarding/terminated tenant history). Only then does it resolve exactly one active `crm_control.retention_policies` row matching `NEW.business_id + NEW.record_class + NEW.policy_id` and lock that policy row with `SELECT ... FOR UPDATE`; it revalidates all key/status fields after locking. Missing, inactive, mismatched or ambiguous parent/policy rejects the hold. The C1 hold insert, writer, purge and transfer all follow Business Registry row → Business policy row → Claim/Connection/Binding row → audit/event row. Frozen M005 function bodies and generic hold behavior remain unchanged;
- require the C1-specific purge function to resolve and lock the exact `crm_control.business_registry` parent row `FOR UPDATE` first (existence/tenant scope only; do not require ACTIVE because expired audit for a suspended/offboarding/terminated Business may still need retention processing), then resolve and lock the exact active Business `source_binding_audit` policy row using `SELECT ... FOR UPDATE`, revalidating Business_ID/class/policy_id/status before checking active holds. Only after the policy lock and a successful unambiguous clear-hold result may it select due audit rows `FOR UPDATE SKIP LOCKED` and redact the fixed approved columns. A missing/ambiguous/held/unavailable policy or hold result means no purge;
- require the C1 cross-Business transfer to lock both policy rows using the same `FOR UPDATE` serialization point, in ascending Business_ID order, before any hold check/claim mutation/audit write. Transfer and purge follow the same Business → policy → Claim/event lock ordering;
- this shared Business-parent + policy-row lock order serializes hold insertion against C1 purge/transfer: every one-Business hold, purge or audit writer first locks that Business Registry parent row `FOR UPDATE`, then locks the exact active source_binding_audit policy row `FOR UPDATE`, then accesses Claim/Connection/Binding or audit/event rows as required. A hold transaction that commits first is visible and blocks later purge/transfer; a purge/transfer that commits first is ordered before a later hold commit. Cross-Business transfer locks both Business rows in ascending Business_ID order, then both policy rows in the same order, then Claim/event rows. No path may acquire a Claim/policy/hold lock and then attempt to acquire an earlier Business lock. Lock acquisition/revalidation failure rolls back the C1 operation;

**Required static / synthetic acceptance assertions before any physical test:**
1. An instrumented cross-Business transfer proves both Business Registry parent locks are acquired in ascending Business_ID order, then both exact active `source_binding_audit` policy rows are acquired `FOR UPDATE` in the same order, before any hold read, claim lock/status change, successor insert or audit insert.
2. A one-Business C1 purge proves the Business Registry parent lock precedes the exact policy-row `FOR UPDATE`; active-hold evaluation occurs only after that policy lock, and target event rows are selected `FOR UPDATE SKIP LOCKED` only after a clear hold result.
3. A two-session hold-vs-transfer test proves a committed hold blocks the entire transfer before predecessor release/successor insert/events; if transfer holds policy locks first, hold insertion waits until transfer commits and is ordered after it.
4. A two-session hold-vs-purge test proves the same lock order and no event redaction occurs when a hold commits first.
5. Model the M005 non-locking duplicate pre-read race: two concurrent same-Business/class calls may both pass the pre-read; the C1 insert trigger then serializes Business/policy locks, one inserts and the other receives the exact unique-hold conflict (or a C1 wrapper returns duplicate_noop after its own locked re-read). Assert exactly one active hold row. Separately assert a later sequential duplicate returns the M005 pre-read duplicate_noop.
6. Reverse-direction transfers lock both Business and policy rows in ascending Business_ID order and complete or fail deterministically without deadlock/partial state.
7. Inject a failure after predecessor RELEASED but before paired events/commit; transaction rollback must restore the predecessor reservation and leave no successor or audit event. Verify successful transfer leaves exactly two events with one Business_ID and the correct own policy each.

These are test-design assertions only; they have not been run. The future PostgreSQL stage acceptance must be separately claimed and must not target `crm_state` or `n8n_core`;

- approve its retention clock, positive duration, redaction disposition and required retained metadata;
- seed/validate one active per-Business policy through the existing M005 retention namespace;
- connect every Resource Claim assignment/release/review event and every Connection/Binding verification/status/enable/disable/revoke event to the exact Business_ID + record_class policy assignment;
- for a cross-Business OWNER_RELEASE_TRANSFER, require the two separate same-transaction Business-scoped audit events described in §3.1.1, each with its own Business_ID and active retention_policy_id, plus one shared transfer_operation_id and paired opaque claim references;
- fail closed when the policy/hold lookup is missing or ambiguous.

Do not invent a 30/90/365-day duration. Until that gate is closed, C1 may retain pending design/preflight artifacts only; it must not claim a fully audited Resource Claim / Connection / Binding lifecycle. The one source_binding_audit class is proposed to cover all three C1 lifecycle layers; it does not currently exist in M005 and cannot be used until its class and per-Business policy are approved.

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