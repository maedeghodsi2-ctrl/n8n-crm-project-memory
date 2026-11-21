# Phase 1 — C1 Canonical Domain Schema Scope Reconciliation

**Date:** 2026-11-21  
**Operation:** P1-025  
**Classification:** DOCS-ONLY / HISTORICAL OWNER-DECISION RECONCILIATION / NO_DDL  
**Status:** RECOMMENDATION FOR PHASE 4 REVIEW — NO SHARED CONTRACT CHANGE APPROVED

## 1. Executive result

The repository does not currently expose a physical registry for canonical Product / Service / CRM source-record schemas. The similarly named Migration 006 table `crm_control.business_config_domain_schema_catalog` is a **Business Config settings-schema catalogue**: it carries `allowed_setting_keys` and validates Config JSON. It is not the source-record schema registry.

The user's earlier platform design also explicitly keeps the **core workflow and Config format stable while Business Logic and Domain Schema vary, with CRM Schema fully variable**. The Data Analyzer is intended to derive each Business's `domain_configs`, `field_mappings`, `relation_rules` and `indexer_configs` from its actual Products / Services / CRM source. This design is incompatible with interpreting `canonical_domain_schema_version` as a fixed universal field list that every Business must conform to.

**Recommendation:** distinguish a stable, platform-owned *Domain Interface Contract* from a Business-specific *Source Schema + Field Map*. Keep these versions separate. Do not create or reference an invented canonical source-data schema catalogue. Before changing C1, Phase 4 should clarify whether the current baseline's `canonical_domain_schema_version` means a stable interface/operation contract or a concrete normalized field schema. Until then, its physical registry, candidate key and mandatory enablement role remain OPEN.

This document does not revise the C1 proposal, create a schema registry, authorize any source read or approve DDL.

## 2. Exact evidence reviewed

### 2.1 Migration 006 — two distinct catalogues

File: `database/migrations/006_phase1_business_config_revision_engine.sql`  
Blob: `1fe94257d184a43d57248e64a00d302bbb67d17f`

- `crm_control.business_config_domain_catalog` stores platform domain capability keys (`domain_key`) and active state.
- `crm_control.business_config_domain_schema_catalog` is keyed by `(domain_key, schema_version)`, but the payload it governs is `allowed_setting_keys`. Its purpose is to constrain the shape of a **Business Config domain settings object**, not the physical fields in a Product, Service or CRM source record.
- The existing Config revision has `schema_version='business-config/v1'` and an immutable `config_snapshot`. This is the Config envelope/schema version, not a source-data schema version.

These objects must not be repurposed to represent a source workbook's columns or a Business-specific CRM schema.

### 2.2 DATA-010 and Fast Customer State are not source-domain schemas

- `phase-specification/37_DATA_010_CANONICAL_CONTEXT_SCHEMA_DRAFT_2026-10-22.md` (blob `e5fc0e0fd389bd949979363cfec95c7de30df60a`) defines a canonical **Customer Context** contract.
- `phase-specification/109_PHASE1_CANONICAL_FAST_STATE_SCHEMA_V2_RECONCILIATION_2026-11-02.md` (blob `a902aeabe624f1624c3976a1f20fed63203d4eb6`) reconciles the canonical **Customer State** schema.
- Neither document is a canonical Product / Service / CRM source-record schema or a registry for one.

### 2.3 Shared Runtime Contract and Resource Binding baseline

- `PHASE1_PHASE4_CANONICAL_SHARED_RUNTIME_CONTRACT_V1_FINAL_2026-11-18.md` (blob `cdb3f6cddc56b0545cad5ac27d236ef533e585aa`) requires versioned canonical objects and separates Business Identity, Behavior Config, Resource Authorization, Customer State, Provider Permission and Money Unit Verification. It does not define a universal Product / Service / CRM row schema catalogue.
- `PHASE1_PHASE4_RESOURCE_BINDING_REGISTRY_RESOLVER_CANONICAL_BASELINE_V1_2026-11-19.md` (blob `7184230bec119573a62cfa7014cbae438befc5d6`) asks a Binding to distinguish physical source schema/fingerprint, canonical domain schema/version and field-map version. It does not name a physical canonical source-data schema registry or specify that it contains a closed field list.

The C1 proposal correctly removed the incorrect FK to M006's Config-settings schema catalogue. The remaining issue is semantic: what exactly should the separate `canonical_domain_schema_version` identify?

### 2.4 Historical owner-directed design (2026-08-29)

Library transcript: `ادامه-بررسی-گفتگو (27)(2).txt`  
Relevant source locations in the transcript: lines 45230–45470, 45584–45740, 46735–46810 and 65590–65685.

The explicit architecture statements include:

- Core Workflow = fixed; Config Format = fixed; Business Logic = variable; Domain Schema = variable; CRM Schema = fully variable; Data = variable.
- Raw source data remains unchanged. An Adapter / Analyzer maps each Business's source into the internal platform contracts; the Business must not rebuild its Sheet to match one forced schema.
- `domain_configs` is Business-specific. The recorded Product/Service filter examples are examples only; a different business category can use different filters.
- `field_mappings` maps logical concepts to the actual source field names. Example: one source may use `Car / Price / Brand`; another may use `Vehicle / Cost / Manufacturer`.
- CRM is deliberately not normalized into one universal set of customer columns. Its actual schema is extracted per Business and adapted.
- `indexer_configs` is Business/domain-specific and is derived from source fields to decide semantic and metadata fields.
- These dynamic Config objects were initially left empty instead of inventing their contents; the intended producer is the Data Analyzer over real Products / Services / CRM sources.

This historical material is owner-directed design context, not evidence of current source permission or current Sheet contents.

## 3. Four schema/version dimensions that must not be conflated

| Dimension | Authority / scope | What it versions | What it must not mean |
|---|---|---|---|
| Platform Domain Capability | M006 `business_config_domain_catalog` | Whether a platform capability domain key exists | Physical source fields or permission to read them |
| Config Settings Schema | M006 `business_config_domain_schema_catalog` | Allowed keys/shape for the Config domain-settings object | Product / Service / CRM record schema |
| Physical Source Schema | Exact approved Source Connection + Binding and fresh source evidence | Workbook/tab headers, physical field names/types and schema fingerprint | A universal canonical field list |
| Business Field Map / Domain Config / Indexer Config | Immutable Business Config revision / versioned mapping evidence | Logical-to-physical field mappings, per-Business filters, relation rules and indexing projection | A platform-wide schema that all Businesses must adopt |

A fifth item may be useful, but its definition must be explicit:

**Platform Domain Interface Contract** — a versioned, platform-owned contract for the stable interface between a domain adapter and shared consumers: operation/result envelopes, typed-value semantics, evidence/provenance rules, safe extension behavior and stable field roles where genuinely shared. It must not require every Business to expose the same source fields. For CRM, it must permit Business-specific field sets through an explicit extension/mapping mechanism.

No physical registry for this fifth item has been identified in the current repository.

## 4. Recommended interpretation of C1's canonical version field

Phase 4 review is required before changing the shared baseline. The following is the proposed interpretation, not an approved schema change:

1. `domain_key` remains the exact capability key referencing `crm_control.business_config_domain_catalog(domain_key)`.
2. `source_schema_version` and `schema_fingerprint_sha256` describe the exact physical source schema proven by the approved owner manifest and verifier.
3. `field_map_version` identifies the immutable Business-specific mapping between approved logical concepts/field roles and exact physical source keys. Its exact storage/immutability linkage (including whether the Binding pins a Config `revision_id`) must be frozen before DDL.
4. If `canonical_domain_schema_version` is retained, it should mean a **Platform Domain Interface Contract version**, not a source workbook's field schema and not M006's Config-settings schema. The contract should allow Business-specific extension/mapping and should not impose a universal CRM field list.
5. The exact interface-contract registry, candidate key and FK are still OPEN. Do not insert a guessed domain key, schema version, sample or synthetic production row. Do not create an unreviewed new table just to satisfy the current field name.
6. If the platform does not require a separate interface-contract reference for a C1 read capability, Phase 4 should decide whether C1 should omit that field and rely on `domain_key + source_schema_version + source fingerprint + immutable field_map_version + exact tenant-bound Config revision`. Such a decision must reconcile the canonical Resource Binding baseline and Package D before any proposal is changed.
7. Package D may only create `VerifiedPriceFact` from a specific allowlisted source field and an exact pinned Business mapping/profile/evidence set. A valid generic Domain capability must never imply that a price field exists or authorize stock, purchase, contact, SMS or dispatch.

**Key distinction:** C1's job is to prove ownership, resource identity, allowed read operations/fields, exact physical schema and stable record identity. Normalization into a Business-specific domain representation is a separate adapter/consumer concern; a successful source Binding must not silently invent or universalize that representation.

## 5. Proposed closure questions for Phase 4

Please answer these in the Issue #8 review before the P1-025 recommendation is applied to the C1 proposal:

1. Confirm whether `canonical_domain_schema_version` means a platform-owned **interface contract version** (recommended), rather than a fixed canonical field schema.
2. Confirm that Product / Service / CRM physical fields and CRM extensions remain Business-specific, with exact `field_map_version` and source fingerprint pinned to the Binding / Config revision.
3. Decide whether this interface-contract reference is required for C1 source-read verification or only for downstream normalization / Package D. If required in C1, identify the existing canonical contract registry or approve a separate future registry design; do not point it to M006 Config-settings catalog.
4. Confirm whether a Binding should reference an immutable Config `revision_id` (same Business) or another explicit immutable mapping artifact, so the exact `field_map_version` used by the resolver cannot drift.
5. Preserve the current boundaries: source-owner manifest/read permission, source_binding_audit retention policy, verifier role/grants, and any stage integration remain separately gated.

## 6. Non-actions and evidence boundary

This is a GitHub documentation reconciliation only.

- No C1 proposal or canonical shared contract was edited by this report.
- No schema registry, domain/schema key, SQL, rollback, migration, role or grant was created.
- No PostgreSQL parser/CI, DB connection or stage test was run.
- No Google Sheets/source/customer/price row was read.
- No Data Dictionary or Crosswalk permission changed.
- No credential, Qdrant, n8n workflow, Docker/host/volume, Outbox, SMS/provider or dispatch state was changed.

**Conclusion:** the current repo proves that M006's schema catalogue is Config-only and that prior owner design requires Business-specific Domain/CRM schema. It does not yet prove the existence or exact semantics of a separate canonical domain-data/interface schema registry. Keep this as an explicit OPEN contract decision; do not fabricate the missing registry or use a fixed data schema that would break the platform's universal-by-adaptation design.
