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
