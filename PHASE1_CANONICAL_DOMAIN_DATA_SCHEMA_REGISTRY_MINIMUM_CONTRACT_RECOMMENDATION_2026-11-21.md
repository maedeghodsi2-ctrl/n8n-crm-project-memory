# Minimum Contract Recommendation — Canonical Domain-Data Schema Registry

**Date:** 2026-11-21  
**Operation:** P1-026  
**Classification:** DOCS-ONLY / ARCHITECTURE-RECOMMENDATION / NO_DDL  
**Status:** Recommendation for Phase 4 / owner review only. No registry, schema version, domain key, migration, or data row was created.

## 1. Recommendation

Introduce one **platform-owned, immutable, versioned canonical domain-data schema registry** as a separate contract from the existing Business Config settings schema catalog and from physical source provenance.

For the first implementation, prefer a small normalized catalogue, while keeping its tenant scope explicit:
- one immutable schema-version header per exact schema identity;
- a child field-definition set for the canonical logical fields in that exact schema;
- an optional relation-definition set only where a built domain actually needs explicit record relationships.

**Historical owner-design constraint:** Domain schema varies by Business and CRM schema is fully variable. The Data Analyzer derives each Business's domain schema/mappings from its own actual source. Therefore a catalogue keyed only by `(domain_key, schema_version)` is valid only if it represents a truly shared interface contract with open extensions; it must not become one global closed field list. For a Business-specific canonical record schema, the candidate exact identity must include `business_id`, e.g. `(business_id, domain_key, schema_version)`, and the Binding FK must include that tenant key. Phase 4/owner must select and document the scope before any DDL.

This is preferred over a single opaque JSON document for the first release because Binding validation must resolve exact canonical field keys, types, nullability, requiredness and stable record identity. A normalized field set supports deterministic joins/FKs and exact validation without a free-form JSON schema interpreter at runtime. The version header may still retain a canonical schema document/fingerprint for evidence, but it should not become a second independently editable source of field truth.

This is a **logical recommendation**, not an approved physical schema. Candidate table names and SQL types below are illustrative only and must be frozen by the platform owner and Phase 4 before any DDL.

## 2. Keep the five schema/version concepts separate

| Concept | What it versions | Owner / existing evidence | Must not be confused with |
|---|---|---|---|
| Runtime envelope/context schema_version | Internal trusted message/context contract passed between server-side components | Shared Runtime Contract; contract-registry authority is still logical/open | Product/Service/CRM source-record schema |
| M006 Config-settings schema_version | Permitted settings inside a Business Config domain config | M006 business_config_domain_schema_catalog; allowed_setting_keys | Canonical source-record fields/types |
| Physical source schema_version + fingerprint | Exact source tab/document header and physical source layout observed/approved for a Binding | Source Connection/Binding provenance; M007 records source_schema_version as text in Package D evidence | Canonical target data schema |
| Canonical domain-data schema_version | Stable platform-owned Product/Service/CRM record contract and its canonical fields/types/relations | Proposed new platform-owned registry; no physical registry found in 001–008 | Config settings or physical header version |
| field_map_version | Exact Binding-specific mapping from physical source fields to canonical fields | Per-Binding allowlist/mapping contract | Either source version or canonical domain schema version |

There is no implicit equivalence. A matching source header fingerprint does not establish that a source is semantically compatible with a canonical contract. A Config schema version does not define the Product/Service row schema.

## 3. Minimal logical catalogue shape

### 3.1 Schema-version header — candidate only

Candidate logical relation: `crm_control.domain_data_schema_catalog`.

Minimum logical attributes:
- `business_id`: `TEXT NOT NULL` when the schema is a Business-specific Data Analyzer output; omit only for a genuinely shared platform interface contract;
- `domain_key`: exact platform-owned key, with FK to `crm_control.business_config_domain_catalog(domain_key)`;
- `schema_version`: immutable canonical schema/interface version identifier;
- `schema_status`: finite lifecycle (DRAFT, VALIDATED, ACTIVE, DEPRECATED, RETIRED);
- `schema_definition_format`: version of the canonical contract representation/serialization;
- `schema_fingerprint_sha256`: hash of the canonical normalized schema definition;
- actor/time/evidence for create, validate, approve, activate and retire, derived from authenticated platform capability/session;
- predecessor/supersession reference where applicable.

The exact table name, key types, version syntax, lifecycle transitions and whether all lifecycle evidence resides in this table or a separate audit relation remain OPEN.

Required invariants:
- exact candidate key is scope-dependent: `(domain_key, schema_version)` for a shared platform interface contract, or `(business_id, domain_key, schema_version)` for a Business-specific canonical record schema. The Binding composite FK must use the exact approved key and include Business_ID whenever the schema content is tenant-specific;
- a released/ACTIVE schema version is immutable; changes require a new version, not an UPDATE of fields or fingerprint;
- no implicit "latest" lookup: every Binding pins one explicit supported version;
- ACTIVE means explicitly approved for new Binding verification/use; more than one ACTIVE compatible version may coexist if the platform needs gradual migration, because the Binding always pins one exact version;
- DEPRECATED stops new Binding verification unless an explicit migration policy allows it, but it does not silently rewrite or invalidate historical Binding provenance;
- RETIRED/unsupported versions block new verification and any source use unless a separately approved compatibility bridge exists;
- registry lifecycle and publication are platform-owned. A Business-specific schema is derived from that Business's approved source by Data Analyzer and published/approved through the platform process; the Business runtime cannot mutate registry rows. This preserves platform governance without forcing all Businesses to share the same fields.
- A Business-specific schema version is scoped to that Business and domain. CRM fields may differ by Business; no universal CRM column list is imposed. A truly shared interface contract may define the stable envelope/types/roles and controlled extension rules, but it must not be mistaken for every tenant's canonical record schema.

### 3.2 Canonical field definitions — candidate only

Candidate logical relation: `crm_control.domain_data_schema_fields`.

Each row describes one canonical field in one exact schema version:
- `domain_key`, `schema_version`: composite FK to the header;
- `canonical_field_key`: exact stable field identifier within that schema;
- `field_path`: exact structural path if nested records are allowed by the approved format;
- `canonical_type_key`: finite platform-owned canonical type key;
- `required` and `nullable`: separate explicit semantics, not inferred from one another;
- `record_identity_role`: NONE or RECORD_ID, with exactly one RECORD_ID for a record schema that requires a stable row identity;
- optional bounded semantic/relationship descriptor where approved.

A schema release must reject duplicate canonical field keys/paths, missing/ambiguous record identity, unsupported type keys, contradictory required/nullability combinations and invalid relationship definitions. Exact canonical type vocabulary and nested-path grammar remain OPEN until the platform's data contract is frozen.

### 3.3 Relationships — only if the built domain requires them

Do not prebuild a speculative universal relation engine. For a domain whose approved record contract contains references between record types, introduce an exact versioned relation-definition child relation with source record type/field, target domain/schema/record type, cardinality and integrity semantics. If no released domain requires cross-record relations in V1, leave this out until an actual approved domain contract demonstrates the need.

The canonical registry defines canonical logical record semantics and relationships only. It does not define a Business's source tab names, physical column names, source credentials, workbook IDs, filter permissions, External-AI disclosure or Qdrant collection. Physical source fields are linked through the exact Business-specific field-map version; Binding permissions remain separate.

## 4. Exact Binding and field-map linkage

After this registry is approved, the C1 Binding may use the following **candidate** exact relationship:

Shared-interface option: `(domain_key, canonical_domain_schema_version) → domain_data_schema_catalog(domain_key, schema_version)`.

Business-specific schema option: `(business_id, domain_key, canonical_domain_schema_version) → domain_data_schema_catalog(business_id, domain_key, schema_version)`. The registry must expose that exact same-Business candidate key before C1 can declare the composite FK. Do not accept a `(domain_key, schema_version)` FK alone if schema field definitions are Business-specific.

This replaces neither the separate M006 domain-key FK nor the physical-source provenance fields.

A Binding still separately pins:
- exact Source Resource Claim and Connection version;
- exact tab/document locator;
- exact physical source schema version and source schema/header fingerprint;
- exact canonical domain-data schema version;
- exact field_map_version;
- allowed operation keys;
- readable VALUE/RECORD_ID fields and FILTER_ONLY fields;
- row/page ceiling, pagination, completeness and empty-source policy.

The field map maps physical source fields to exact canonical field keys from the pinned schema version. Each mapped canonical field key must exist in that exact version. No case-insensitive/fuzzy alias, display-name guessing, implicit field mapping or LLM-generated mapping is allowed.

For the Business-specific model, the schema definition is scoped to the same Business_ID + domain_key as the Binding. The field-map artifact then maps the exact physical fields of one source Binding to that Business's canonical logical fields. The canonical schema must not store workbook/tab/column names or credential/resource locators. If `field_mappings` is carried in the immutable M006 Config snapshot, the Binding/Resolver should pin that exact same-Business `revision_id` (or another immutable mapping artifact) so mapping semantics cannot drift; choose one source of truth rather than storing independently editable copies.

Before source I/O, the trusted Resolver verifies:
1. the Business Registry row and exact domain key are valid;
2. the exact canonical data-schema version exists, is supported/eligible and is immutable;
3. the physical source version/fingerprint matches the approved Source Binding evidence;
4. the exact field-map version references fields in the pinned canonical schema;
5. mapped source types/nullability/requiredness satisfy the approved deterministic compatibility/transform rules;
6. operation/field/filter grants and row/page/completeness limits permit the requested operation.

Unknown, inactive, unsupported, mismatched or ambiguous canonical version; unknown canonical field; source-schema drift; missing record ID; incompatible type/nullability; or unresolved transform means fail closed **before source I/O**. Do not silently select a newer version or change a Binding's pin.

## 5. Minimal acceptance outline

When an isolated synthetic validator exists, test at least:
1. exact (domain_key, schema_version) resolves; same version under another domain is not equivalent;
2. unknown, inactive, deprecated-for-new-use or retired version is rejected according to its explicit state;
3. released schema header/field rows are immutable; a changed definition requires a new version/fingerprint;
4. a field map referencing an absent canonical field or wrong schema version is rejected;
5. source header fingerprint drift, missing RECORD_ID or duplicate record identity blocks the Binding;
6. incompatible type, required/nullability or unapproved transform blocks before source I/O;
7. a client/model/caller cannot select another domain/schema version or substitute Config/runtime schema_version for it.

These are proposed contract cases, not executed acceptance. They do not change the existing C1↔D 13-case matrix or 48/48 MU/CG/CE decisions.

## 6. Alternatives considered

### A. One canonical JSON Schema document per domain/version

Advantages:
- minimal header storage;
- flexible nested record shape;
- natural content fingerprint.

Costs:
- requires an explicitly supported JSON Schema dialect and deterministic canonicalization;
- field lookups/type/nullability/RECORD_ID integrity become dependent on a runtime schema interpreter or duplicated extracted field index;
- easy to accidentally make the schema document caller-editable or allow inconsistent duplicate field lists.

This could be appropriate later if the platform adopts one tested schema dialect and validator. No such physical/runtime validator was established in the inspected 001–008 chain.

### B. Normalized header + field definitions (recommended for V1)

Advantages:
- exact composite key/FK;
- direct canonical-field lookup for Binding maps;
- simple uniqueness and type/nullability/record-identity checks;
- no need to infer schema semantics from display names or parse arbitrary caller JSON at runtime.

Costs:
- more explicit columns and migration work;
- nested/complex relationships may need a reviewed extension.

**Recommendation:** use B for the first accepted domain-data schema registry, with normalized field definitions, subject to an explicit scope decision. Given the historical owner design, the minimum record-schema registry should be Business-scoped: one immutable definition per `(business_id, domain_key, schema_version)`, with exact tenant-scoped Binding FK. A separate shared interface contract may define the stable envelope and extension semantics, but should not impose a global Product/Service/CRM field list. Keep complex relationships out until a concrete approved domain requires them. Do not maintain both an independently editable JSON schema and normalized field rows as competing sources of truth.

## 7. Open owner / Phase 4 decisions

Before the C1 proposal may name a physical table or FK, approve:
1. platform ownership and administration path for the canonical domain-data schema registry;
2. whether the registry contains a shared interface contract only or Business-specific record schemas; the historical owner design requires variable Domain/CRM schemas and favours tenant-scoped records;
3. normalized header/field model (recommended) or one canonical JSON Schema dialect/validator;
4. canonical type vocabulary, required/nullability semantics, record-identity rule and relationship scope;
5. exact domain/version candidate key, including Business_ID if schema content is tenant-specific; immutable release lifecycle and multi-active compatibility policy;
6. deterministic canonical fingerprint serialization/hash and schema compatibility policy;
7. how physical source schema version/fingerprint maps to the Business-specific canonical version;
8. how `field_map_version` is pinned to the exact Business Config revision/mapping artifact and how duplicate copies are prevented;
9. adapter/resolver/evidence/Answer Core/Qdrant consumer support-version contract.

Until then, C1's `canonical_domain_schema_version` remains a required logical field with no invented physical FK target. M006's Config-settings schema catalog must not be reused. No Product/Service/CRM domain key, schema version, field list or production schema row is supplied by this recommendation.

## 8. Evidence boundary

This is a docs-only architecture recommendation. No C1 proposal, migration, SQL/rollback, PostgreSQL parser/CI, database, role/grant/credential, source/Sheet/Qdrant, workflow, Docker/host/volume, customer/price, Outbox/provider/SMS or dispatch artifact was changed or exercised.

**Status:** recommendation for Phase 4 / owner review only. Not an implementation plan, migration approval or source authorization.
