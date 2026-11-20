# Package B — Safe V1 Engineering Defaults and Gated Implementation Slice
**Date:** 2026-11-20  
**Status:** Engineering implementation baseline for synthetic control-plane work; real source cutover and Config activation remain gated.  
**Authority:** Package B canonical Config Revision Engine baseline, shared Phase 1/Phase 4 contract, Package A/M005 implementation and the platform owner's instruction to choose the simplest structurally compatible V1.

## 1. Purpose and scope split

Package B will be delivered in two independently verifiable layers:

1. **Synthetic control-plane core:** immutable Config revision history, server-owned current pointer, exact schema-version validation, approval/activation APIs, idempotency, CAS, tenant scope and M005 retention. This layer can be built and tested in the disposable PostgreSQL 17.11 environment using synthetic Business IDs and fixture-only domain/source/evidence rows.
2. **Real business onboarding/activation:** any legacy Sheet read/import, Pilot_Business_Config write/projection, source binding, money-unit verification, price-dependent behavior, runtime adapter and workflow integration. These remain separately gated and are not part of the synthetic core release.

The first layer is an additive infrastructure candidate, not permission to activate real configuration or claim a live cutover.

## 2. Selected V1 defaults

### 2.1 Source and tenant authority
- Do not read, write, migrate or dual-write `Business_Config_Master` or `Pilot_Business_Config` in this slice. Their live state and current header/token vocabulary remain unverified.
- Do not choose an operational cutover point. No legacy record is imported. The future one-time import must reconcile the exact legacy Business_ID to the canonical Registry and preserve any approved legacy Config_Version string exactly.
- Business_ID is always taken from the canonical Business Registry / trusted function context. A snapshot field, Sheet cell, caller or LLM cannot select tenant scope.
- Business Profile remains separate. Do not create a Profile revision ledger as part of Package B.

### 2.2 Revision identity, state and version
- Use the internal field `revision_status`; do not map or reuse the unresolved legacy/Pilot `Status` field.
- V1 states: `DRAFT`, `VALIDATED`, `APPROVED`, `ACTIVE`, `SUPERSEDED`, `REJECTED`, `CANCELLED`. `EXPIRED` is derived from the UTC validity interval and is not a mutation of Business lifecycle.
- Allowed transitions: DRAFT→VALIDATED/CANCELLED; VALIDATED→REJECTED/APPROVED; APPROVED→ACTIVE; prior ACTIVE→SUPERSEDED in the same transaction as replacement activation. Editing is allowed only while DRAFT. A post-validation change requires a new draft.
- Generate a monotonically increasing per-Business `revision_sequence` inside PostgreSQL for ordering and diagnostics. `config_version` remains TEXT and is generated as an opaque display label `r<revision_sequence>` for new V1 revisions; no runtime chooses “latest” by text or timestamp. A future authorized legacy import preserves its exact source label and does not lexically compare it.
- `revision_id` is a server-generated UUID. `schema_version`, `revision_id`, `config_version`, `revision_sequence`, Profile version and deployment/template release are distinct values.
- One Behavior Config stream and one current pointer per Business_ID in V1. No per-channel/per-branch/per-product configuration matrix.

### 2.3 Snapshot envelope and safe JSON boundaries
- Use one canonical outer envelope `business-config/v1`, stored as PostgreSQL JSONB and hashed from its canonical JSONB text using SHA-256.
- The envelope has an exact allowlist of the seven logical fields: `response_style_json`, `enabled_domains_json`, `domain_configs_json`, `data_sources_json`, `business_policies_json`, `field_mappings_json`, `relation_rules_json`. Each populated field carries its own `schema_version`. Null/omitted remains distinct from false, empty object or empty list.
- `response_style_json` V1 supports only optional Boolean `greeting_enabled`, `emoji_enabled`, and `offer_help`; string-to-Boolean coercion and arbitrary prompt/tone text are rejected.
- `enabled_domains_json` can contain only unique, uppercase domain keys present in the separate platform-owned domain catalogue. Enabling a domain is configuration intent only; it does not activate workflow execution, source access, Qdrant, external AI, channel or send permission.
- `domain_configs_json` is accepted only when a matching versioned domain schema is registered in the domain-schema catalogue. Each domain has its own schema version and exact setting-key allowlist. An unknown or unregistered domain/schema fails closed.
- `data_sources_json`, when present, stores logical aliases only (bounded alias key, source type and human-readable source name). It cannot carry workbook/document IDs, tab IDs, URLs, Drive principals, credential references, access modes, field allowlists, row filters or permissions. It is never used by a runtime resolver.
- Keep `business_policies_json` non-operational until its time-basis, approved timezone, DST/cross-midnight behavior, counter scope/window and atomic enforcement contract exist. An unregistered policy schema is rejected, not passed through.
- Keep `field_mappings_json` and `relation_rules_json` non-operational until the verified Source Binding schema, canonical domain fields, transform catalogue, relation catalogue and cardinality policy exist. Never accept scripts, SQL, JavaScript, regex execution or arbitrary predicates.
- `indexer_configs` is explicitly outside Behavior Config and must not be copied into `domain_configs_json`.
- The last verified `Price_Currency_Unit` target type was required/non-nullable STRING. Preserve that external constraint. It is a separate controlled Config value, not a respondent-supplied JSON alias. The Config infrastructure can be built without inventing it, but **real revision activation is blocked** until Package C1 + D provide the exact verified Source Binding, money-unit/v1 profile and matching Operator Verification Evidence. No placeholder, IRR/Toman default or unverified scalar is acceptable.
- Locale/Timezone remain optional/unconfigured in this slice. No inference from phone, country, address, locale, server clock or customer message.

This staged allowlist does not discard the seven field boundaries; it activates only fields whose deterministic schemas and dependencies are already structurally bounded. Other fields remain explicitly unsupported until their owner/catalogue prerequisites exist.

### 2.4 Approval and capability boundary
- `crm_platform_admin` may create/update DRAFTs and request deterministic validation.
- `crm_config_approver` is a separate NOLOGIN capability; the approver must differ from the draft creator and approve the exact immutable `snapshot_hash`.
- `crm_config_activator` is a separate NOLOGIN capability; it must activate only the approved hash against the expected current revision and an exact activation-evidence record. It cannot edit or approve.
- `crm_runtime` receives only an exact current-config read/pin API when later integration is separately released. No direct table SELECT/DML/DDL, draft/history access, retention administration or arbitrary Business lookup.
- No separate audit-reader or Sheet-projection role in this slice. No Sheet projection/outbox is created while there is no authorized live Sheet interface; the canonical PostgreSQL pointer is authoritative.
- All new capability roles are NOLOGIN and provisioned outside migration. CI uses separate synthetic NOLOGIN principals. No password/credential/login account is placed in SQL.
- The Config API records actor, reason, evidence, idempotency key and request fingerprint. No caller-supplied role or approver name is trusted.

### 2.5 Activation dependency gate
- The revision ledger/current pointer can be tested synthetically before real Price_Currency_Unit verification.
- Activation requires Business Registry status ACTIVE, the expected-current CAS, an approved exact snapshot hash, valid UTC interval, and an activation-evidence row binding the same Business_ID + Revision_ID + Config_Version + Snapshot_Hash to a verified Source Binding and verified Money Unit Profile / operator evidence.
- The activation-evidence table is an interface only in this slice. No runtime, business admin or Config approver can insert/update it. Only future separately approved C1/D verification APIs may create evidence. The test fixture may insert a clearly synthetic evidence record inside a rollback-only transaction.
- No active Config or price-ready state is seeded for existing Businesses. No API automatically creates a positive readiness row.

### 2.6 Retention
Add two Business-scoped M005 classes in the Package B migration:
- `business_config_revision_snapshot`: 365 days from superseded/rejected/cancelled terminal event. Current ACTIVE, DRAFT, VALIDATED, APPROVED or otherwise pending revisions have no expiry clock. Redaction clears only the snapshot body; revision ID, Business_ID, Config_Version, Schema_Version, Snapshot_Hash, status, event times and references remain. A redacted snapshot cannot be used as a rollback source.
- `business_config_revision_audit`: 365 days from each audit event. Redaction clears bounded event metadata only; actor, event type, revision reference, idempotency key/fingerprint, timestamp and minimum approved evidence reference remain.

Both use exact Business_ID + record_class composite policy assignment, existing M005 Business holds and the bounded retention worker. No implicit Platform policy fallback. Since Sheet projection is not built here, do not add a separate `business_config_projection` class. Config snapshots remain available while current; only terminal non-current revisions start the snapshot clock.

### 2.7 Physical migration identity
- The next unused physical migration slot is `006_phase1_business_config_revision_engine`. This is an additive Package B migration after 005 and does not alter M001–M005.
- The earlier conceptual M006 label was reserved for poll safe-ack. Because no poll migration/file/ledger row was created and polling remains deferred, the Config Engine takes the next actual physical slot; if polling is later introduced, it receives the next unused slot (`007_phase1_provider_poll_safe_ack`) with its own explicit manifest and cutover tests.
- The legacy `005_phase1_provider_update_poll_state.sql` remains unchanged and excluded. No wildcard migration discovery.

## 3. V1 API contract for the synthetic core

Implement exact bounded database operations:
1. `create_business_config_draft`: create server-generated Revision_ID/sequence/Config_Version, scoped to an existing canonical Business_ID and expected current pointer; idempotent by Business_ID + key + request fingerprint.
2. `update_business_config_draft`: update only a DRAFT snapshot; recalculate the database-owned hash; cannot change tenant, identity, sequence, previous revision or Config_Version.
3. `validate_business_config_draft`: deterministic fixed-schema validation; a failed validation does not advance state or pointer.
4. `approve_business_config_revision`: separate approver, exact snapshot-hash compare, required bounded reason/evidence; changed hash requires a fresh validation/approval.
5. `activate_business_config_revision`: one transaction; lock Business Registry then Config stream in a fixed order; require expected-current Revision_ID, ACTIVE Business, approved exact hash, valid-time interval and matching C1/D evidence; supersede prior current revision, update pointer and append audit atomically.
6. `read_current_business_config`: read-only, trusted Business context, current pointer only; no draft, arbitrary history, secret, source locator or cross-Business result.
7. `create_business_config_rollback_draft`: copy a still-retained approved/superseded snapshot into a new DRAFT with a new Revision_ID and fresh validation/approval; never mutate history. A redacted source is ineligible.
8. `pin_business_config_to_response_batch`: optional additive FK from an existing response batch to one exact revision; idempotent for the same revision and conflict for a different revision. No main workflow call is enabled by this migration.

Use database-calculated SHA-256 of canonical JSONB, bounded text/JSON sizes, fixed SQL/schema allowlists, exact permissions and fixed `search_path` for SECURITY DEFINER functions. Same key/same fingerprint returns the original outcome; same key/different fingerprint returns an idempotency conflict. Simultaneous activation of the same expected pointer has exactly one winner.

## 4. Acceptance boundary

Required synthetic tests:
- policy seeding for already-registered Businesses and bootstrap seeding for future registrations;
- no Business/Platform policy fallback and exact composite FK enforcement for both new classes;
- schema envelope/version/unknown-key/type/null-vs-omitted/size/depth/list/domain-catalog checks;
- forbidden source locators, credentials, code, indexer_configs, consent and provider permissions rejected;
- same Config_Version allowed across different Businesses but duplicate within one Business rejected;
- snapshot hash recomputed by DB; attempted caller hash/timestamp/Business_ID tampering rejected;
- draft-only mutation, validated/approved snapshot immutability, and stale hash approval rejection;
- exact separate approver/activator role tests and runtime direct table DML/DDL/history denial;
- current pointer uniqueness, expected-current CAS, same-key replay and changed-fingerprint conflict;
- two-session concurrent activation: exactly one winner, one version_conflict, no partial audit/pointer state;
- activation blocked when Business inactive, money-unit/source evidence missing/stale/mismatched, or revision not approved/effective;
- successful activation only with synthetic C1/D evidence; no production evidence is fabricated;
- current, pending and held snapshots are not purged; superseded redaction preserves identity/hash/audit and blocks rollback from redacted content;
- audit retention and separate hold/purge namespace; worker cannot change current pointer, Business lifecycle or source authorization;
- guarded reverse rollback removes only M006 objects/columns and refuses when retained references make rollback unsafe.

## 5. Explicitly deferred — not blockers for synthetic core, blockers for real use

- Fresh Google Sheets/Data_Dictionary read; exact live headers, allowed metadata tokens, current rows/protected ranges.
- Legacy Business_Config_Master import, field mapping, source ownership, cutover or disablement; no dual-write or fallback.
- Any actual Pilot_Business_Config write or Sheet projection.
- Business_Profile schema/version/cardinality and Profile migration.
- Real Price_Currency_Unit serialization/value/evidence; Source Binding C1 and Package D.
- Business_Policies scheduling activation, timezone ownership and frequency-counter service.
- Domain-specific settings until a versioned domain schema is registered; Field_Mappings and Relation_Rules until C1 source schema and allowlists exist.
- Source Resolver/Sync, Qdrant, External-AI, channel/consent/provider permissions and n8n integration.
- Real tenant/business activation, legacy Business_ID backfill, customer/price/source reads or sends.

These constraints keep the system fail-closed while allowing engineering to complete and prove the reusable revision engine independently. No item above authorizes applying migrations to live `crm_state`, changing workflows, credentials, grants, Google Sheets, Qdrant, provider endpoints or deployments.

## 6. Supersession and source references

This addendum supplies selected engineering defaults for the synthetic Package B core. It does not erase the canonical Package B logical baseline; its OPEN real-source/metadata/activation gates remain in force. Where this addendum resolves routine technical choices, it supersedes older recommendation wording and questionnaire items in the 2026-11-19 Package B plan.

- `PHASE1_PHASE4_BUSINESS_CONFIG_REVISION_ENGINE_CANONICAL_BASELINE_V1_2026-11-19.md`
- `docs/superpowers/plans/2026-11-19-business-config-revision-engine-release-plan.md`
- `PHASE1_PHASE4_IMPLEMENTATION_BASELINES_AND_GATED_EXECUTION_ROADMAP_V1_2026-11-19.md`
- `PHASE1_PHASE4_ENGINEERING_DEFAULTS_AND_SIMPLIFICATION_DECISIONS_V1_2026-11-20_FA.md`
- `PHASE1_PHASE4_MONEY_UNIT_PROFILE_PRICE_EVIDENCE_AND_GUARD_CANONICAL_BASELINE_V1_2026-11-19.md`
