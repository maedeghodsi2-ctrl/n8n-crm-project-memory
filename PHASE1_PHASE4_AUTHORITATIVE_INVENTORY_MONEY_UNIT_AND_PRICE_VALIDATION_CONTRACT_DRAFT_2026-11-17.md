# Authoritative Inventory Money-Unit and Price Validation Contract
**Date:** 2026-11-17  
**Status:** DESIGN DRAFT — SOURCE-OF-TRUTH RULE ACCEPTED — IMPLEMENTATION / EXECUTION NOT AUTHORIZED  
**Scope:** Phase 1 / Phase 4 onboarding, business configuration and price/stock answer guard  
**Decision:** Extends DEC-24 in `PHASE4_BUSINESS_CONFIGURATION_DECISION_REGISTER_2026-11-17.md`

## 1. Governing rule

The platform's verified internal inventory/stock and price records are authoritative for price currency, denomination and amount scale. A business respondent's statement, preference, example, city, language or country does not override those records.

The business respondent is not asked to choose or declare currency or denomination. V3 Q10 only reports whether a price list is ready; it is not evidence of a price source, currency, denomination, amount scale or access permission.

Examples:
- If the verified source stores amounts in Rial, the approved source profile is Rial even when the respondent says Toman.
- If the verified source stores amounts in Toman, the approved source profile is Toman even when the respondent says Rial.
- A bare `IRR` code is not sufficient where the source may store either Rial or Toman-denominated amounts. Currency identity and source denomination are separate facts.

## 2. Source authority and resolution order

1. **Inventory source with price fields:** When the verified inventory contains the relevant item/variant/location, sale price, currency identity, denomination and amount-scale metadata, use those fields as the source of truth.
2. **Inventory with stock only:** If inventory stores quantity/availability but not price, use only the platform-designated authoritative price master. The price record must match the inventory record by the approved item key and applicable scope (at minimum product/SKU and, where relevant, variant, branch/location and effective period). The operator must verify that the price master is reconciled with the inventory source.
3. **No reliable match or evidence:** Do not substitute the business owner's verbal/written statement, a public market convention, a locale, an address, an LLM inference or a guessed conversion. Block price-dependent responses and transactions for the affected record until the operator resolves the source.
4. **Multiple active sources:** A source-priority rule must be configured and evidenced before use. If two sources disagree on amount, currency, denomination, scale, product identity or effective period, the affected record is blocked pending reconciliation.

A source is not authorized merely because it is named in an intake answer. The operator must select the exact resource, inspect its actual fields, confirm its permission boundary and record the verification evidence. This document grants no read/write/External-AI permission.

## 3. Money-unit profile

A verified money-unit profile must distinguish the following concepts; do not collapse them into an ambiguous currency string:

| Attribute | Meaning | Requirement |
|---|---|---|
| `profile_version` | Version of the approved unit interpretation | Required; immutable per revision |
| `unit_definition_id` | Internal versioned definition linking this denomination to its conversion basis | Required; must match operator evidence |
| `currency_code` | ISO 4217 currency identity | Required; e.g. IRR where appropriate |
| `source_denomination` | The exact versioned unit in which the source amount is stored | Required; explicit source evidence; never use bare `RIAL`, `TOMAN` or `IRR` as the denomination identifier |
| `base_unit` | Exact base unit used for internal reconciliation | Required |
| `factor_to_base` | Exact multiplier from source denomination to base unit | Required; decimal-safe and explicit |
| `amount_precision` | Permitted source decimal precision/scale | Required; must match source schema |
| `source_system` / `source_field` | Exact verified source and amount field | Required in internal source-binding evidence |
| `item_key` / scope | Product/SKU, variant and applicable branch/location scope | Required for deterministic joins |
| `effective_from` / `effective_to` | Time range during which the unit interpretation is valid | Required; no implicit carry-forward after a unit change |
| `verified_at` / evidence reference | Operator verification time and auditable evidence | Required |

For the Rial/Toman example, the conversion relationship must be represented explicitly and exactly (one Toman equals ten Rials); do not assume that the source's `IRR` label alone proves the denomination. The approved profile must preserve the exact unit that the source stores.

The physical serialization of `Pilot_Business_Config.Price_Currency_Unit` remains subject to a separately approved schema version. Do not write an ad hoc string or JSON format into the live Sheet. The existing field remains Required=True / Nullable=False in the last verified metadata snapshot; the field is populated only after the exact source profile and serialization are approved.

## 4. Price, stock and quantity are independent

- Price amount + currency/denomination describes the money value.
- Stock quantity + unit of measure (UOM) describes inventory quantity (for example item, pack, kilogram or litre).
- Product identity and variant identify what is being priced.
- Availability describes whether the item can currently be sold or supplied.

Do not use the currency unit as a substitute for stock UOM. Do not infer that a price is available merely because a price record exists. An explicitly out-of-stock item may have a valid price, but the system must not claim it is available.

## 5. Conversion and display rules

- Preserve the source amount and source denomination as first-class values.
- Use decimal-safe or integer arithmetic; do not use binary floating-point for monetary calculations.
- Do not silently convert the customer-facing denomination. The default display denomination is the verified source denomination.
- Conversion for cross-source reconciliation or arithmetic is allowed only where the exact factor, direction, precision, effective period and profile version are explicitly approved.
- Any rounding rule must be explicit, versioned and appropriate to the transaction/display context. If exact conversion cannot be represented without unauthorized rounding, block the affected calculation.
- A calculation combining records with different profiles is blocked unless an approved conversion path exists for every record and the effective dates overlap.
- Never ask an LLM to infer a conversion factor, parse ambiguous thousands/decimal separators, or repair malformed source amounts.

## 6. Freshness, conflicts and fail-closed behavior

- A current authoritative record and an active unit profile are both required.
- Source freshness thresholds must be set internally per source; they are not selected by the respondent. If a price record is older than the approved threshold, mark it stale and do not quote it as current.
- An unknown, missing, expired, conflicting or unverified denomination/scale blocks price quoting and purchase/booking actions that depend on that price.
- A unit-profile change creates a new version with an effective time; historical amounts retain their prior profile.
- If the source is inaccessible or its permission is not approved, do not attempt a read and do not quote prices from cached assumptions.
- A zero price is distinct from a missing price. Zero is usable only when explicitly recorded and valid in the source.
- Negative values are not interpreted as ordinary sale prices; they require a separately defined adjustment/credit/discount record type and its own validation.

## 7. Configuration and intake mapping

- `BUSINESS-INTAKE-FA-V3-SIMPLE` must not ask the respondent for currency, denomination, amount scale, price source locator or source permission.
- Q10's price-list-readiness answer remains intake context only.
- `Pilot_Business_Config.Price_Currency_Unit` remains required and is populated from the verified inventory/price master profile, not from the respondent.
- If one Business_ID has multiple legitimate price scopes (for example branch-specific profiles), the operator must bind each record to an explicit scope/profile. A single business-wide profile must not be falsely applied to records with different units.
- If the current schema cannot represent multiple active profiles safely, block those records until the profile/serialization contract is extended and approved; do not compress multiple units into one ambiguous value.
- No Data_Dictionary, Schema_Crosswalk, Sheet value, database object, role, permission or workflow is changed by this design note.

## 8. Synthetic acceptance fixture matrix

The following are synthetic test specifications and expected outcomes. A local, isolated reference-rule check was run against all 28 cases: **28/28 expected decisions passed**. This is a policy/reference check only, not an n8n, Google Sheets, database, provider or production integration test. All fixtures were synthetic; no live business/customer/inventory data was read or written.

| Test ID | Synthetic fixture | Expected outcome |
|---|---|---|
| MU-01 | Inventory explicitly stores IRR-denominated Rial; respondent claims Toman | Accept source profile as Rial; ignore respondent claim |
| MU-02 | Inventory explicitly stores Toman-denominated amounts; respondent claims Rial | Accept source profile as Toman; ignore respondent claim |
| MU-03 | Source has `IRR` but no evidence whether the amount is Rial or Toman | BLOCK price use; currency code alone is ambiguous |
| MU-04 | Currency code missing or invalid | BLOCK |
| MU-05 | Price amount exists but denomination/scale metadata is missing | BLOCK |
| MU-06 | Inventory contains price, item key and complete verified money-unit profile | ACCEPT |
| MU-07 | Inventory contains quantity only; approved price master matches SKU, variant, location and effective period with same verified profile | ACCEPT |
| MU-08 | Price master item key does not match inventory item | BLOCK |
| MU-09 | Price belongs to a different product variant | BLOCK |
| MU-10 | Branch-specific price does not match the inventory branch/location | BLOCK |
| MU-11 | Inventory and price master disagree on amount or denomination for the same scoped item | BLOCK pending operator reconciliation |
| MU-12 | Different branches use different denominations, each with an explicit verified branch/profile binding | ACCEPT only within each exact branch scope; never mix profiles silently |
| MU-13 | Records have mixed denominations but no unambiguous per-record/per-branch profile binding | BLOCK affected records |
| MU-14 | Money-unit profile is expired or outside its effective interval | BLOCK |
| MU-15 | Source denomination changed but the profile was not versioned/effectively dated | BLOCK |
| MU-16 | Source amount precision exceeds the approved precision or would require silent rounding | BLOCK |
| MU-17 | Decimal/thousands separators are ambiguous in source text | BLOCK; no locale-based parsing guess |
| MU-18 | Explicit source price is zero and source record marks it as a valid free item | ACCEPT zero as an explicit amount |
| MU-19 | Price is absent/null rather than explicit zero | BLOCK price quote |
| MU-20 | Ordinary sale-price field contains a negative amount | BLOCK; require an explicit adjustment/credit record type |
| MU-21 | Price record exceeds its internally approved freshness threshold | BLOCK current-price claim |
| MU-22 | Price is current but inventory explicitly says out of stock | Price may be quoted; availability claim/sale action remains blocked |
| MU-23 | Line-item totals use the same verified money-unit profile and exact decimal arithmetic | ACCEPT calculation |
| MU-24 | Calculation combines Rial and Toman records without an approved conversion profile | BLOCK combined calculation |
| MU-25 | Cross-source conversion has an exact approved factor, version, effective period and rounding rule | ACCEPT reconciliation only; retain source denomination for display |
| MU-26 | Stock UOM is pack while another record is item, with no approved quantity conversion | BLOCK quantity comparison; do not confuse it with currency validation |
| MU-27 | Respondent writes a currency/denomination claim in free text, contradicting the source | Ignore claim as authority; follow verified source |
| MU-28 | Inventory/price source is not selected, permission is absent, or source access fails | Do not read; BLOCK source-dependent price use |

## 9. Release gates for price-dependent behavior

All gates must pass before the system can quote a current price or take an action dependent on it:

1. Exact inventory/price resource and source fields selected by the operator.
2. Read permission independently approved; field-level access is least-privilege.
3. Product/SKU/variant/location match verified against the inventory record.
4. Currency identity, source denomination and amount scale evidenced.
5. Money-unit profile is versioned, effective-dated and schema-valid.
6. Source precedence, freshness threshold and reconciliation rule approved.
7. Conflict, missing, stale, expired and malformed-source tests pass using synthetic fixtures.
8. Price presentation uses the source denomination; no silent conversion.
9. Transactional actions have their own authorization and idempotency gates; a valid price profile does not authorize a transaction.

## 10. Explicit non-effects

This contract does not authorize or perform:
- any live Sheet/Data_Dictionary/Schema_Crosswalk write;
- any source binding, permission grant or credential selection;
- any Google Sheets/n8n/database read of business/customer/inventory values;
- any SQL, migration, role, grant or DB mutation;
- any workflow execution, publication or activation;
- any SMS/provider API request, outbound message or purchase/booking transaction.

## 11. Next work

Prepare a schema-compatible serialization proposal for `Price_Currency_Unit` and an operator verification record that links the unit profile to the exact source and effective period. Then perform static review of the proposal against the actual 20-field Pilot schema and the existing Data_Dictionary contract. Do not modify live metadata or read live inventory data until separately authorized.

## 12. Version-1 rollout simplification and candidate serialization

To keep the first business-specific workflow simple:
- Version 1 supports one active currency + source denomination + amount-scale profile per Business_ID/config revision.
- If the verified inventory has multiple active denominations, currency identities or incompatible amount scales within the same business scope, do not choose a default or build a complex branch/product matrix in the first release. Block price-dependent behavior until the operator normalizes the inventory or a separately approved later schema explicitly supports multiple profiles.
- Stock quantity UOM remains a separate matter and does not create a second money-unit profile.

### Candidate value for the existing STRING field

The following is a **candidate serialization only**, not an approved live value or metadata change. It illustrates the minimum deterministic payload that a STRING field could hold after downstream compatibility is verified:

```json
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
```

For a source explicitly storing the legacy pre-redenomination Rial, `source_denomination` is `IRR_PRE_REDENOMINATION` and `factor_to_base` is `1`. ISO currency identity remains separate from the source denomination. Decimal conversion factors are represented as strings to avoid binary-float interpretation. `unit_definition_id` and the source denomination must be exact versioned identifiers. The exact key set, validation, serialization and consumer parsing must be versioned and approved before writing this value to `Pilot_Business_Config.Price_Currency_Unit`. Do not use the bare string `RIAL` as an everlasting unit identifier.

The source system, exact source field, item scope, effective period, verification actor/time and evidence reference belong in a separate operator-controlled verification record; they must not be inferred from this unit payload. No physical verification registry/table is created by this draft.

### Existing metadata mismatch to resolve before implementation

The last verified Data_Dictionary snapshot describes `Price_Currency_Unit` as Required=True / Nullable=False, with `Source_Of_Truth=Business Profile` and a manual update path. That source ownership no longer matches DEC-24. A future approved metadata diff must move the logical source of truth to the verified internal inventory/price master and make the Config value an operator/system-derived projection. The exact allowed metadata enum/value for that source and update method must be checked against the actual Data_Dictionary before changing it.

Until that metadata diff and all downstream consumers are reviewed, do not write the candidate JSON or any other unit string to a live Sheet.

## 13. Local reference-check result

- MU-01 through MU-28: **28/28 PASS** against an isolated, synthetic reference-rule evaluator.
- The check covered source authority, exact item/variant/location matching, explicit money-unit evidence, expiry/freshness, amount precision, zero vs. missing, negative values, mixed profiles, approved conversion and stock-UOM distinction.
- This result does not prove the existing workflows or any deployed code enforce the contract. No n8n node, Google Sheet, Data_Dictionary, Crosswalk, database or provider was exercised.

## 14. Latest metadata revalidation attempt

The inactive read-only metadata-summary workflow was inspected. Its Google Sheets nodes are explicitly bound through the native resource picker to the intended workbook and to the `Data_Dictionary` and `Schema_Crosswalk` tabs. A manual read-only execution was attempted twice and both attempts failed at the first Google Sheets read with DNS `EAI_AGAIN` for `sheets.googleapis.com`. No metadata rows were returned by those attempts. No workflow configuration was changed; no Business_Profile, Pilot_Business_Config or customer rows were read in this revalidation attempt. Stop here rather than retry again or infer the current live metadata. The last previously verified metadata snapshot remains the only evidence until a new successful read is available.

## 15. Denomination definition versioning and downstream response-guard compatibility

The prior illustrative `base_unit: "RIAL"` was too ambiguous for long-term use. The illustrative value now uses `IRR_PRE_REDENOMINATION`; this remains a proposal only. A source explicitly storing legacy Toman may use `TOMAN_PRE_REDENOMINATION` with an explicit factor to that versioned base. A source explicitly storing legacy Rial may use `IRR_PRE_REDENOMINATION` with factor 1. Neither mapping is inferred from the bare ISO code IRR.

Public reporting describes a four-zero Iranian currency redenomination that keeps the name Rial, with a preparation period followed by a period of dual circulation of old and new denominations. A February 24, 2026 report describes the preparation phase extending through December 2027 and a subsequent three-year transition; Reuters reported the two-year preparation plus three-year dual-circulation structure in October 2025. Consequently:
- never hardcode a timeless `RIAL` base or convert historical records in place;
- any new Rial/Qiran denomination requires an authoritative effective-date notice and explicit support in the source system;
- during dual circulation, an ambiguous source label “Rial” blocks price use until the actual old/new unit is identified;
- a denomination change creates a new effective-dated profile version; historic price facts retain their former version.

References: Reuters (2025-10-05), https://www.reuters.com/world/middle-east/iranian-parliament-approves-currency-redenomination-2025-10-05/ ; bne IntelliNews (2026-02-24), https://www.intellinews.com/iran-to-phase-out-old-rial-by-2030-in-four-zero-redenomination-427812/ . These sources motivate versioning only; they do not set a particular business's unit.

The current legacy response guard is also not compatible with the profile: it treats `price_currency_unit` and similar aliases as plain display strings, with no strict profile parsing or source-verification check. Do not pass the profile JSON to that guard. The static workflow compatibility review is `PHASE1_PHASE4_PRICE_UNIT_PROFILE_TO_EXISTING_RESPONSE_GUARDS_COMPATIBILITY_AUDIT_DRAFT_2026-11-17.md`.

A separate synthetic adapter reference-check of CG-01…CG-12 passed 12/12. This was an isolated rule check, not n8n or provider integration.

## 16. Strict versioned unit-identifier rule

A money-unit profile must carry an internal `unit_definition_id` that is also present in the operator verification evidence. The `source_denomination` and `base_unit` identifiers must be versioned identifiers such as `TOMAN_PRE_REDENOMINATION` or `IRR_PRE_REDENOMINATION`; a bare `RIAL`, `TOMAN` or `IRR` is ambiguous and must be rejected.

The additional isolated checks CG-11 and CG-12 validate rejection of a bare Rial label and rejection of a profile whose unit-definition identifier does not match the operator evidence. Together, CG-01…CG-12 pass **12/12** in the local synthetic reference evaluator. This remains a reference-rule check, not deployed integration evidence.

## 17. Minimal operator verification evidence contract (logical only)

A valid money-unit profile is not self-authenticating. The profile must be matched to a separately trusted operator verification evidence object. This is a **logical payload contract only**: it does not create a new table, registry, API, credential, source binding or permission.

Minimum evidence shape:

```json
{
  "verification_id": "VERIFY-SYNTH-01",
  "Business_ID": "BIZ-SYNTH-01",
  "Config_Version": "v3",
  "source_binding_id": "SB-SYNTH-01",
  "source_system_key": "INTERNAL-INVENTORY",
  "source_field_key": "sale_price_unit",
  "source_schema_version": "inventory-schema/7",
  "profile_version": 1,
  "unit_definition_id": "IRAN_OLD_TOMAN_TO_OLD_RIAL_V1",
  "currency_code": "IRR",
  "source_denomination": "TOMAN_PRE_REDENOMINATION",
  "amount_precision": 0,
  "effective_from": "2026-01-01T00:00:00Z",
  "effective_to": null,
  "verification_status": "VERIFIED",
  "freshness": "FRESH",
  "verified_by": "OPERATOR-REF",
  "verified_at": "2026-11-18T00:00:00Z",
  "evidence_ref": "EVIDENCE-REF"
}
```

Rules:
- `Business_ID` and `Config_Version` must exactly match the configuration revision being resolved.
- `source_binding_id` must resolve to an independently approved operator-managed source binding; never store raw OAuth credentials, access tokens or private connection URLs here.
- `source_system_key`, `source_field_key` and `source_schema_version` must be derived from the exact inspected resource/schema, not from the respondent, an LLM or guessed headers.
- `profile_version`, `unit_definition_id`, currency, denomination and precision must exactly match the money-unit profile.
- `verification_status=VERIFIED`, current freshness and a valid effective period are mandatory. A stale or expired record fails closed.
- `verified_by`, `verified_at` and `evidence_ref` provide provenance. They are not accepted from a business respondent or source-row free text.
- The evidence object must contain no customer data or raw inventory/pricing values. It records the proof reference and unit metadata, not the business's product catalogue.
- A source-unit or schema change creates a new evidence revision and money-unit profile/config revision. Historical price facts retain the exact profile version used at the time.

The minimum implementation should reuse the already-governed source-binding and config-revision evidence mechanisms when their contracts are finalized. Do not create a parallel registry solely for currency unless the existing approved mechanisms cannot express the required provenance and an owner-approved schema change is made.

## 18. Local evidence-contract reference checks

The isolated synthetic evaluator checked CE-01…CE-08: valid evidence, missing source binding, Business_ID mismatch, Config_Version mismatch, wrong source field, profile/denomination mismatch, stale/unverified status, and invalid effective period. **8/8 expected decisions passed.**

This is a reference-rule check only. It did not read a live source, validate an actual source binding, call Google Sheets, execute n8n nodes or mutate any registry. Combined with the earlier reference checks, the current design has 28 money-unit-rule cases, 12 profile/guard-compatibility cases and 8 verification-evidence cases passing in isolated local evaluation. These are not end-to-end integration tests.
