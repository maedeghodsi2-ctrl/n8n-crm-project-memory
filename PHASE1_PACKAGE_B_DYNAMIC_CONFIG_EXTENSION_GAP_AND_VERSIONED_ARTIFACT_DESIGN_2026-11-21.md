# Phase 1 — Package B Dynamic Config Extension Gap and Versioned Artifact Design

**Date:** 2026-11-21  
**Operation:** P1-027  
**Classification:** DOCS-ONLY / STATIC-M006-IMPLEMENTATION-READ / DESIGN RECOMMENDATION / NO_DDL  
**Status:** TARGET CONTRACT PROPOSAL — PHASE 4 / OWNER REVIEW REQUIRED

## 1. Executive result

Package B already provides a sound immutable, tenant-scoped Config revision lifecycle. It does **not yet implement the full owner-directed Data Analyzer target**.

The current M006 validator:
- accepts only the bounded `business-config/v1` snapshot shape;
- recognizes `business_policies_json`, `field_mappings_json`, and `relation_rules_json` as top-level keys but returns `unsupported_feature` when any is non-null;
- does not include `indexer_configs_json` in the allowed top-level key list;
- accepts `domain_configs_json` only as a shallow settings object whose keys must be listed in M006's Config-settings schema catalogue, and rejects nested object/array values.

The historical owner-directed target is broader: one stable Config format, with Business-specific `domain_configs`, `field_mappings`, `relation_rules` and `indexer_configs` generated from the actual Business sources by a future Data Analyzer. CRM remains fully variable per Business; raw sources are not rewritten.

**Recommendation:** keep M006 V1 behavior unchanged. Define an additive, explicitly versioned Config contract (candidate `business-config/v2`) with strict section-specific validators and a single immutable Config revision/hash as the source of truth. Data Analyzer output is only a proposal until deterministic validation and independent owner approval. Field mappings must remain separate from Source Binding permissions: a mapping never grants Read, Filter, External-AI, Qdrant or provider authority.

This is a design recommendation only. It does not create a new Package B migration, alter M006, change the C1 proposal, or authorize actual source reads.

## 2. Exact M006 facts (read-only source review)

Source: `database/migrations/006_phase1_business_config_revision_engine.sql`  
Blob SHA: `1fe94257d184a43d57248e64a00d302bbb67d17f`

### 2.1 Existing immutable revision anchor

`crm_control.business_config_revisions` already provides:
- `business_id TEXT NOT NULL`;
- immutable `revision_id`;
- per-Business `revision_sequence` and `config_version`;
- `schema_version='business-config/v1'`;
- `config_snapshot JSONB` and database-generated SHA-256 `snapshot_hash`;
- exact candidate key `UNIQUE(revision_id,business_id)`;
- same-Business `previous_revision_id` / rollback-source references;
- DRAFT → VALIDATED → APPROVED → ACTIVE → SUPERSEDED lifecycle, with CANCELLED/REJECTED terminal paths;
- independent validator, approver and activator capabilities;
- independent approval and activation actors;
- one current ACTIVE revision pointer per Business and CAS-style pointer update;
- audit and retention assignment.

This is a strong existing anchor for one immutable Business-specific Config/mapping snapshot. A future response/Binding may pin the exact `(revision_id,business_id)` and `snapshot_hash`; a mutable current pointer must not change the snapshot halfway through an execution. The exact Binding FK/linkage must be separately reviewed against C1 before any DDL.

### 2.2 Current validator envelope and bounds

`validate_business_config_snapshot(jsonb)`:
- requires an object;
- rejects a serialized payload above 65,536 bytes;
- rejects unknown top-level keys;
- accepts only `schema_version='business-config/v1'`;
- bounds enabled domains and Data Source aliases to 16;
- requires domain keys to exist and be active in the platform-owned Domain Catalog;
- limits response-style keys and their types;
- treats Data Sources as logical aliases only and disallows URI-like locators.

### 2.3 Domain Config is currently settings-only

M006 `business_config_domain_schema_catalog` is keyed by `(domain_key,schema_version)`, but its payload is only `allowed_setting_keys text[]`. It validates the keys inside a Config `settings` object. It is not a source-record schema, source-field catalogue or permission registry.

For `domain_configs_json`, the current validator:
- expects `schema_version='1.0'`, a `domains` object, and per-domain `config_schema_version` + `settings`;
- checks every settings key against `allowed_setting_keys`;
- rejects nested JSON objects and arrays as `domain_setting_nested_value_not_allowed`.

### 2.4 Other dynamic sections are currently closed

The top-level key allowlist contains `business_policies_json`, `field_mappings_json` and `relation_rules_json`, but an explicit validator loop returns `unsupported_feature` for any non-null value in these sections.

`indexer_configs_json` is not in the top-level allowlist and would currently fail as an unknown snapshot key.

**Do not represent these sections as currently supported.** The current Config Engine is a validated V1 subset, not the completed Data Analyzer contract.

## 3. Owner-directed target and section ownership

The historical owner design (2026-08-29) states:
- Core Workflow and Config format remain stable;
- Business logic and Domain schema vary by Business;
- CRM schema is fully variable by Business;
- raw Product/Service/CRM sources remain unchanged;
- Data Analyzer inspects each Business's actual sources and proposes Business-specific Config;
- `domain_configs`, `field_mappings`, `relation_rules` and `indexer_configs` are Business-specific;
- adapters map Business-specific raw structures into shared consumers.

Candidate responsibilities below are logical intent only; exact JSON shapes and version identifiers still require approval.

| Section | Owner / purpose | Must not grant |
|---|---|---|
| `response_style_json` | Narrow conversational presentation settings; current V1 only supports optional Boolean `greeting_enabled`, `emoji_enabled`, `offer_help` | Arbitrary prompt/tone text, provider/channel permission, consent, template or send eligibility |
| `enabled_domains_json` | Selection of up to 16 unique active platform capability-domain keys | Source existence, Connection/Binding, read permission, credential, workflow activation or Qdrant provisioning |
| `domain_configs_json` | Business-specific domain behavior and bounded settings for supported capability domains | Workbook/tab selection, source permission, SQL/JS/formula execution |
| `data_sources_json` | Optional stable logical aliases for backward compatibility/display; current V1 permits up to 16 aliases | Physical workbook/document/tab IDs, URL, principal, credential, access mode, columns, filters or authorization |
| `field_mappings_json` | Logical Business field/concept → exact physical source field mapping for a verified source schema | Read permission, filters, External-AI, Qdrant, credentials |
| `relation_rules_json` | Explicit Business-specific relation/join semantics between declared logical records/fields | Inferred joins, arbitrary query code, cross-tenant reads |
| `business_policies_json` | Narrow business contact windows/quiet hours and bounded frequency caps, only after their own nested schema and counter/time semantics are approved | Consent/START/STOP, legal or marketing permission, sender-line/recipient/provider eligibility, purpose/template approval, delivery entitlement, API credentials, source access, External-AI, Outbox or dispatch authority |
| `indexer_configs_json` | Business/domain-specific projection/indexing configuration for a separately approved indexing consumer | Qdrant collection/URL/credential selection or Qdrant write permission |

### 3.1 Response Style, Enabled Domains and Data Sources — compatibility boundaries

These three existing V1 sections must not be absorbed into the dynamic Data Analyzer feature set:

- **Response Style:** M006 currently accepts only `schema_version='1.0'` plus optional Boolean `greeting_enabled`, `emoji_enabled` and `offer_help`. Omission is distinct from explicit false. The earlier Phase 4 boundary document leaves even these nested fields in DRAFT/OPEN pending approval; no free-form prompt, unrestricted tone instruction or provider permission may be added.
- **Enabled Domains:** M006 currently accepts a `schema_version='1.0'` object with exactly `enabled_domains`; the array is capped at 16, duplicates are rejected, and each value must match the platform key format and an active row in `business_config_domain_catalog`. This remains feature selection only. It does not grant a source read, Connection/Binding, credential, deployment/activation, Qdrant or data-transfer permission.
- **Data Sources:** M006 currently accepts a `schema_version='1.0'` envelope with exactly two top-level keys (`schema_version`, `aliases`), and caps the `aliases` object at 16 entries. Each alias key must match `^[a-z][a-z0-9_]{0,31}# Phase 1 — Package B Dynamic Config Extension Gap and Versioned Artifact Design

**Date:** 2026-11-21  
**Operation:** P1-027  
**Classification:** DOCS-ONLY / STATIC-M006-IMPLEMENTATION-READ / DESIGN RECOMMENDATION / NO_DDL  
**Status:** TARGET CONTRACT PROPOSAL — PHASE 4 / OWNER REVIEW REQUIRED

## 1. Executive result

Package B already provides a sound immutable, tenant-scoped Config revision lifecycle. It does **not yet implement the full owner-directed Data Analyzer target**.

The current M006 validator:
- accepts only the bounded `business-config/v1` snapshot shape;
- recognizes `business_policies_json`, `field_mappings_json`, and `relation_rules_json` as top-level keys but returns `unsupported_feature` when any is non-null;
- does not include `indexer_configs_json` in the allowed top-level key list;
- accepts `domain_configs_json` only as a shallow settings object whose keys must be listed in M006's Config-settings schema catalogue, and rejects nested object/array values.

The historical owner-directed target is broader: one stable Config format, with Business-specific `domain_configs`, `field_mappings`, `relation_rules` and `indexer_configs` generated from the actual Business sources by a future Data Analyzer. CRM remains fully variable per Business; raw sources are not rewritten.

**Recommendation:** keep M006 V1 behavior unchanged. Define an additive, explicitly versioned Config contract (candidate `business-config/v2`) with strict section-specific validators and a single immutable Config revision/hash as the source of truth. Data Analyzer output is only a proposal until deterministic validation and independent owner approval. Field mappings must remain separate from Source Binding permissions: a mapping never grants Read, Filter, External-AI, Qdrant or provider authority.

This is a design recommendation only. It does not create a new Package B migration, alter M006, change the C1 proposal, or authorize actual source reads.

## 2. Exact M006 facts (read-only source review)

Source: `database/migrations/006_phase1_business_config_revision_engine.sql`  
Blob SHA: `1fe94257d184a43d57248e64a00d302bbb67d17f`

### 2.1 Existing immutable revision anchor

`crm_control.business_config_revisions` already provides:
- `business_id TEXT NOT NULL`;
- immutable `revision_id`;
- per-Business `revision_sequence` and `config_version`;
- `schema_version='business-config/v1'`;
- `config_snapshot JSONB` and database-generated SHA-256 `snapshot_hash`;
- exact candidate key `UNIQUE(revision_id,business_id)`;
- same-Business `previous_revision_id` / rollback-source references;
- DRAFT → VALIDATED → APPROVED → ACTIVE → SUPERSEDED lifecycle, with CANCELLED/REJECTED terminal paths;
- independent validator, approver and activator capabilities;
- independent approval and activation actors;
- one current ACTIVE revision pointer per Business and CAS-style pointer update;
- audit and retention assignment.

This is a strong existing anchor for one immutable Business-specific Config/mapping snapshot. A future response/Binding may pin the exact `(revision_id,business_id)` and `snapshot_hash`; a mutable current pointer must not change the snapshot halfway through an execution. The exact Binding FK/linkage must be separately reviewed against C1 before any DDL.

### 2.2 Current validator envelope and bounds

`validate_business_config_snapshot(jsonb)`:
- requires an object;
- rejects a serialized payload above 65,536 bytes;
- rejects unknown top-level keys;
- accepts only `schema_version='business-config/v1'`;
- bounds enabled domains and Data Source aliases to 16;
- requires domain keys to exist and be active in the platform-owned Domain Catalog;
- limits response-style keys and their types;
- treats Data Sources as logical aliases only and disallows URI-like locators.

### 2.3 Domain Config is currently settings-only

M006 `business_config_domain_schema_catalog` is keyed by `(domain_key,schema_version)`, but its payload is only `allowed_setting_keys text[]`. It validates the keys inside a Config `settings` object. It is not a source-record schema, source-field catalogue or permission registry.

For `domain_configs_json`, the current validator:
- expects `schema_version='1.0'`, a `domains` object, and per-domain `config_schema_version` + `settings`;
- checks every settings key against `allowed_setting_keys`;
- rejects nested JSON objects and arrays as `domain_setting_nested_value_not_allowed`.

### 2.4 Other dynamic sections are currently closed

The top-level key allowlist contains `business_policies_json`, `field_mappings_json` and `relation_rules_json`, but an explicit validator loop returns `unsupported_feature` for any non-null value in these sections.

`indexer_configs_json` is not in the top-level allowlist and would currently fail as an unknown snapshot key.

**Do not represent these sections as currently supported.** The current Config Engine is a validated V1 subset, not the completed Data Analyzer contract.

## 3. Owner-directed target and section ownership

The historical owner design (2026-08-29) states:
- Core Workflow and Config format remain stable;
- Business logic and Domain schema vary by Business;
- CRM schema is fully variable by Business;
- raw Product/Service/CRM sources remain unchanged;
- Data Analyzer inspects each Business's actual sources and proposes Business-specific Config;
- `domain_configs`, `field_mappings`, `relation_rules` and `indexer_configs` are Business-specific;
- adapters map Business-specific raw structures into shared consumers.

Candidate responsibilities below are logical intent only; exact JSON shapes and version identifiers still require approval.

| Section | Owner / purpose | Must not grant |
|---|---|---|
| `response_style_json` | Narrow conversational presentation settings; current V1 only supports optional Boolean `greeting_enabled`, `emoji_enabled`, `offer_help` | Arbitrary prompt/tone text, provider/channel permission, consent, template or send eligibility |
| `enabled_domains_json` | Selection of up to 16 unique active platform capability-domain keys | Source existence, Connection/Binding, read permission, credential, workflow activation or Qdrant provisioning |
| `domain_configs_json` | Business-specific domain behavior and bounded settings for supported capability domains | Workbook/tab selection, source permission, SQL/JS/formula execution |
| `data_sources_json` | Optional stable logical aliases for backward compatibility/display; current V1 permits up to 16 aliases | Physical workbook/document/tab IDs, URL, principal, credential, access mode, columns, filters or authorization |
| `field_mappings_json` | Logical Business field/concept → exact physical source field mapping for a verified source schema | Read permission, filters, External-AI, Qdrant, credentials |
| `relation_rules_json` | Explicit Business-specific relation/join semantics between declared logical records/fields | Inferred joins, arbitrary query code, cross-tenant reads |
| `business_policies_json` | Narrow business contact windows/quiet hours and bounded frequency caps, only after their own nested schema and counter/time semantics are approved | Consent/START/STOP, legal or marketing permission, sender-line/recipient/provider eligibility, purpose/template approval, delivery entitlement, API credentials, source access, External-AI, Outbox or dispatch authority |
| `indexer_configs_json` | Business/domain-specific projection/indexing configuration for a separately approved indexing consumer | Qdrant collection/URL/credential selection or Qdrant write permission |

### 3.1 Response Style, Enabled Domains and Data Sources — compatibility boundaries

These three existing V1 sections must not be absorbed into the dynamic Data Analyzer feature set:

- **Response Style:** M006 currently accepts only `schema_version='1.0'` plus optional Boolean `greeting_enabled`, `emoji_enabled` and `offer_help`. Omission is distinct from explicit false. The earlier Phase 4 boundary document leaves even these nested fields in DRAFT/OPEN pending approval; no free-form prompt, unrestricted tone instruction or provider permission may be added.
- **Enabled Domains:** M006 currently accepts a `schema_version='1.0'` object with exactly `enabled_domains`; the array is capped at 16, duplicates are rejected, and each value must match the platform key format and an active row in `business_config_domain_catalog`. This remains feature selection only. It does not grant a source read, Connection/Binding, credential, deployment/activation, Qdrant or data-transfer permission.
- **Data Sources:** M006 currently accepts a `schema_version='1.0'` alias object capped at 16 aliases. Each alias key must match 1–32 lowercase ASCII letters/digits/underscores, starting with a letter. Each alias value must be an object with exactly two keys (`source_type`, `source_name`); both must be strings; `source_type` is at most 64 characters and `source_name` at most 128 characters. `source_name` rejects URI/query-like content matching `://|[?&]`. These values are logical aliases only, never operational locators or authorizations. The earlier contract leaves whether this compatibility field remains needed OPEN; remove it only after legacy consumers are migrated and the owner approves.

The Phase 4 JSON-boundary document is a **design draft, not owner approval**. It identifies Response Style, Domain Config, Data Sources, Business Policies, Field Mappings and Relation Rules as optional/open nested schemas until separately versioned, validated and approved. A parent Data_Dictionary `ACTIVE` or Crosswalk `MAPPED` label does not approve the nested schema. No respondent or LLM may create/write these control-plane sections.

### 3.2 Domain Config

Preserve the distinction:
- M006 Config-settings schema: validates the *shape of configuration values*.
- Physical Source Schema: exact workbook/tab columns and fingerprint for one Binding.
- Canonical domain/interface meaning: shared consumer contract or Business-specific logical schema, still being reconciled in P1-026.
- Business `domain_configs`: Business-specific behavior settings, not a source-row schema or read grant.

Under frozen M006 `business-config/v1`, `domain_configs_json` is currently capped at 16 domain blocks; each block must select an active M006 Config-settings schema and may contain only keys from `allowed_setting_keys` with scalar values. Nested objects/arrays are rejected. This validates Config settings only, not source-row schemas.

A future version must support the nested/object/array shapes actually required by approved domain configs; it must not simply disable the current nested-value check globally. Each field/setting needs an exact type/length/depth/cardinality/enum/extension contract. **Do not merge `indexer_configs_json` into `domain_configs_json`: Indexer Config remains a separate technical contract/owner, and current M006 does not accept it as a snapshot key at all.**

### 3.3 Field Mappings

The field-map section should describe:
- exact logical domain/source alias from the pinned Business Config;
- stable logical field/concept key;
- exact physical source field key;
- expected source type and canonical logical type;
- null/missing/empty/zero/false semantics;
- optional explicitly approved deterministic transform identifier (finite code-owned vocabulary only, not executable user text);
- schema/mapping version and evidence from Data Analyzer/owner approval.

Rules:
- no fuzzy/case-insensitive/display-name mapping;
- no LLM-created mapping authority;
- no SQL, JavaScript, formula, prompt, arbitrary expression, endpoint, secret or credential selector;
- source field must exist in the exact verified physical source schema/fingerprint;
- requested field must separately be in the exact Binding VALUE/RECORD_ID permission; filter use also requires FILTER_ONLY/filter permission;
- new mapping/schema changes create a new immutable Config revision or immutable mapping artifact;
- if only the mapping changes while physical schema is stable, re-verification/new Binding semantics must be defined by the C1/Data Analyzer contract rather than silently mutating the old Binding.

### 3.4 Relation Rules

Relations must be declarative and bounded:
- identify the source and target logical domain/record type;
- use exact logical field keys and an explicitly supported relation type/cardinality;
- validate both endpoints exist in the same Business's pinned mappings/schema artifacts;
- no implicit join inference from similar labels;
- no SQL/JS/formula/regex execution, arbitrary predicate, external API call or dynamic node selection;
- every physical source field used by a relation is still separately authorized by the Binding before read;
- a relation cannot silently trigger a second-domain or cross-Business read.

### 3.5 Business Policies

**V1 scope is deliberately narrow:** `business_policies_json` is reserved for business-defined contact windows / quiet hours and bounded frequency caps, after a dedicated nested schema and counter/time enforcement contract are approved. The older boundary draft lists unresolved semantics including BUSINESS_LOCAL versus RECIPIENT_LOCAL timezone, required timezone evidence, daylight-saving behavior, cross-midnight handling, frequency-cap scope/window, aggregation and atomic counter storage. None is safe to infer or implement from the parent dictionary field alone. M006 currently rejects every non-null `business_policies_json` value as `unsupported_feature`.

These are restrictions on when/how often a message may be considered, **not permission to send**. They cannot override:
- user/customer opt-out or provider-side suppression;
- consent or START/STOP state;
- sender-line or recipient eligibility;
- channel/message-purpose, legal or provider restrictions;
- template approval, provider quota/plan or delivery-report entitlement;
- Source Binding or External-AI permissions;
- response Guard, transaction/Outbox gates or dispatch authorization.

V1 excludes lifecycle actions, follow-up rule definitions, drafting flags and unrestricted prompt/tone text. Q04 business opening hours and Q09 preferred message cap remain separate intake facts; neither creates a send window or permission. The respondent does not directly write this Policy Admin-owned section. Any policy key belonging to another authority plane must be rejected or kept outside this section.

### 3.6 Indexer Config

The canonical shared runtime contract says `indexer_configs` remains separate from `domain_configs` until its target ownership/schema is approved. Preserve that separation.

An indexer config may eventually identify approved logical/physical fields and projection behavior, but:
- the exact tenant and Binding must be resolved server-side;
- it cannot choose a Qdrant URL, collection, credential or tenant predicate;
- read permission, External-AI disclosure and Qdrant projection/write permission are separate;
- a field map or indexer config does not itself authorize source read or vector write;
- C1 V1 creates no indexing worker or Qdrant permission.

### 3.7 Intake, operator and Policy Admin ownership

The V3 questionnaire mapping is conservative and does not grant technical/config authority:
- Respondent answers remain business statements/preferences; the respondent cannot choose Business_ID, Config_Version, status, verifier, timestamp, workbook/tab/resource ID, credential or permission.
- Q02/Q05 may inform an operator-reviewed open-text Business_Category; no fixed industry taxonomy/enum is inferred.
- Q06 is input to operator capability recommendations, not direct `enabled_domains_json`, channel permission or workflow activation.
- Q09 is only a preferred cap; if used, Policy Admin proposes the narrow Business_Policies value under an approved schema and the effective cap is the minimum across the business preference, platform policy, recipient consent and country/provider limits. The preference itself is not send permission.
- Q10 is only a readiness statement; no file/link/source/credential or read permission is inferred.
- `domain_configs_json`, `field_mappings_json` and `relation_rules_json` are operator/platform-owned and schema-gated; `business_policies_json` is Policy Admin-owned, not overwritten directly by respondent preferences.
- `Price_Currency_Unit` remains an internal verified inventory/price-master fact and is not collected from respondent; it stays subject to the separate Package D evidence gate.

The above source documents are design/mapping drafts and historical permission snapshots; they do not activate fields or grant Crosswalk access. In particular, the 2026-11-17 saved Crosswalk audit recorded 148 rows with `Read_Allowed=FALSE` and `Write_Allowed=FALSE`; no `External_AI_Allowed` permission field is assumed or fabricated. This is historical read-only evidence only, not a current live permission check or an access grant. Refresh the exact Data_Dictionary/Crosswalk permission evidence before any future implementation.

## 4. Candidate additive contract strategy (no migration number assigned)

### 4.1 Preserve V1 exactly

Do not relax or reinterpret `business-config/v1`. Its strict allowed keys, 64 KiB cap and current feature behavior remain stable for existing revisions/consumers.

### 4.2 Add an explicitly versioned successor

A future additive Package B change may support a new top-level schema contract such as `business-config/v2` (illustrative candidate, not approved). The validator dispatches by exact supported version:
- V1 continues through the frozen V1 validator path;
- V2 uses a distinct strict validator with explicit section schemas/version identifiers;
- unknown versions fail closed;
- no silent V1-to-V2 coercion or automatic migration of active revisions;
- consumers declare supported versions and reject unsupported snapshots.

Do not merely add new keys to the V1 allowlist while keeping the V1 version string if their nested semantics and required consumers change. Exact successor identifier (v2 versus a separately versioned envelope) remains an approval decision.

#### 4.2.1 Persisted schema-version lifecycle is part of the V2 change

A read of the actual M006 persistence path exposes an additional implementation requirement that cannot be solved in the validator alone:

- `business_config_revisions.schema_version` is physically constrained to exactly `business-config/v1` by a table CHECK.
- `create_business_config_draft` currently inserts the literal `business-config/v1`, independently of any future V2 payload.
- `update_business_config_draft` updates `config_snapshot` but does not update the separate `schema_version` column. A draft therefore needs a same-version invariant: the payload's version must equal the row's pinned `schema_version`; changing format requires a new revision, not an in-place format switch.
- `create_business_config_rollback_draft` copies both the source revision's `schema_version` and its snapshot. A V2 rollback must preserve that pair and pass the matching version-specific validator.
- The common validator is called from later revision lifecycle paths, including validation/activation. Those consumers must continue to revalidate the exact stored version and hash rather than silently interpreting V2 as V1.

Consequently, a later additive Package B implementation must update the persisted version allowlist/constraint, draft-creation version selection, same-version update invariant, version-dispatched validation and rollback/lifecycle acceptance as one coherent migration/contract slice. It must preserve the existing V1 path and fail closed for unknown versions. This is a design requirement only; no M006 source, migration, rollback, runner, manifest or CI file was changed.

### 4.3 Keep one immutable Config revision as the source of truth

The recommended first implementation stores validated dynamic sections inside the same Business Config snapshot, provided the total size/depth/field counts remain bounded. The existing M006 revision/hash/approval lifecycle then protects the entire set as one immutable version.

A separate versioned mapping artifact/catalogue is justified only if:
- schema/field maps must have an independent lifecycle from Config revisions;
- multiple Config revisions legitimately share the same immutable mapping artifact;
- field-level version reuse, audit or compatibility needs cannot be met by pinning Config revision_id.

If such an artifact is introduced, it needs exact same-Business candidate keys/FKs and a single authoritative writer. Do not store duplicate independently editable copies in Config JSON and another registry.

### 4.3.1 Exact Config revision pin and derived field_map_version

For V1, use the immutable Config revision as the only authoritative snapshot pin once Package B supports the dynamic sections:

- The authoritative pin is the exact same-Business `(revision_id,business_id)` plus its `snapshot_hash`; never use Config_Version text, last row, timestamps or a mutable current pointer as the revision identity.
- The trusted request/Response Batch resolves the current revision once at the request boundary and pins `revision_id + business_id + snapshot_hash` for the entire execution. Current M006 already gives Response Batches a same-Business Config Revision reference; later adapters/Binding-aware contexts must preserve the same exact pin.
- The exact `field_map_version` is a **derived fingerprint**, not a second independently editable registry or source of truth.

Recommended derivation:
`field_map_version = SHA256(canonical_normalized({business_id, domain_key, mapping_contract_version, normalized_field_mappings}))`

The platform must define one canonical normalization/serialization routine and one trusted hash producer. Data Analyzer or caller-supplied hashes are hints only and must be recomputed by the trusted Config Engine from the validated JSONB snapshot. The digest is scoped to the Business, domain and mapping-contract version; it does not include Config revision_id, so identical mapping content can retain the same map fingerprint across two different full Config revisions.

Consequences:
- A new Config revision always has its own revision_id/snapshot_hash even if the mapping is unchanged.
- If normalized mapping content is unchanged, field_map_version may remain identical across revisions.
- If a source field, logical destination, transform, record-ID map or mapping-contract format changes, field_map_version changes and the affected Binding must be revalidated/re-versioned before it is used.
- If only unrelated response/business-profile data changes, the full Config revision hash changes but the field-map fingerprint need not.
- A Binding/adapter must compare the exact field_map_version against the mapping section in the exact Config revision pinned for that execution. The map fingerprint is provenance/compatibility identity only; it never grants Read, Filter, External-AI, Qdrant or another capability.
- If a later design deliberately moves mapping to a separate immutable artifact, that artifact becomes the single mapping authority and the Config revision pins its exact same-Business ID/version. Do not leave an editable JSON mapping copy beside an independently editable artifact.

The exact physical C1 field/FK for the Config revision pin remains a Phase 4/C1 design decision. This section defines the semantic authority and hash identity only; it does not change the C1 proposal.

### 4.4 Domain settings schema extension

The existing `allowed_setting_keys` model can remain the minimal Config-settings owner for simple scalar settings. For nested/typed settings, Package B must choose one explicit versioned representation, for example:
- extend the existing Config-settings catalogue additively with typed setting-definition metadata and bounded nested object rules; or
- add a separate immutable Config-section/domain-settings schema document and deterministic validator.

The current table must not be repurposed as a source-record data schema or a Source Binding permission registry. Option and physical key must be chosen with Phase 4 before DDL.

### 4.5 Data Analyzer lifecycle

The future workflow must be:
1. start only after an exact owner-approved source manifest and explicit read permission exist for the exact Business/source/Binding;
2. read only the approved source fields under the exact Source Reader capability; no broad worksheet/customer read;
3. derive a candidate physical schema fingerprint and Business-specific mapping/config proposal;
4. keep the Analyzer output DRAFT/proposal-only, bounded and provenance-linked; it has no authority to publish/activate;
5. deterministic validator checks physical source, logical type/nullability, record IDs, mapping targets and relation endpoints;
6. authorized human/platform review approves exact candidate/revision;
7. immutable Config revision is validated, approved and pinned by hash;
8. only an independently activated revision may be consumed; no Data Analyzer auto-activation.

The Data Analyzer is not authorized or operationalized by this document. No source read is allowed under P1-027.

## 5. Authority and resolver invariants

Every consuming adapter must independently enforce:
1. trusted Business_ID from accepted server/deployment context;
2. exact active Config revision pinned for the execution;
3. exact logical domain in the Platform Domain Catalog;
4. exact Source Resource Claim / Connection / Binding state and same-Business relationship;
5. exact physical source schema version/fingerprint;
6. exact Business-specific mapping artifact/version;
7. each requested physical field/operation/filter is explicitly granted by the Binding;
8. finite row/page/size/depth/count limits and complete snapshot semantics;
9. downstream disclosure/indexing permissions are independently checked by their respective consumers.

A field map cannot promote a denied source field. A domain being enabled does not prove a source is connected. A relation rule cannot trigger an unapproved second-domain read. Indexer config cannot enable Qdrant. Business policy cannot grant provider/recipient consent. LLM output is never schema, mapping, tenant or permission authority.

## 6. Synthetic acceptance outline (not executed)

| ID | Condition | Expected result |
|---|---|---|
| PB-DYN-01 | Existing `business-config/v1` valid snapshot | Existing V1 behavior unchanged |
| PB-DYN-02 | Unknown Config schema version | Reject as unsupported; no fallback |
| PB-DYN-03 | V2 field_mappings section has unknown key/type/shape | Reject before approval |
| PB-DYN-04 | Data Analyzer proposes field map for a source field absent from verified fingerprint | Reject/review_required; no source use |
| PB-DYN-05 | Mapping contains a physical field lacking Binding Read permission | Deny; map does not grant Read |
| PB-DYN-06 | Mapping is from another Business or another immutable revision | Reject exact same-Business/pinned revision mismatch |
| PB-DYN-07 | Relation endpoint references undeclared logical field/domain | Reject; no inferred join/read |
| PB-DYN-08 | Business policy tries to encode recipient/SMS consent or sender eligibility | Reject/separate authority; no messaging permission |
| PB-DYN-09 | Indexer config selects arbitrary Qdrant collection/URL/credential | Reject before any Qdrant operation |
| PB-DYN-10 | CRM Business A and Business B have different field sets | Accept each only under its own approved revision/mapping; no forced common field list |
| PB-DYN-11 | Nested Domain Config contains unknown key or unbounded structure | Reject using exact section schema/limits |
| PB-DYN-12 | Active revision is edited in place or mapping version changes without a new immutable revision | Reject lifecycle mutation |
| PB-DYN-13 | Data Analyzer output lacks source fingerprint / authority provenance / owner approval | Keep DRAFT; no validation/activation/consumption |
| PB-DYN-14 | Config maps a field into a filter role, but Binding lacks FILTER_ONLY grant | Deny filter use |
| PB-DYN-15 | Dynamic section contains SQL, JS, formula, endpoint, prompt or secret | Reject unsupported executable/authority content |
| PB-DYN-16 | V2 draft create → edit → validate → approve/activate → rollback lifecycle | Persisted schema_version always matches the immutable payload version; V1 remains unchanged; unknown/mixed versions fail closed |
| PB-DYN-17 | Two Config revisions contain identical normalized mappings but different unrelated profile/config data | Different revision_id/snapshot_hash; same derived field_map_version |
| PB-DYN-18 | One physical source key, logical destination, transform, record-ID mapping or mapping-contract version changes | Different derived field_map_version; affected Binding is revalidated/re-versioned before use |
| PB-DYN-19 | Caller/Data Analyzer supplies a forged field_map_version hash | Trusted Config Engine recomputes from validated normalized mapping and ignores/rejects the supplied hash |
| PB-DYN-20 | Same mapping payload appears under a different Business_ID or domain_key | Different scoped hash; cross-Business/domain reuse is rejected |
| PB-DYN-21 | A field-map version is unchanged but the exact physical source schema fingerprint changes | Binding provenance check blocks use/requires re-verification; map hash does not override physical-schema mismatch |

These are design cases only. No runner, SQL, CI, database or source operation was created or executed.

## 7. Sequencing and unresolved decisions

Before any implementation claim:
1. Phase 4 / owner confirms exact semantics and allowed ownership for each dynamic section;
2. agree V1 preservation + new schema-version compatibility behavior;
3. decide typed nested Config-schema representation and whether M006 settings catalog is extended or a separate Config-schema contract is needed;
4. define exact Business Config revision and Mapping artifact pin used by the Binding/response context;
5. define Data Analyzer input/output provenance, permissions, draft/approval separation and compatibility/reverification behavior;
6. assign a migration number only after reconciliation with candidate C1 migration sequencing; no Package B migration number is assigned here;
7. produce additive migration/rollback, explicit runner/checksum/CI sequence and synthetic fixtures under a later separate implementation CLAIM;
8. obtain all relevant owner/source/read, retention, role and stage approvals before runtime/source reads;
9. reconcile this recommendation against Phase 4's accessible Universal Data Contract v0.3 workbook and cite exact worksheet + row/cell evidence. Phase 1 did not inspect v0.1/v0.3 workbooks in the accessible GitHub tree or Library results; no claim is made about their actual contents.

The existing 48/48 MU/CG/CE decisions and 13-case C1↔D reference suite are not repeated by this proposal.

## 8. Non-actions / evidence boundary

This is a GitHub documentation/design review only.
- No M006/M007/M008 or other migration/rollback was changed.
- No C1 proposal or shared runtime baseline was changed.
- No SQL, parser/CI, PostgreSQL connection, policy/role/grant or credential was created or used.
- No Data Analyzer/source/Sheets/customer/price row was read.
- No field-mapping/Config row, Source Binding, Qdrant point, n8n workflow, Docker/host/volume, Outbox or provider state was changed.
- No live tenant or business data was used.

**Status:** recommendation only. Package B V1 is unchanged; dynamic Data Analyzer sections remain unsupported by current M006 and require Phase 4 / owner approval before a separately claimed additive implementation.
