# Phase 1 — Canonical Domain-Data Schema Registry Gap Review

**Date:** 2026-11-21  
**Operation:** P1-025  
**Classification:** DOCS-ONLY / STATIC-REPOSITORY-SCHEMA-AUDIT / NO_DDL  
**Status:** Evidence report only. No schema registry, migration, proposal, role, database, workflow, source, or policy row was created or changed.

## 1. Executive finding

The current canonical architecture requires a versioned **canonical domain-data schema** for each Source Binding, distinct from the physical source schema and distinct from Business Config settings schemas. However, the reviewed shared contract, Resource Binding baseline, and physical migrations 001 and 004a–008 do not define a dedicated physical registry for Product/Service/CRM domain-record schemas.

Three related concepts exist, but none is a substitute:

1. **Shared runtime/envelope/context contract version** — identifies the schema of exchanged runtime objects and contexts. The shared runtime contract treats a contract registry as the authority candidate, but the cited logical contract does not establish a physical Product/Service/CRM record-schema registry.
2. **M006 Business Config domain-settings schema catalog** — `crm_control.business_config_domain_schema_catalog` stores `allowed_setting_keys` for validating `domain_configs_json` settings. It versions Config settings, not the canonical shape of source Product/Service/CRM rows.
3. **Physical source schema version/fingerprint** — source-specific provenance describing the exact external tab/document headers and their fingerprint. M007 records a `source_schema_version` string in Package D activation evidence, but does not FK it to a canonical domain-data schema definition.

The Resource Binding baseline explicitly asks for both an exact physical source schema version/fingerprint **and** a canonical schema/domain version. It also states that physical field names, enums and exact schema/uniqueness shape remain open pending approved PostgreSQL schema and source inventory. The C1 proposal correctly keeps `canonical_domain_schema_version` separate, but currently no approved physical registry/key/FK exists to validate it against.

**Conclusion:** this is a real design dependency, not permission to invent a table or a value. C1 must keep Binding verification/enablement blocked until the platform-owned canonical domain-data schema registry/contract and its exact versioned reference are approved.

## 2. Exact evidence and distinctions

### 2.1 Shared runtime/envelope/context schema versions

Canonical source:
`PHASE1_PHASE4_CANONICAL_SHARED_RUNTIME_CONTRACT_V1_FINAL_2026-11-18.md`, blob `cdb3f6cddc56b0545cad5ac27d236ef533e585aa`.

The shared contract requires exchanged/persisted canonical objects to carry an explicit `schema_version`; consumers accept only versions they explicitly support and fail closed on unknown versions. It marks the Trusted Business Execution Context `schema_version` as a candidate whose authority is a “contract registry”. Its open decisions separately call out nested JSON Schemas/version registry for Phase 4 fields, and it explicitly says no field, status, API, schema or enum in the open section should be implemented by guesswork.

This schema_version is for the **runtime envelope/context contract**. It must not be reused as the Product/Service/CRM row schema version unless a separately approved mapping contract explicitly connects the two.

### 2.2 M006 domain capability and Config-settings schema catalogs

Physical source:
`database/migrations/006_phase1_business_config_revision_engine.sql`, blob `1fe94257d184a43d57248e64a00d302bbb67d17f`.

M006 defines two tables:
- `crm_control.business_config_domain_catalog(domain_key, active, ...)`: platform-owned capability/domain key catalog;
- `crm_control.business_config_domain_schema_catalog(domain_key, schema_version, allowed_setting_keys, active, ...)`: a versioned **Config-settings** catalog with a composite primary key `(domain_key, schema_version)`.

The M006 Config validator reads `allowed_setting_keys` from the latter table while validating the `settings` object inside `domain_configs_json`. The enclosing Config snapshot is separately versioned as `business-config/v1`.

Therefore:
- `business_config_domain_catalog` can authoritatively validate the exact logical `domain_key`;
- `business_config_domain_schema_catalog` validates allowed Business Config setting keys for that domain;
- neither table defines the canonical row/data schema of a physical Product, Service or CRM source.

The fact that M006 has a composite key does not make it a valid FK target for `canonical_domain_schema_version`; using it would conflate Config settings schema with source/domain-record data schema.

M006 also documents that its domain/schema catalogs are platform-owned and empty until the platform publishes an approved domain/schema. That is not evidence that a canonical source-record schema has already been published.

### 2.3 Package D source-schema evidence in M007

Physical source:
`database/migrations/007_phase1_business_config_guarded_evidence_and_pinning.sql`, blob `1b21c98288a91770339a4a708fe1713bb7fb64f6`.

The Package D `crm_control.business_config_activation_evidence` API/table carries:
- `source_binding_id` (UUID-only in the current version);
- `source_system_key`;
- `source_schema_version` (text);
- `source_field_key`;
- Money Unit profile/evidence fields.

M007 validates that `source_schema_version` is nonblank and bounded, then writes it into the Evidence row and request fingerprint. It does not reference a canonical domain-data schema registry, does not FK this text value to a domain schema key, and does not validate the source version against a canonical Product/Service/CRM field/type contract.

M008, blob `45c413270d0a6f7ed5feae31d5f8aff17daa931e`, adds audited re-verification/status transition behavior for Package D Evidence; it does not add a canonical domain-data schema registry.

### 2.4 M001 and 004a do not establish a domain-record schema registry

- M001, blob `c2535a01199acb896c6a8cd609fed942b1bbdc7b`, creates the runtime inbox/conversation/customer-state/Outbox/event structures. It contains no Product/Service/CRM domain-record schema catalog.
- 004a, blob `5fe31f8a86d12f6d608001d0968de4cc8726659d`, creates the canonical immutable Business Registry root and lifecycle fences. It contains no domain-record schema catalog.
- M005 is a retention foundation, not a canonical domain-data schema registry.

Thus the inspected physical 001–008 chain contains no independent versioned registry for canonical Product/Service/CRM record schemas.

### 2.5 Resource Binding baseline and current C1 proposal

Canonical baseline:
`PHASE1_PHASE4_RESOURCE_BINDING_REGISTRY_RESOLVER_CANONICAL_BASELINE_V1_2026-11-19.md`, blob `7184230bec119573a62cfa7014cbae438befc5d6`.

Its Business Source Binding logical minimum explicitly lists:
- exact source schema version/fingerprint;
- canonical schema/domain version;
- allowlisted field-map version;
- operations, readable fields and filter fields.

It also says physical field names, enum values and exact uniqueness shape remain open pending approved PostgreSQL schema and exact source inventory.

Current C1 proposal at the audit cut:
`PHASE1_C1_SOURCE_REGISTRY_ADDITIVE_MIGRATION_PROPOSAL_V1_2026-11-21.md`, blob `9f3a18df6acfb3738cf9dad9e5524331a744cebe`.

The proposal correctly:
- keeps `domain_key` as an exact FK to `crm_control.business_config_domain_catalog(domain_key)`;
- keeps `canonical_domain_schema_version` separate from physical source `schema_version` and `schema_fingerprint_sha256`;
- explicitly refuses to FK canonical data schema version to M006 `business_config_domain_schema_catalog`;
- leaves the canonical domain-data schema registry, candidate key and FK OPEN;
- blocks Binding verification/enablement until an exact active/supported canonical domain-data schema reference is available.

That is the correct fail-closed state until the missing platform contract is approved.

## 3. Required decisions before a physical registry can be designed

The following are unresolved contract decisions, not fields to invent during C1 DDL:

1. **Authority/owner:** which platform-owned contract/catalog is authoritative for canonical Product, Service, CRM and future domain-record schemas?
2. **Domain identity:** is the existing platform `domain_key` the complete namespace, or must a schema family/type key distinguish different record families within a domain?
3. **Version identity:** exact immutable canonical schema-version key, version naming rules, compatibility/major-minor semantics and whether multiple active versions may coexist for one domain.
4. **Lifecycle:** how a schema version is drafted, validated, approved, activated, deprecated and superseded; what existing Bindings do when a version is deprecated/revoked.
5. **Schema contract:** field keys, canonical types, required/nullability, nested structure, stable record identity, relations, exact filters and allowed deterministic transforms.
6. **Fingerprint:** canonical serialization/normalization rules and hash algorithm for the canonical schema definition itself, separate from the physical source header fingerprint.
7. **Source mapping:** deterministic mapping between source `schema_version` + `schema_fingerprint_sha256` and a specific canonical domain-data schema version; no fuzzy compatibility or silent coercion.
8. **Relational integrity:** exact candidate key and composite FK shape for `(domain_key, canonical_domain_schema_version)` or another explicitly approved identity. The M006 Config-settings schema PK is not the target.
9. **Consumer versions:** how Adapter, Resolver, evidence validator, Answer Core projection and later Qdrant projection declare the schema versions they support; unsupported versions must fail closed.
10. **Audit/retention:** whether schema registry lifecycle itself needs a separate platform audit record/policy, distinct from Business-scoped `source_binding_audit`.

## 4. Safe C1 treatment while this gap remains open

Until those decisions are approved:
- Preserve `domain_key` FK to the M006 domain capability catalog.
- Preserve physical source schema version and fingerprint as source provenance.
- Preserve `canonical_domain_schema_version` as a logical required concept in the C1 design, but do not create a speculative FK target, table, catalog row or default version.
- A Resource Claim may prove stable external resource ownership; a Source Connection may prove a technical principal/version; neither can make an unsupported canonical data schema valid.
- A Binding lacking a resolvable active/supported canonical domain-data schema remains PENDING_VERIFICATION/disabled and cannot be enabled or used for source I/O.
- Do not substitute `business-config/v1`, a Config schema catalog version, a shared message/context envelope version, or the raw source `schema_version` for the canonical data-schema version.
- Do not infer Product/Service domain keys from legacy Sheet tab names or historical data. The M006 domain catalog remains platform-owned and must be populated only through its approved platform publication path.

## 5. Evidence boundary and next gate

This is a static repository/schema-source audit only. No PostgreSQL parser, database connection, SQL execution, role/grant/credential, source/Sheet read, Qdrant operation, n8n workflow, Docker/host/volume operation, customer/price read, Outbox, provider or dispatch action occurred.

The report does not approve DDL. The next design gate is an owner/Phase4/platform decision on the canonical domain-data schema authority and version contract. Only after that decision may the C1 proposal be updated with the exact approved key/FK and only after all independent source-owner, retention, role and stage gates may a physical migration be prepared.

**Conclusion:** The current repository has a shared runtime-contract version, a Business Config settings-schema catalog, and source-schema evidence strings. It does not yet have an approved canonical Product/Service/CRM domain-record schema registry. Keep C1 verification blocked until that missing registry contract is explicitly owned and versioned.
