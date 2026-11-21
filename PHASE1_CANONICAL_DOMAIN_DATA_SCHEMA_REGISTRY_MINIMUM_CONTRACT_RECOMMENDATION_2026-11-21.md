# Minimum Contract Recommendation — Shared Interface vs Business-Specific Domain Schema

**Date:** 2026-11-21  
**Operation:** P1-026-R1  
**Classification:** DOCS-ONLY / HISTORICAL-OWNER-DESIGN-RECONCILIATION / NO_DDL  
**Status:** Corrected two-option recommendation for Phase 4 / owner review. No registry, schema version, domain key, migration or data row was created.

## 1. Corrected recommendation

The earlier P1-026 draft recommended a universal normalized Product/Service/CRM field catalog. That recommendation is withdrawn. It conflicts with the owner's prior platform design.

The owner-directed design is:
- Core Workflow and Config format remain stable.
- Business logic and Domain schema vary by Business.
- CRM schema is fully variable by Business.
- Raw Product/Service/CRM source data remains unchanged.
- A future Data Analyzer inspects each Business's actual raw sources and derives that Business's domain configuration, field mappings, relations and indexer configuration.
- Adapters map each Business's source structure into shared platform consumers. The platform must not force all Businesses to use one closed source-record field list.

There are **two valid architectural interpretations** of the versioned contract boundary. This document does not choose between them before Phase 4 / owner review:

**Option A — Shared Platform Domain Interface Contract.** A stable, versioned adapter/consumer contract defines operation/result/evidence semantics, type/identity roles and extension behavior. Each Business's physical schema, field list, mappings, relation rules and indexer configuration remain Business-specific in an immutable approved Config revision or mapping artifact. The shared interface must not contain a universal closed Product/Service/CRM field catalogue.

**Option B — Business-scoped canonical domain schema artifact/registry.** A Data Analyzer produces a versioned logical schema for each exact Business + domain from that Business's real source evidence. If stored in a separate registry, its identity must include Business_ID as well as domain and schema version; a global domain + version key would be wrong for fully variable CRM/domain schemas. It must be pinned to the exact immutable Business Config revision or another same-Business mapping artifact. This is not a shared global Product/Service/CRM field list.

The simpler starting point is to use the immutable Business Config revision as the single authority for Business-specific schema/mapping artifacts, then add a separate Business-scoped registry only if a concrete downstream need proves it necessary. This avoids duplicating the same schema in both Config JSON and a second editable registry. Whether C1 source-read actually needs any canonical/interface version field at all remains open.

## 2. Historical owner decision

Source: Library transcript `ادامه-بررسی-گفتگو (27)(1).txt`, 2026-08-29, relevant lines 45220–45470, 45584–45740, 46690–46840 and 49820–49920.

The recorded design explicitly states:
- CORE WORKFLOW = fixed;
- CONFIG FORMAT = fixed;
- BUSINESS LOGIC = variable;
- DOMAIN SCHEMA = variable;
- CRM SCHEMA = fully variable;
- DATA = variable.

It also establishes:
- one Business Config record per Business, with stable identity/context/behavior fields plus dynamic JSON sections;
- `domain_configs`, `field_mappings`, `relation_rules` and `indexer_configs` are Business-specific;
- the same logical concept can map to different physical source names (one Business may use Car/Price/Brand while another uses Vehicle/Cost/Manufacturer);
- relations between products/services/offers are Business-specific rules, not model guesses;
- CRM remains raw/legacy-compatible; a CRM Adapter maps each Business's actual CRM schema into the shared CRM/customer consumer interface;
- the future Data Analyzer proposes a versioned Config from actual Products/Services/CRM sources, then validation and human approval occur;
- raw source values are not silently rewritten or normalized in place.

These are owner-directed target decisions, not evidence of current source permission, current Sheet contents or current M006 support.

## 3. Keep schema/version dimensions separate

| Dimension | Scope and meaning | Existing evidence | Must not be confused with |
|---|---|---|---|
| Runtime envelope/context schema version | Stable internal message/context contract | Shared Runtime Contract; contract-registry authority is still logical/open | Business physical source columns |
| M006 Config-settings schema version | Allowed keys/shape of a Config domain-settings object | M006 business_config_domain_schema_catalog with allowed_setting_keys | Product/Service/CRM source-record schema |
| Physical source schema version + fingerprint | Exact external tab/document layout for one Source Binding | Connection/Binding provenance; M007 records source_schema_version as text evidence | A platform-wide field list |
| Business-specific schema/mapping artifact version | Data Analyzer-approved physical/logical map, domain config, relations and indexer config for one Business | Owner-directed target; should be pinned by immutable Config revision or mapping artifact | Shared platform interface version |
| Optional Platform Domain Interface Contract version | Stable adapter/result/evidence/type-role envelope, if consumers require independent versioning | No separate physical registry identified in 001–008 | A closed Product/Service/CRM field catalog |

No version may be substituted for another. A source header fingerprint does not prove semantic mapping compatibility. A Config settings schema version does not describe raw source columns.

## 4. Current M006 implementation versus owner target

Physical source: `database/migrations/006_phase1_business_config_revision_engine.sql`, blob `1fe94257d184a43d57248e64a00d302bbb67d17f`.

M006 already provides:
- immutable tenant-scoped Business Config revisions;
- config_snapshot JSONB and database-generated snapshot_hash;
- exact candidate key (revision_id,business_id);
- one active revision pointer per Business;
- response batch config_revision_id scoped to the same Business;
- a deterministic Config revision lifecycle.

This is a useful existing versioning anchor for a Business-specific mapping snapshot. A Binding or trusted execution context could pin the exact Business Config revision_id so a later Config edit cannot silently change the mapping used by an in-flight or previously verified Binding. Any FK must preserve same-Business scope.

**Important implementation gap:** the current M006 validator is not yet the full owner-directed Data Analyzer target:
- business_policies_json, field_mappings_json and relation_rules_json are currently rejected with unsupported_feature;
- indexer_configs_json is not currently in the allowed top-level Config snapshot key list;
- domain_configs_json currently accepts only shallow settings validated against M006 allowed_setting_keys, with nested object/array values rejected.

Therefore the historical Data Analyzer design is not fully implemented by the current Config Engine. Package B needs its own separately reviewed additive validator/catalogue change before those dynamic sections can be stored, approved and consumed. C1 must not bypass that gate through arbitrary JSON or an LLM-provided mapping.

## 5. Option A — Shared Platform Domain Interface Contract

If shared consumers require a versioned interface, it should define only:
- operation/result categories and evidence provenance semantics;
- stable record identity and Business/Domain scoping semantics;
- generic type/value-role expectations and bounded extension behavior;
- how unknown Business-specific fields/extensions are carried or explicitly excluded;
- compatibility/version negotiation between Adapter, Resolver, Answer Core and downstream consumers.

It must not enumerate a universal closed Product, Service or CRM source-field list. A Business's schema remains variable and is represented by that Business's approved configuration/mapping artifact.

Under this option, a Binding field named canonical_domain_schema_version would be misleading unless it is explicitly renamed/defined as an interface_contract_version. The contract version may live in adapter release metadata or a platform registry if required; no such physical registry/key is approved today.

## 6. Option B — Business-scoped schema/mapping artifact

If downstream validation needs a separately addressable schema version, use a Business-scoped artifact derived from real source evidence. It is not one platform-global field list.

Candidate identity, if a separate relational registry is genuinely needed:
- business_id (TEXT NOT NULL);
- domain_key;
- schema_version;
- immutable approved schema-definition/fingerprint reference;
- lifecycle/evidence state and Config revision/mapping-artifact linkage.

The candidate identity would need to include Business_ID, domain_key and schema_version, with same-Business referential integrity. A platform-global domain + version key would conflate two Businesses whose CRM/domain schemas differ.

The schema artifact is produced by the Data Analyzer from the exact Business's source evidence and is versioned/approved. It does not rewrite the source. Field mappings, relation rules and indexer configuration remain Business-specific and must either reside in the same immutable Config revision or in one separately governed mapping artifact with an exact immutable link—never two competing writers/sources of truth.

A new source schema or mapping changes the artifact version and triggers a new Binding verification/version where the authorized physical field set or transformation changes. No existing Binding silently follows a new "current" mapping.

## 7. Recommended Binding / execution pinning

C1 source authorization remains narrow:
- exact Resource Claim and Connection version;
- exact physical source resource/tab;
- exact physical source schema version and header fingerprint;
- exact field/operation/filter permissions;
- bounded rows/pages/pagination/completeness/empty-source behavior.

When a Business-specific map is required by the adapter, pin its exact immutable Business Config revision (or another approved mapping-artifact reference) with Business_ID scope. The exact field_map_version is also pinned. A mutable current pointer must not be re-read halfway through a response/snapshot.

The mapping maps the Business's exact physical field keys to that Business's approved logical field semantics. It does not receive extra read/filter/External-AI/Qdrant permission from being present in Config. Binding permissions remain independent and exact.

Before source I/O, the Resolver checks:
1. trusted Business Registry state and exact domain key;
2. Resource Claim/Connection/Binding scope and state;
3. exact physical source version/fingerprint;
4. exact Business Config revision/mapping artifact and field_map_version, if required by that operation;
5. every requested physical field/filter/operator permission;
6. finite adapter limits and snapshot completeness policy.

If the mapping artifact or Config revision is unsupported, unapproved, stale, wrong-Business or incompatible with the source fingerprint, fail closed. Do not infer a new mapping, substitute another Business's revision, or use an LLM to repair the mismatch.

## 8. The C1 canonical_domain_schema_version question

The current Resource Binding baseline includes a logical canonical schema/domain version, but the owner-directed design establishes variable Business-specific source/domain schemas. Phase 4 and the owner must resolve one of these interpretations before the C1 proposal is changed:

1. **Shared interface meaning:** the field refers only to an optional Platform Domain Interface Contract version. It is not a data-field catalogue and need not be a separate source-read registry if the resolver/adapter release already pins it.
2. **Business-scoped meaning:** the field represents the exact Business-specific schema artifact version; then its identity/reference must include Business_ID (and domain/version) or FK through the exact immutable Business Config revision. A global domain + schema version registry is not sufficient.
3. **Not needed for C1:** remove the field from the C1 source-read Binding and introduce the relevant version only at the downstream adapter/normalization/Answer Core/Package D boundary if that is where compatibility is actually enforced.

Do not decide this by guessing a table name. Reconcile it against the canonical Resource Binding baseline and the Phase 4 Universal Data Contract workbook before altering C1.

## 9. Current workbook review dependency

The Phase 4 artifacts Phase4_Universal_Data_Contract_Draft_v0.1.xlsx and v0.3.xlsx were not present in the accessible GitHub tree or the Library search/list result available to this Phase 1 review. This account has **not** inspected either workbook and makes no claim about their sheets, rows or approval state.

Phase 4 should reconcile this recommendation against its accessible v0.3 workbook and report exact sheet/row evidence for:
- whether the canonical contract is a shared interface or Business-scoped schema;
- where per-Business schema, field mappings, relations and indexer config are versioned;
- whether the universal interface is a closed schema or an extensible envelope;
- the intended Source Binding/Config revision linkage.

Do not treat absence from this account's accessible file list as evidence the workbook does not exist.

## 10. Open decisions and safe gates

Before changing the C1 proposal:
1. Phase4/owner chooses Option A, Option B or the split described above.
2. Confirm exact meaning of C1 canonical_domain_schema_version, or confirm it is not needed for source-read authorization.
3. Confirm how immutable Business Config revision/mapping artifact is pinned and how M006 is to support the Data Analyzer sections.
4. Confirm compatibility/re-verification behavior when a Business mapping changes but the physical source schema does not.
5. Preserve exact source-owner manifest/Read permission, M005 retention/hold/purge path, least-privilege role, stage target and no-External-AI/Qdrant gates.

Until then:
- do not create a universal normalized Product/Service/CRM source-field catalog;
- do not invent domain keys, Business schema versions or canonical fields;
- do not insert unsupported mapping JSON into current M006 snapshots;
- do not silently update a Binding's physical or logical mapping;
- keep C1 Binding/Source Reader disabled.

## 11. Evidence boundary

This is a docs-only recommendation. No C1 proposal, shared baseline, M006 migration, SQL/rollback, parser/CI, database, role/grant/credential, source/Sheet/Qdrant, workflow, Docker/host/volume, customer/price, Outbox/provider/SMS or dispatch artifact was changed or exercised.

**Status:** corrected two-option recommendation for Phase 4 / owner review only. Not an implementation plan, migration approval or source authorization.


## 12. Phase 4 v0.3 review reconciliation — P1-026-R2 (2026-11-21)

This addendum responds to Phase 4 review comment 7061331233 and preserves its workbook evidence provenance. It clarifies storage authority and C1 field semantics; it does **not** select the final Owner-governed option or authorize schema rows, migration, or source reads.

### 12.1 v0.3 workbook evidence and intended hybrid

Phase 4 reports that its v0.3 Universal Data Contract draft contains the following logical design (Phase 1 has not independently opened the workbook and does not claim direct workbook inspection):

- **CORE_TABLES, rendered rows 10–13:** `Domain_Packs`, `Schema_Definitions`, `Field_Definitions`, and `Source_Mappings` are distinct logical artifacts.
- **FIELD_DICTIONARY:** schema/field scope is explicit; `business_id` may be absent only for a genuinely reusable platform/domain profile and is present for a Business-specific profile; field definitions are schema-bound and typed, with unit, requiredness, validation, sensitivity, source, and update semantics.
- **THREE-PLUS DOMAIN CROSSWALK:** Automotive/Apparel/Subscription field examples are illustrative, not a mandatory universal Product/Service/CRM field catalogue.
- **Extension semantics:** stable common/core fields may be typed in the shared contract while domain-specific and CRM fields remain governed Business-specific definitions/extensions. CRM schema is Business-scoped; a universal global CRM field list is rejected.

The workbook remains a **DRAFT logical contract**, not approved production DDL, a live schema, a source manifest, a permission grant, or an instruction to create the listed tables.

### 12.2 Two mutually exclusive storage authorities

The implementation must choose one authoritative representation for each Business-generated schema/mapping profile. The same mutable definitions must never be writable in both Config JSON and normalized schema/mapping tables.

**Storage A — one immutable Business Config revision bundle (recommended as the simpler first implementation, subject to capacity proof and Owner approval).**

- The trusted Data Analyzer proposes the complete Business-specific profile; the normal validation and independent approval lifecycle must approve it before use.
- Once Package B explicitly supports the required sections, one immutable same-Business Config revision contains the canonical generated profile: the Business-specific schema/field definitions, domain settings, exact source-to-logical mappings, relation rules, Business Policies within their narrow approved scope, and separately owned indexer settings if that section is approved for inclusion.
- The complete normalized snapshot is stored once; `revision_id`, `business_id`, and `snapshot_hash` pin the exact approved contents. A Binding or response execution pins that revision once at its boundary; it does not reread a mutable current pointer mid-execution.
- The v0.3 `Schema_Definitions`, `Field_Definitions`, and `Source_Mappings` names may remain conceptual vocabulary for the profile's internal structure. They must not also become a second independently editable copy of the same Business-specific definitions.
- Reusable `Domain_Packs` may remain separate only for genuinely reusable platform semantics; they cannot override the Business-specific approved schema or become a second copy of it.
- **Capacity is a real gate:** current M006 limits the serialized Config snapshot to 65,536 bytes. This report does not claim that a realistic high-cardinality CRM profile fits. Before selecting A for implementation, a separate bounded synthetic acceptance group must measure representative maximal Business-specific definitions and test deterministic boundary rejection. No larger limit is assumed here.

**Storage B — normalized immutable Business schema/mapping artifacts as the sole authority.**

- The v0.3-style `Schema_Definitions`, `Field_Definitions`, and `Source_Mappings` (plus any separately required relation/indexer profile artifacts) become the one authoritative immutable representation, if the Owner selects and approves this model.
- The exact artifact identity must be Business-scoped wherever the artifact is Business-specific. A Business-specific schema identity must include `business_id`, `domain_key`, and `schema_version` (or an equally strict immutable ID whose composite reference enforces the same scope). CRM must never resolve through a global shared CRM field catalogue.
- The Config revision stores only exact immutable artifact references/pins and any unrelated Config sections it owns; it does not duplicate the schema, field definitions, or source mappings as separately mutable JSON.
- Each referenced artifact needs an independently defined immutable lifecycle, approval/evidence state, integrity fingerprint, and same-Business referential integrity. The precise physical tables, keys, FK shape, and artifact split are not approved by this recommendation.
- This option may be selected later if profile reuse/lifecycle or measured snapshot capacity makes it necessary. It is a larger implementation and governance change, not an automatic inference from the v0.3 workbook.

**Decision invariant:** A = Config snapshot is authoritative and normalized definitions are not a second editable copy; B = normalized artifacts are authoritative and Config pins their immutable IDs. A mixed model with two editable copies, two writers, mutable cross-pointers, or independent approvals for duplicate contents is rejected.

### 12.3 Conditional recommendation and M006 implementation boundary

The smallest initial implementation remains **Storage A as a provisional recommendation only**, because the existing Config revision already supplies a same-Business immutable snapshot/hash and approval lifecycle. This recommendation is conditional on all of the following:

1. A synthetic high-cardinality profile demonstrates the actual required schema, mapping, relation, and indexer definition set fits within the existing 65,536-byte maximum and approved per-section limits.
2. Package B V2 defines strict bounded validators and a coherent persistence/lifecycle path for every selected section.
3. The Owner approves the authority choice and the exact section contracts.

If the representative profile cannot fit, do not split the profile into duplicate mutable authorities or silently raise the cap. Return to the Owner with measured serialized-size evidence and consider Storage B as the single authoritative immutable artifact model.

The current M006 state must not be overstated:

- The current accepted envelope is frozen `business-config/v1`; its snapshot cap is 65,536 bytes and its strict top-level allowlist remains unchanged.
- `business_policies_json`, `field_mappings_json`, and `relation_rules_json` are currently rejected as `unsupported_feature`.
- `indexer_configs_json` is not currently in the allowed top-level snapshot keys.
- `domain_configs_json` currently permits only bounded shallow scalar settings under M006 `allowed_setting_keys`; nested objects/arrays are rejected.
- The existing immutable Config revision/hash and lifecycle are a useful versioning anchor, **not** proof that the complete Data Analyzer profile can already be stored, validated, approved, or consumed.

Any V2 is a separately reviewed Package B change. It must preserve V1 behavior and include a coherent persisted-version/lifecycle change: schema-version constraint, draft creation, same-version update invariant, strict version-dispatched validation, validation/approval/activation consumers, and rollback. Unknown, mixed, unsupported, over-limit, or partially valid profiles fail closed. This addendum does not implement or authorize that change.

### 12.4 C1 `canonical_domain_schema_version`: separate authority from compatibility

This field is not a source-read permission and must not widen the physical fields or operations a Binding may read. Keep these concerns distinct:

1. **Resource authority (C1 Claim/Connection):** proves the exact Business-controlled resource/account relationship and its lifecycle/ownership evidence.
2. **Physical source evidence (Binding):** pins the exact physical resource/tab, source schema version and header fingerprint, and the exact allowed field, operation, and filter scope. This is the source-read boundary.
3. **Business schema/mapping compatibility (downstream consumer):** pins the exact Business-specific approved schema/mapping profile and exact Config revision or immutable artifact reference where required. The derived `field_map_version` is trusted provenance/compatibility identity, not permission.

The final disposition of the C1 baseline field remains open. These are the bounded alternatives for Phase 4 / Owner reconciliation:

- **C1 retains a shared interface version:** the value means only a stable Platform Domain Interface Contract version (not a canonical source-field list). If that is its purpose, consider naming it `interface_contract_version`; it belongs to adapter/consumer compatibility and need not be a prerequisite for proving Resource Claim/Connection authority.
- **C1 retains a Business-specific schema-profile version:** it identifies the exact immutable approved profile for that same Business + domain. Its reference must enforce same-Business integrity and must never point to a global closed Product/Service/CRM schema. A Config revision pin may serve as the exact immutable anchor if it is the selected sole authority and Package B supports the profile; otherwise the exact immutable artifact ID is required.
- **C1 does not carry this version:** omit it from the source-read Binding only after the Owner approves a shared-baseline reconciliation. Carry any required interface/schema compatibility pin at the downstream adapter, normalization, Answer Core, or Package D boundary where it is actually consumed.

Do not change the C1 proposal or shared Resource Binding baseline under this addendum. Do not make the canonical/interface version a prerequisite for resource ownership proof unless a separately approved consumer contract demonstrates that dependency. A newer schema version must never authorize extra physical source fields; exact Binding permissions remain decisive.

### 12.5 Explicitly open Owner decisions

The following remain decisions, not inferred approvals:

1. Select Storage A or Storage B as the **single** authority for Business-generated schema/field/mapping profiles; Storage A is only the provisional minimum-complexity recommendation pending synthetic capacity proof.
2. Approve the selected schema/mapping section contracts and Package B V2 scope, persisted-version lifecycle, and size/per-section limits.
3. Decide whether C1's `canonical_domain_schema_version` means a shared interface version, a Business-scoped immutable schema-profile version, or is not required at the source-read boundary; reconcile the canonical Resource Binding baseline before any C1 edit.
4. Confirm the exact downstream consumers that require a schema/interface compatibility pin and the mapping-change re-verification behavior.

These Owner decisions are required before changing C1, selecting a physical artifact model, authoring DDL, or implementing V2. Until then, the Phase 1 work may continue only on independent static design and synthetic planning.

### 12.6 Scope and evidence boundary

This P1-026-R2 operation is a document-only reconciliation of Phase 4's reported v0.3 design and the already inspected M006 contract. Phase 1 did not directly open or edit the v0.3 workbook. No workbook contents beyond Phase 4's cited findings are claimed as independently verified.

No C1 proposal, shared baseline, M006 or Package B implementation file, migration, SQL/rollback/DDL, CI/parser, database, role/grant/credential, Source/Sheets/Qdrant, workflow, Docker/host/volume, customer/price, Outbox/provider/SMS or dispatch state was changed or exercised. No source I/O or live tenant data was used.

**Status:** P1-026-R2 review response is recorded for Phase 4 / Owner. Storage authority, size feasibility, C1 field disposition, and implementation approval remain open. No DDL, source-read, or runtime authorization is implied.
