# Minimum Contract Recommendation — Business-Specific Domain Schema and Stable Interface

**Date:** 2026-11-21  
**Operation:** P1-026-R1  
**Classification:** DOCS-ONLY / HISTORICAL-OWNER-DESIGN-RECONCILIATION / NO_DDL  
**Status:** Corrected recommendation for Phase 4 / owner review. No registry, schema version, domain key, migration, or data row was created.

## 1. Corrected recommendation

The earlier P1-026 draft recommended a universal normalized Product/Service/CRM canonical field catalog. That is withdrawn as a V1 requirement because it conflicts with the owner's prior platform design.

The owner-directed design is:
- Core Workflow and Config format remain stable.
- Business logic and Domain schema vary by Business.
- CRM schema is fully variable by Business.
- Raw Product/Service/CRM source data remains unchanged.
- A future Data Analyzer inspects each Business's actual raw sources and derives that Business's domain configuration, field mappings, relations and indexer configuration.
- Adapters map the Business-specific source structure into the stable platform interfaces consumed by shared workflows/agents. A Business must not be forced to rebuild its source to match a fixed universal field list.

**Recommendation:** keep a small, stable **Platform Domain Interface Contract** only if shared downstream consumers require a versioned interface boundary. Do not make it a universal source-record field schema. Treat each Business's detected source schema and field mappings as Business-specific, immutable, approved and versioned configuration/artifact data. The cleanest existing versioning anchor is the immutable Business Config revision, once Package B explicitly supports those dynamic sections.

There may be no need for a separate canonical-domain-data schema registry at the C1 source-read boundary. Phase 4 and the owner must decide whether C1's `canonical_domain_schema_version` means an optional Platform Domain Interface Contract version or should be omitted from C1 and enforced later by the adapter/normalization consumer. Do not change the C1 baseline/proposal unilaterally.

## 2. Owner-directed historical design

Source: Library transcript `ادامه-بررسی-گفتگو (27)(1).txt`, 2026-08-29, relevant lines 45220–45470, 45584–45740, 46690–46840 and 49820–49920.

The recorded owner design explicitly says:
- CORE WORKFLOW = fixed;
- CONFIG FORMAT = fixed;
- BUSINESS LOGIC = variable;
- DOMAIN SCHEMA = variable;
- CRM SCHEMA = fully variable;
- DATA = variable.

It also establishes these implementation intentions:
- one Business Config record per Business, with stable identity/context/behavior fields plus dynamic JSON sections;
- `domain_configs`, `field_mappings`, `relation_rules` and `indexer_configs` are Business-specific;
- the same logical concept can map to different physical source names (for example, one Business may use Car/Price/Brand while another uses Vehicle/Cost/Manufacturer);
- relations between offers/records are Business-specific rules, not model guesses;
- CRM remains raw/legacy-compatible; a CRM Adapter maps each Business's actual CRM into the platform's canonical customer/CRM consumer interface;
- the future Data Analyzer produces a proposed versioned Config from actual Products/Services/CRM sources, followed by validation and human approval;
- raw source values are not silently rewritten or normalized in place.

These are owner-directed design decisions, not evidence of current Source permission or current Sheet contents.

## 3. Keep the schema/version dimensions distinct

| Dimension | Scope and meaning | Existing evidence | Must not be confused with |
|---|---|---|---|
| Runtime envelope/context schema version | Stable internal message/context contract between trusted components | Shared Runtime Contract; its contract-registry authority is still logical/open | A Business's physical source columns |
| M006 Config-settings schema version | Allowed keys/shape of a Config domain-settings object | M006 business_config_domain_schema_catalog with allowed_setting_keys | Product/Service/CRM source-record schema |
| Physical source schema version + fingerprint | Exact external tab/document layout observed/approved for one Source Binding | Connection/Binding provenance; M007 stores source_schema_version as text evidence | A platform-wide field list |
| Business-specific schema/mapping artifact version | The Data Analyzer-approved physical-to-logical map, per-Business domain config, relations and indexer config | Target of the owner-directed design; should be pinned by immutable Config revision or explicit mapping artifact | Shared platform schema or Config-settings schema |
| Optional Platform Domain Interface Contract version | Stable adapter/result/evidence/type-role interface, if consumers require independent versioning | No separate physical registry identified in reviewed 001–008 | A closed Product/Service/CRM field catalog |

No version may be substituted for another. A matching source fingerprint does not prove compatibility with an interface or approved Business mapping. A Config settings schema version does not describe the raw source.

## 4. Current M006 implementation versus the owner target

Physical source: `database/migrations/006_phase1_business_config_revision_engine.sql`, blob `1fe94257d184a43d57248e64a00d302bbb67d17f`.

What M006 already provides:
- immutable tenant-scoped Business Config revisions;
- `config_snapshot` JSONB and database-generated `snapshot_hash`;
- exact `(revision_id,business_id)` candidate key;
- one active revision pointer per Business;
- response batch `config_revision_id` scoped to the same Business;
- a deterministic Config revision lifecycle.

This is a useful existing place to pin a Business-specific mapping snapshot. A Binding or response context could reference the exact Business Config `revision_id` (composite same-Business scope) so a later Config edit cannot silently change the mapping used by an in-flight or previously verified Binding. The exact linkage must be reviewed against the Resource Binding baseline before DDL.

**Important implementation gap:** the current M006 validator is not yet the full owner-directed Data Analyzer target:
- its top-level allowed snapshot key list includes response style, enabled domains, domain configs, data sources, business policies, field mappings, relation rules and price unit names, but it explicitly returns `unsupported_feature` for non-null `business_policies_json`, `field_mappings_json` and `relation_rules_json`;
- `indexer_configs_json` is not currently in the allowed top-level key list;
- current `domain_configs_json` accepts only shallow settings validated against M006 `allowed_setting_keys`, with nested object/array values rejected.

Therefore the historical Data Analyzer design is not fully implemented by the present M006 validator. Do not claim that current Config revisions already accept all Business-specific mappings/relations/indexer configs. Package B needs its own separately reviewed additive validator/catalogue change before those dynamic sections can be stored, approved and consumed. C1 must not bypass that gate through arbitrary JSON or an LLM-provided mapping.

## 5. Recommended C1 / Binding linkage

C1's source authorization job remains narrow:
- prove stable Resource Claim ownership;
- prove versioned Connection principal/credential authority;
- bind one exact physical source resource/tab;
- record exact physical source schema version/fingerprint and stable record identity;
- authorize exact read-only operation, VALUE/RECORD_ID and FILTER_ONLY fields;
- enforce bounded row/page/pagination/completeness/empty-source behavior.

The source Binding must not impose a universal fixed source-field schema.

For a verified Business-specific adapter/mapping:
1. The exact immutable Business Config revision (or a separately approved immutable mapping artifact) should be pinned to the Binding or the trusted execution context. Use Business_ID-scoped reference integrity; do not use a mutable "current" pointer during a run.
2. The pinned mapping identifies the Business-specific logical field names and exact physical source-field keys.
3. Source Binding permissions still independently authorize each exact physical field/operation/filter. Being present in a Business mapping does not itself grant source read, filter, External-AI or Qdrant permission.
4. A new Business Config revision/mapping version requires an explicit re-verification/new Binding version where the source permission set or physical mapping changes. It must not mutate an already verified mapping in place.
5. CRM Adapter preserves unknown/extra Business CRM fields through an explicitly bounded extension mechanism; it must not drop, rename, merge duplicate legacy fields or invent absent columns.
6. The stable Platform Domain Interface Contract, if required, defines only the adapter/consumer envelope, evidence/provenance semantics, type-role expectations and extension behavior. It does not contain every Business's physical or logical field set.

This section is a recommendation for Phase 4 review. The current baseline requires a canonical domain schema/version field, but the meaning and whether it is required for C1 source-read must be resolved before the C1 proposal changes.

## 6. Options and recommendation

### A. Universal normalized canonical source-field catalog — do not adopt as the V1 Business schema

A fixed Product/Service/CRM field catalogue may be useful for stable shared interface roles, but making it the required schema for all Businesses conflicts with the owner's explicit variable-Domain/fully-variable-CRM design. It risks forcing raw-source normalization or causing business-specific fields to disappear. Do not implement this as the assumed meaning of `canonical_domain_schema_version`.

### B. Business-specific mapping/schema artifact pinned to immutable Config revision — recommended

Use the versioned Business Config revision as the source of truth for each Business's Data Analyzer-approved `domain_configs`, `field_mappings`, `relation_rules` and `indexer_configs`, once Package B explicitly supports them. Bind each Source Binding/execution to the exact approved revision/mapping version. Keep exact physical Source Binding permissions separate.

This aligns with the owner's one-Config-record-per-Business architecture and existing M006 immutable snapshot/hash mechanism. The validator gap must be closed first; no unsupported JSON is to be inserted today.

### C. Optional Platform Domain Interface Contract — only if shared consumers need a separate version

If the platform requires an explicit version beyond its deployed adapter code, define a stable interface contract for request/result/evidence/typed-value/record-identity roles and extension semantics. It should allow arbitrary Business-specific field mappings and CRM extensions. Its physical registry/key/FK is not currently defined; do not invent it just to keep a C1 column.

## 7. Phase 4 / owner decisions needed

Please resolve:
1. Does `canonical_domain_schema_version` mean an optional stable Platform Domain Interface Contract version (not a field catalog)?
2. Is that reference required for C1 source-read verification, or only for downstream adapter/normalization, Answer Core, indexing and Package D?
3. Should the exact immutable M006 Config `revision_id` be pinned to the Source Binding (or trusted execution context) as the version of Business-specific mappings, once Package B supports these fields?
4. What exact additive Package B validator/catalogue change is required to safely admit `field_mappings_json`, `relation_rules_json`, `indexer_configs_json` and Business-specific domain config without arbitrary keys or nested free-form permissions?
5. How should an already verified Binding be re-versioned when only a Business mapping changes but the physical source schema/fingerprint does not?
6. Confirm that raw Product/Service/CRM source data remains unchanged and that CRM stays Business-specific through the Adapter; no universal field list is imposed.

**External Phase 4 review dependency — Universal Data Contract v0.3:** the Phase 1 account's accessible canonical GitHub tree and Library file listing did not surface `Phase4_Universal_Data_Contract_Draft_v0.3.xlsx` (nor v0.1). This account has therefore **not inspected** that workbook and makes no claim about its actual sheet names, rows or contents. Phase 4 should reconcile this recommendation against its accessible v0.3 copy and cite the exact sheet + row/cell evidence for: (a) whether Domain/CRM schema is Business-specific; (b) whether a Platform Domain Interface Contract is already defined; (c) where Data Analyzer output / `domain_configs` / `field_mappings` / `relation_rules` / `indexer_configs` live; and (d) whether a schema/mapping version is pinned to a Business Config revision. If the workbook differs from the historical 2026-08-29 decisions or this recommendation, mark the exact conflict for owner reconciliation; do not infer its contents from the workbook name/version.

Until these decisions are approved:
- do not create a universal canonical Product/Service/CRM field registry;
- do not set or infer a canonical data-schema version;
- do not put unvalidated mappings into current M006 Config snapshots;
- keep C1 Binding disabled until all exact authority/permission/schema/mapping gates are satisfied.

## 8. Evidence boundary

This is a docs-only recommendation. No C1 proposal, shared baseline, M006 migration, SQL/rollback, parser/CI, database, role/grant/credential, Source Binding row, source/Sheet/Qdrant, n8n workflow, Docker/host/volume, customer/price, Outbox/provider/SMS or dispatch artifact was changed or exercised.

**Status:** corrected recommendation for Phase 4 / owner review only. Not an implementation plan, migration approval or source authorization.
