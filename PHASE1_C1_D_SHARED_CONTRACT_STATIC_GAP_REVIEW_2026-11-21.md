# Phase 1 — Static C1 ↔ Package D ↔ Shared Contract Gap Review

**Date:** 2026-11-21  
**Classification:** DOCS-ONLY / STATIC CONTRACT REVIEW  
**Scope:** Package C1 Resource Binding, Package D Money Unit / Price Evidence / Guard, and the user-approved Shared Runtime Contract v1.  
**Out of scope:** Phase 4 implementation, live source access, database/DDL, credentials, workflow changes, Sheets/Qdrant, provider operations.

## 1. Executive result

The three documents are directionally consistent: trusted tenant derivation, separation of Config from resource authorization, exact Source Binding, read-only source access, evidence-bound price facts, and fail-closed Guard behavior all align.

**No architectural contradiction requiring a redesign was found.** The main remaining gaps are implementation contracts that must be pinned before physical work:

1. the exact canonical domain key and source-field mapping that represents price/inventory evidence;
2. the exact owner-approved source manifest and read permission for C1;
3. a same-Business, same-domain verified Binding relationship for Package D evidence;
4. exact effective/freshness/item-scope semantics for price evidence;
5. the operational adapter/Guard and customer-state/Outbox boundaries, which remain separate release slices.

This review does not close any owner/source gate.

## 2. Cross-document alignment

| Concern | Shared Runtime v1 | C1 baseline | Package D slice | Result |
|---|---|---|---|---|
| Tenant authority | Business_ID from trusted Registry/deployment/inbound context; never caller/LLM | Resolver derives Business_ID from accepted inbound or DB-owned sync job | Evidence must be Business-scoped and Binding-linked | ALIGNED |
| Config vs resource permission | Config aliases are not resource locators or grants | Connection and Binding are separate authority objects | Price evidence cannot derive authority from Config alias | ALIGNED |
| Resource precision | Exact Binding, fields, filters and operations | Exact workbook/tab/record ID/schema/allowlists | Exact Binding/schema/field must support price evidence | ALIGNED; exact mapping OPEN |
| Source read mode | Server-side authorization and bounded evidence | Initial snapshot/reconcile is read-only; one Binding per job | No price use until source evidence is verified | ALIGNED |
| Failure semantics | Missing/denied/unavailable/ambiguous are distinct | not_configured, denied, invalid_binding, source_unavailable, review_required | Stale/missing/mismatch/ambiguous price must not be quoted | ALIGNED |
| LLM boundary | LLM receives bounded projection, not authority/credentials | Resolver keeps locators and credentials outside model | LLM receives locked VerifiedPriceFact display only | ALIGNED |
| Tenant isolation | Server-derived Business_ID; no unscoped Qdrant | Composite tenant relationship and root Business_ID predicate | Composite FK for Evidence→Binding required | ALIGNED; physical FK OPEN |

## 3. Exact gaps and closure conditions

### G1 — Canonical price/inventory domain key (OPEN)

- C1 describes logical domains such as Product, Service and CRM and requires an exact platform-owned domain key.
- Package D says the Evidence Binding must belong to the Business and the relevant inventory/price domain.
- The reviewed documents do not yet prove whether this is the existing product domain, a distinct inventory domain, or a separately governed price-master capability.

**Closure:** use the platform Domain Catalog and the approved source manifest to record one exact canonical domain key and its allowed source fields. Do not infer it from a tab name, Config alias, sample row, or legacy Product/product/Services naming.

### G2 — Source owner manifest and explicit read permission (BLOCKED)

C1 preflight requires, per Business:
- canonical Business_ID and source owner/authority;
- real source system and exact Resource_ID;
- exact Tab_ID or verified Tab_Name;
- canonical domain;
- fresh schema fingerprint and stable unique record-ID field;
- field/filter allowlists;
- explicit read-only permission and approved principal;
- static credential boundary without secrets in the manifest;
- pagination, maximum rows, completeness and empty-source policy;
- verifier, time and effective evidence.

**Closure:** obtain this manifest and permission evidence before C1 DDL/Binding rows, credentials, Google Sheets reads, Source Reader or Qdrant. Until then the Binding remains disabled / PENDING_VERIFICATION.

### G3 — Evidence-to-Binding referential integrity (OPEN; post-C1)

Package D correctly identifies that the current Evidence Source_Binding_ID is not yet a same-Business composite FK.

**Closure:** after C1 schema exists, add an additive FK over the canonical tenant key + Source_Binding_ID; enforce the exact approved domain and verified/effective Binding state. Never rewrite merged migrations 006/007/008; use a new additive migration with rollback and PostgreSQL 17 CI.

### G4 — Money Unit Profile identity check (OPEN; post-C1)

Package D identifies that the current evidence-creation function checks the profile hash but does not independently prove the submitted unit_definition_id equals the member in the immutable Config snapshot.

**Closure:** derive the expected unit_definition_id from the pinned Config snapshot and compare exact identity before evidence can be marked verified. Caller-supplied values are not authority.

### G5 — Source schema and field provenance (OPEN; post-C1)

Package D requires source_system_key, source_schema_version, and source_field_key to match the exact Binding. The C1 baseline provides the required schema/field-map/allowlist concepts, but the physical names and fingerprint representation remain open.

**Closure:** use values derived from the verified Binding; compare exact source system, schema version/fingerprint, canonical field key and source field key. Reject stale schema or a field outside the Binding allowlist.

### G6 — Effective period, freshness and item scope (OPEN; post-C1)

Package D requires overlapping Config Revision, Binding and Evidence effective intervals, freshness checks, and exact product/SKU/variant/location/effective-period matching. The documents identify these requirements but do not yet freeze one canonical scope/freshness tuple or its physical storage.

**Closure:** define the minimum metadata contract from the selected source and Business policy before D migration. Missing or ambiguous item scope/freshness must produce no quote; do not invent expiry or freshness thresholds.

### G7 — Price adapter and Guard are not operational (NOT IMPLEMENTED)

The shared contract requires a bounded, provenance-bearing evidence projection; Package D defines a decimal-safe VerifiedPriceFact and price-aware Guard, but neither is yet a deployed operational adapter.

**Closure:** after C1 and D evidence linkage are accepted, implement the adapter and Guard as a separately versioned slice. Preserve exact source denomination/display; prohibit binary float, silent rounding/conversion, and LLM recalculation. Price validity must not imply stock, availability, purchase, payment or send permission.

### G8 — Answer Core / persistence / Outbox remains a separate integration gate (OPEN)

A valid C1 Binding or D price fact does not authorize live customer-state access, state persistence, outbound intent or provider send. The synthetic Answer Core CRM delta remains candidate-only and the main bale_crm 2 workflow remains inactive/unpublished.

**Closure:** preserve the separate trusted identity → customer-state projection → atomic state/event commit receipt → guarded response → durable Outbox → channel dispatcher release sequence. Do not connect a source pilot directly to live customer writes or direct sender nodes.

## 4. Synthetic test opportunities that do not need live source access

Reuse the existing 48/48 MU/CG/CE reference results; do not rerun them. A new, bounded contract-level suite may cover only cross-package integration:

1. Business A Evidence linked to Business B Binding → reject.
2. Binding domain differs from the approved price/inventory domain → reject.
3. Binding is PENDING_VERIFICATION, disabled, revoked or expired → no source read and no price fact.
4. Evidence unit_definition_id differs from pinned Config profile → reject.
5. Evidence source system/schema/field differs from Binding → reject.
6. Config, Binding and Evidence effective intervals do not overlap → reject.
7. Missing/ambiguous freshness or item/SKU/variant/location scope → no quote.
8. Explicit zero amount preserved; null/missing amount remains missing.
9. Excess precision, ambiguous decimal delimiter or negative ordinary sale price → reject.
10. Writer changes amount/denomination/display string → Guard rejects.
11. Valid price plus explicit out-of-stock evidence → price and availability remain separate facts.
12. Caller/LLM supplies a workbook/tab/credential/Binding locator → reject before I/O.

These are synthetic contract checks only. They do not authorize C1 DDL, real source reads, live price use or Config activation.

## 5. Recommended next Phase 1 sequence

1. **Now, docs/synthetic only:** freeze the exact C1↔D cross-package contract checklist and the 12-case synthetic integration matrix above.
2. **Owner/source gate:** obtain the source-owner manifest and explicit read-only permission for the first Business source. Do not ask the owner to fill technical design forms; only the real authority/evidence is required.
3. **After manifest:** implement C1 additively, disabled/PENDING_VERIFICATION first, with tenant FK, default-deny allowlists, verifier/audit, rollback and PostgreSQL 17.11 CI.
4. **After verified C1 Binding:** implement additive D evidence linkage and profile-unit identity hardening; then run only the new cross-package integration tests.
5. **Later separate releases:** Price Adapter/Guard, C2 Resolver/Source Sync/Qdrant, then Answer Core customer-state/Outbox integration under their own gates.

## 6. Non-actions / evidence boundary

This was a GitHub document review only. No n8n workflow was read or changed in this pass; no execution or activation occurred; no PostgreSQL DDL/DML, migration, role, grant or credential was changed; no Google Sheets/source/customer/price row was read; no Crosswalk permission changed; no Qdrant, Docker, provider or message operation occurred.

**Conclusion:** C1 and D are compatible at the logical level. The next real blocker is evidence of source ownership and read permission, not another architecture redesign. The safe engineering work that can continue without that evidence is limited to synthetic cross-package contract tests and documentation.
