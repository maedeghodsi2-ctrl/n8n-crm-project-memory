# Phase 1 + Phase 4 — Money Unit Profile, Verified Price Evidence and Guard Baseline v1

**Date:** 2026-11-19  
**Status:** CONSOLIDATED ENGINEERING BASELINE — LOGICAL CONTRACT COMPLETE; LIVE SOURCE / METADATA / PROFILE SERIALIZATION / ADAPTER / GUARD RELEASE REMAIN GATED  
**Scope:** DEC-24/25 authoritative price source, money-unit profile v1, operator verification evidence, deterministic amount validation/formatting, final price Guard and ordering with Business Registry, Config Revision and Source Binding.  
**Authority:** PHASE1_PHASE4_CANONICAL_SHARED_RUNTIME_CONTRACT_V1_FINAL_2026-11-18.md and the Package A/B/C canonical baselines.

> This is the canonical Package D baseline. It reconciles existing inventory-price, money-unit and Guard compatibility drafts. It does not authorize reading inventory/price rows, changing Data_Dictionary or Sheet values, creating a money-unit-specific table, modifying the main workflow or quoting real prices.

---

## 1. Executive decision

Money-unit correctness is a separate deterministic capability between source retrieval and response writing:

1. The **verified internal inventory/price source** determines the actual amount, currency identity, denomination, amount scale and effective scope. A respondent's statement, locale, country, city, example or LLM inference is not authority.
2. The **Business Source Binding** determines whether the platform may read the exact inventory/price resource, record and field.
3. The **Money Unit Profile** defines the exact versioned interpretation of that source amount and the permitted exact conversion basis.
4. The **Operator Verification Evidence** proves that this profile matches the exact Business_ID, Config_Version, Source_Binding_ID, source system/field/schema and effective period.
5. The **Price Evidence Adapter** validates a specific source price fact and creates a locked display value using exact decimal-safe rules.
6. The **Price-aware final Guard** checks any quoted price against that same exact price fact/profile/evidence. The generative writer never calculates, converts, rounds, guesses or appends a unit.

The current legacy Response Guard accepts scalar currency/display strings. It cannot directly consume a money-unit/v1 JSON profile or self-authenticate it. A JSON object passed as a JavaScript object can become [object Object]; JSON text can be treated as a display label. Both are unsafe.

No currency-only registry/table is created in V1. Reuse the governed Source Binding and immutable Config Revision provenance, plus their approved M005 retention/audit mechanisms. Operator evidence remains a logical record/reference contract until its exact physical storage is assigned to those existing mechanisms.

## 2. Source authority and precedence

### 2.1 Preferred source

1. **Inventory has the applicable sale price:** use the verified inventory source only when it contains the applicable item/variant/location, sale amount, currency identity, source denomination and amount-scale evidence.
2. **Inventory has stock/quantity only:** use the platform-designated authoritative price master only after exact reconciliation to inventory using the approved item/SKU key and all applicable variant, branch/location and effective-period constraints.
3. **Missing, stale or conflicting data:** block the affected price-dependent answer/action. Do not substitute respondent claims, old A001 constants, market convention, symbol, country, language, LLM inference or cached assumptions.
4. **Multiple active price sources:** require an explicit operator-approved precedence/reconciliation rule. Disagreement on amount, item identity, variant/location, currency, denomination, scale or period blocks the affected record.

A source named in an intake answer or logical Data_Sources alias is not authorized. Exact source/resource and field permission must already exist in the Resource Registry. Do not perform any read when permission is absent.

### 2.2 Respondent and intake boundary

- The business respondent is not asked to choose currency, denomination, amount scale, price source locator or access permission.
- V3 Q10 is only price-list readiness/context. It does not prove a source, actual price, currency, denomination, scale or permission.
- A respondent mismatch claim becomes an operator-review discrepancy only; it never overrides the source.
- No fixed country/city/language/profile/name inference is allowed.

## 3. V1 Money Unit Profile

### 3.1 Required logical fields

| Field | Meaning | Constraint |
|---|---|---|
| schema | Profile contract identifier | Exact supported money-unit/v1 |
| profile_version | Version of the approved unit interpretation | Required, immutable for this Config revision |
| unit_definition_id | Versioned denomination/conversion definition | Required; must exactly match operator evidence |
| currency_code | ISO 4217 currency identity | Required; does not identify source denomination |
| source_denomination | Exact versioned unit used by source amount | Required; bare RIAL, TOMAN, IRR is invalid here |
| base_unit | Exact versioned base unit for internal reconciliation | Required |
| factor_to_base | Exact multiplier from source denomination to base unit | Decimal string; no binary float |
| amount_precision | Allowed source decimal precision/scale | Required; match exact source field schema |

Candidate serialization for the last-verified STRING field Pilot_Business_Config.Price_Currency_Unit:

    {
      "schema": "money-unit/v1",
      "profile_version": 1,
      "currency_code": "IRR",
      "unit_definition_id": "IRAN_OLD_TOMAN_TO_OLD_RIAL_V1",
      "source_denomination": "TOMAN_PRE_REDENOMINATION",
      "base_unit": "IRR_PRE_REDENOMINATION",
      "factor_to_base": "10",
      "amount_precision": 0
    }

This is illustrative only. The exact schema, enum/version registry, identifier namespace, length/size bounds, canonical serialization and consumer implementation require approval before a live Sheet or Config revision stores it. Do not infer that any business uses this example.

For an exact verified legacy Rial source, a separately defined profile may use IRR_PRE_REDENOMINATION as its denomination and factor 1; this is not a universal fallback. Every unit definition must be supported by authoritative evidence and an effective period.

### 3.2 V1 scope simplification

V1 supports one active money-unit profile per Business_ID + Config_Version.

- No per-item, per-branch or arbitrary price-row profile matrix in V1.
- If the verified source contains mixed currency identities, denominations or incompatible amount scales inside that business/config scope, normalize/reconcile it or block affected price use.
- Do not choose the majority unit, newest row, default, locale or branch inferred from a customer message.
- Stock UOM is separate from money denomination; multiple units of stock do not create multiple money-unit profiles.
- A future profile-per-scope model requires a separate approved schema/contract and is not smuggled into V1.

## 4. Operator Verification Evidence

### 4.1 Required binding

The trusted evidence must bind at minimum:
- exact canonical Business_ID;
- exact Config_Version and Config Revision_ID / snapshot hash where available;
- exact approved source_binding_id;
- exact source_system_key, source_field_key and source_schema_version;
- verified source amount field and its applicable business/item scope;
- matching profile_version, unit_definition_id, currency_code, source_denomination, base_unit, factor_to_base and amount_precision;
- profile effective_from / effective_to;
- verification status and internally governed source freshness;
- trusted verified_by, verified_at and an auditable evidence_ref.

For the price-master branch, it must additionally prove the inventory/price-master join key and the required SKU/item, variant, branch/location and effective-period match.

### 4.2 Authority and data minimization

- Evidence is created/approved by a trusted platform operator, not the business respondent, source-row free text, webhook body or LLM.
- A successful status label by itself is insufficient; all exact identifiers/version/fields must match.
- Evidence contains only metadata and a proof reference, not raw product/customer rows, amounts, tokens, OAuth credentials, private URLs or source secrets.
- Reuse Source Binding audit and Config revision audit/provenance after those contracts are physically approved. Do not create a parallel currency registry just to store this evidence.
- A source/schema/profile change creates a new evidence revision and Config revision. Historical prices keep the historical profile version; never reinterpret them in place.

Candidate bounded evidence statuses include VERIFIED, STALE, EXPIRED, REVOKED, MISMATCH, REVIEW_REQUIRED; exact physical enums remain OPEN.

## 5. Price Evidence Adapter

### 5.1 Trusted inputs

The adapter accepts only:
- trusted Business_ID and a pinned current Config Revision/Version from the server;
- the exact resolved Source_Binding_ID and authorized source evidence;
- a version-supported Money Unit Profile and matching Operator Verification Evidence;
- a specific source record reference, exact item/SKU/variant/scope and raw amount string from an allowlisted source field;
- authoritative inventory state/quantity/UOM where availability must be evaluated.

It never accepts a caller/LLM-supplied currency, denomination, factor, profile ID, source locator, source amount override or permission decision.

### 5.2 Deterministic checks

Before declaring a price verified:
1. Confirm exact Business_ID / Config_Revision / binding / schema / field / evidence matches.
2. Confirm active/effective current profile and evidence.
3. Confirm source record is current and within internally approved freshness threshold.
4. Confirm exact product/SKU, variant, branch/location and effective period join.
5. Confirm amount exists; distinguish explicit zero from null/absent.
6. Reject ordinary negative sale-price amounts unless the record uses a separately approved adjustment/credit type.
7. Parse amount only under the exact source field numeric/decimal contract; ambiguous decimal/thousands separators block.
8. Enforce amount precision without implicit rounding.
9. Use decimal-safe or integer arithmetic only. No binary floating-point for monetary values.
10. Preserve raw source amount and denomination; customer display defaults to the verified source denomination. No silent conversion.
11. If a conversion is explicitly approved for reconciliation, require exact factor, direction, precision, effective period, profile version and rounding rule. If exact representation needs unauthorized rounding, block.
12. Keep price status separate from stock availability and transaction permission.

### 5.3 Bounded output

A successful adapter result is a small internal VerifiedPriceFact object:
- price status verified;
- trusted Business_ID;
- item key/SKU/variant/location;
- source record ref and source binding ref;
- exact source amount as canonical decimal string;
- currency code, unit_definition_id, source denomination and profile version;
- source/evidence verification status and freshness;
- locked display_amount;
- exact evidence refs / effective period.

The LLM-facing Writer may receive only the locked display amount and bounded evidence reference where the role needs it. It must not receive credentials, source locators or be asked to convert/format the price. The platform output/Guard preserves the display text exactly.

No price is emitted from absent, malformed, stale, expired, unverified, mismatched, conflicting, unauthorized or out-of-scope facts. A failed price lookup does not block unrelated independently answerable requests unless that request requires price.

## 6. Price-aware Final Guard and compatibility boundary

### 6.1 Legacy guard incompatibility

The currently inspected price-response Guard expects scalar aliases such as price_currency_unit, currency_unit, currency or price_currency. It does not parse money-unit/v1 JSON or validate source/evidence/version/freshness. Do not:
- pass a JSON object directly (may stringify to [object Object]);
- pass JSON text as if it were a display label;
- assume synthetic scalar T-437 proves source authorization or verified denomination;
- keep the A001 → Toman hard-coded fallback;
- append a unit after the LLM writes an amount without exact price evidence.

### 6.2 Required future Guard

A price-aware Guard must receive:
- writer's candidate price claims;
- exact verified price facts and locked display amount;
- profile/evidence/source-binding/config revision references;
- source price freshness/validity and availability state.

It must:
- detect exact quoted amount/unit claim;
- reject amount or unit altered by the writer;
- reject source/tenant/item/variant/scope/profile/evidence mismatch;
- reject expired or stale price;
- allow quote when stock says out of stock only if policy permits price display, while separately blocking availability/sale claim;
- never treat a verified price as purchase/send/booking authorization;
- return deterministic passed, review_required or blocked outcome and exact evidence refs.

This is a dedicated adapter/Guard stage, not a compatibility shim that turns the profile into an unverified scalar. Existing scalar Guard may remain available for non-price legacy tests but cannot authorize production price-dependent output.

## 7. Failure categories

Candidate bounded categories (physical result enum OPEN):
- verified;
- not_configured;
- source_denied;
- source_unavailable;
- price_missing;
- unit_profile_missing;
- unit_profile_invalid;
- evidence_missing;
- evidence_mismatch;
- stale;
- expired;
- ambiguous;
- conflict;
- review_required;
- invalid_amount;
- precision_violation;
- out_of_scope.

All categories other than verified prohibit price quoting/price-dependent transaction. Preserve the difference between unavailable, missing, denied, stale and ambiguous; never map an error to an empty source or a default unit.

## 8. Config and metadata boundary

The last successfully verified Data_Dictionary snapshot recorded Pilot_Business_Config.Price_Currency_Unit as required/non-nullable STRING. It also recorded Source_Of_Truth=Business Profile / manual update semantics; these conflict with DEC-24's verified internal source and controlled system/operator projection.

Therefore:
- keep field required/non-nullable as the last-known constraint until a fresh Data_Dictionary read proves otherwise;
- do not insert null, scalar labels, candidate JSON or a default solely to activate a Config revision;
- re-read exact live Data_Dictionary row ID and allowed token vocabulary after Sheets connectivity is restored;
- propose a minimal metadata correction and have it explicitly approved before write;
- the Business Config Engine may be implemented and synthetic-tested independently, but no production Config revision may be represented as price-ready until the required Price_Currency_Unit profile and exact evidence are valid;
- if the approved metadata/schema contract changes requiredness, update the schema through an explicit versioned owner approval; do not weaken it in code.

There is no legacy Business_Config_Master mapping for Price_Currency_Unit. Do not create a fabricated Crosswalk row or duplicate field in Business_Profile.

## 9. Resolve the cross-package dependency cycle

There is an apparent cycle:
- Package B's current Config needs a verified Price_Currency_Unit profile under the last-known required/non-nullable constraint.
- Package D needs the exact verified Source Binding to prove the profile's inventory/price source.
- Normal Package C Source Sync needs an active Config revision with the relevant domain enabled.

Resolve it through staged metadata registration versus runtime enablement:

1. Package A: approve Business Registry and M005 authority.
2. Package B: implement Config schema catalogue, revision ledger, validation and CAS APIs using synthetic snapshots. Do not activate a real business Config revision as price-ready yet.
3. Package C1 (operator-only provisioning): register the candidate Source Connection/Binding in PENDING_VERIFICATION / disabled state from the exact approved source manifest. A restricted operator verification path may inspect exact source headers/fields only after explicit read permission; this is not a normal Source Reader job, customer query or LLM path.
4. Package C1 verification: confirm source owner/principal/resource/schema/price field/allowlist; then mark Binding verified but keep operational sync/LLM use disabled until the Config current revision and other gates pass.
5. Package D: create the Money Unit Profile and Operator Verification Evidence against that exact verified binding and exact intended Config revision/version; validate serialization/adapter/Guard on synthetic cases; commit the profile only through Config Engine approval and CAS.
6. Package B activation: activate the real Config revision only when all required fields including Price_Currency_Unit satisfy the freshly verified schema and source/evidence gates.
7. Package C2: enable scheduled Source Sync / runtime source resolution only after the relevant current Config revision says the domain is enabled and the matching binding is verified/active.
8. Price-dependent Answer Core output is enabled only when Package D adapter and price-aware Guard are released. Other independently authorized non-price answers must still obey their own current Config/source gates.

No source data read is permitted in step 3 without explicit source read permission and a restricted platform-verifier principal. A PENDING_VERIFICATION binding never authorizes customer, LLM or normal sync access. If the operator cannot use a narrowly scoped verification path, the source binding remains pending and the cycle stays blocked; do not bypass it with Config aliases or a direct Reader call.

## 10. Bounded synthetic evidence already accepted

- MU-01…MU-28: 28/28 local synthetic money-unit rule outcomes accepted.
- CG-01…CG-12: 12/12 local synthetic profile/Guard compatibility reference outcomes accepted.
- CE-01…CE-08: 8/8 local synthetic operator-evidence outcomes accepted.
- Total: **48/48 synthetic reference decisions**.

These results do not prove live source selection, actual Business Source Binding, live Data_Dictionary serialization, PostgreSQL persistence, n8n adapter/Guard execution or production price output. Reuse these accepted cases; do not rerun or create new global T-series IDs for identical rules.

## 11. Proposed integration acceptance plan

These are proposed Package D integration tests, not existing PASS results or global T-series IDs.

1. Verified inventory source with price/denomination/scale → exact profile/evidence.
2. Inventory quantity-only + price master exact SKU/variant/location/effective match → accepted; mismatch → blocked.
3. Bare IRR with uncertain source denomination → blocked.
4. Respondent claims a different unit → ignored as authority; operator discrepancy only.
5. Missing/mismatched Business_ID, Config revision, Source Binding, field or schema evidence → blocked.
6. Missing/unknown unit_definition_id or bare denomination/base-unit token → blocked.
7. Stale/unverified/expired evidence or profile outside effective period → blocked.
8. Ambiguous amount separator, invalid currency, missing price, negative sale amount or excess precision → blocked.
9. Explicit valid zero amount is preserved; null/missing remains blocked.
10. Decimal-safe conversion/reconciliation with exact approved profile/direction/precision/effective period → exact; no unauthorized rounding.
11. Mixed profiles in one Business/config scope → block until normalized.
12. Stock UOM is independent; current price does not prove availability.
13. Price display remains exact locked output; writer cannot change amount/unit.
14. Guard rejects [object Object], JSON-as-label, stale scalar, hard-coded A001 unit, altered amount or wrong item/source/evidence.
15. Source unavailable/denied/timeout does not trigger cached/default unit.
16. A valid price fact does not authorize purchase, booking, provider send, payment or inventory write.

## 12. Open gates and prohibited assumptions

| Open gate | Why OPEN | Blocked action |
|---|---|---|
| Exact live Data_Dictionary row/token vocabulary | Latest metadata revalidation failed EAI_AGAIN | Metadata diff or Price_Currency_Unit Sheet write |
| Exact inventory/price source and price field | No current authorized live source inspection | Profile verification and price quoting |
| Exact source ownership/Business_ID binding | A001 is only a candidate until approved | Source Binding activation/read |
| Required V1 profile/serialization schema | Candidate JSON only | Production Config revision |
| Operator evidence storage/actor process within Source Binding + Config audit | Logical contract only | Profile status VERIFIED |
| Deterministic decimal parser/formatter and precision/rounding rules | Source schema and formatter contract not yet implemented | Display/calculation |
| Price-aware final Guard | Legacy scalar Guard incompatible | Price-dependent Answer Core output |
| M005 snapshot/audit retention and holds | Package A owner approvals pending | Durable profile/evidence revision writes |
| Business Config approval/current pointer/CAS | Package B physical gates pending | Active Config revision |
| Exact scope where one profile is valid | One Business_ID + Config_Version is V1; mixed source data blocks | Multi-branch/per-item profile support |

Do not use the LLM to parse money values, infer denomination, convert/round, or decide source freshness. Do not treat a profile as self-authenticating. Do not use a bare ISO currency code as source denomination. Do not use the A001 Toman fallback. Do not price from cache or respondent claims.

## 13. Source artifacts reconciled

- PHASE1_PHASE4_AUTHORITATIVE_INVENTORY_MONEY_UNIT_AND_PRICE_VALIDATION_CONTRACT_DRAFT_2026-11-17.md
- PHASE1_PHASE4_INVENTORY_PRICE_CURRENCY_UNIT_ACCEPTANCE_TEST_PLAN_DRAFT_2026-11-17.md
- PHASE1_PHASE4_PRICE_UNIT_PROFILE_TO_EXISTING_RESPONSE_GUARDS_COMPATIBILITY_AUDIT_DRAFT_2026-11-17.md
- PHASE1_PHASE4_BUSINESS_CONFIG_REVISION_ENGINE_CANONICAL_BASELINE_V1_2026-11-19.md
- PHASE1_PHASE4_RESOURCE_BINDING_REGISTRY_RESOLVER_CANONICAL_BASELINE_V1_2026-11-19.md
- PHASE1_PHASE4_BUSINESS_REGISTRY_M005_M006_CANONICAL_IMPLEMENTATION_BASELINE_V1_2026-11-19.md
- PHASE1_PHASE4_CANONICAL_SHARED_RUNTIME_CONTRACT_V1_FINAL_2026-11-18.md

**Classification:** Documentation-only consolidation. No live inventory/price/customer row read, Data_Dictionary/Sheet change, DB object, role/grant, credential, n8n workflow, Qdrant collection/point, provider call, Docker or runtime mutation occurred.


## 14. Evidence / revision hash ordering — avoid a self-referential hash

The Operator Verification Evidence must not create a hash cycle with the Config snapshot that stores its evidence reference.

V1 evidence binding:
- bind exact Business_ID + Config_Version + Revision_ID (once allocated);
- bind exact Source_Binding_ID + source system/field/schema + profile_version + unit_definition_id + full canonical Money Unit Profile hash + effective interval + trusted verifier/time/evidence reference;
- the Config draft stores the resulting evidence_ref alongside the exact profile;
- compute the final Config Snapshot_Hash only after both profile and evidence_ref are present;
- the approval record approves that final Config Snapshot_Hash and Schema_Version;
- after activation, the audit event may record the final Config Snapshot_Hash as a one-way link to the evidence object.

Do not require the evidence object to contain the final Config Snapshot_Hash if doing so makes the snapshot hash depend on itself. If a later approved storage model needs the final hash in evidence, use a separate post-commit attestation/link record, not a cyclic field embedded in the hashed Config snapshot.
