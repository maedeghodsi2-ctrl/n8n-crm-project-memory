# Price Money-Unit Profile to Existing Response-Guard Compatibility Audit
**Date:** 2026-11-17  
**Status:** READ-ONLY STATIC AUDIT + SYNTHETIC REFERENCE CHECK — NO WORKFLOW CHANGE  
**Related decision:** DEC-24 — inventory/price master is authoritative  
**Scope:** Compatibility between the money-unit profile contract, existing price-response regression harnesses, and Phase 4 lifecycle message safeguards.

## 1. Executive result

The new `money-unit/v1` profile is **not directly compatible** with the currently inspected price-response guard. Do not write the JSON profile into `Pilot_Business_Config.Price_Currency_Unit` and pass it to the legacy guard unchanged.

The existing guard treats `price_currency_unit` / `currency_unit` / `currency` / `price_currency` as one display string. It does not parse or validate a money-unit profile, source verification evidence, denomination version, effective dates or source freshness. If a JavaScript object is passed, `String(object)` becomes `[object Object]`; if serialized JSON is passed, that JSON text may be treated as the display label. Neither result is safe.

## 2. Evidence from the current n8n definitions

All workflows below were inspected read-only and are inactive:

| Workflow | ID | Observed behavior |
|---|---|---|
| CRM T-434 Exact Current Guard | `GmrJ9z5XGYxiQtPQ` | Synthetic business context has null currency fields; the Response Guard reads scalar currency aliases and modifies price mentions in answer text. |
| CRM T-436 Exact Guard Patch | `IwQkgqQhAqiAT0KU` | Synthetic business context has null currency fields; same scalar-based guard pattern. |
| CRM T-437 Explicit Service Price Positive Regression | `h4eX4E067KXzZeyr` | Synthetic context hardcodes `price_currency_unit`, `currency_unit` and `currency` to `"تومان"`; there is no source verification record or inventory provenance in that fixture. |

T-437 therefore proves only that a plain display string can be present in a synthetic context. It does **not** prove that the value came from the authoritative inventory/price master, that Rial/Toman denomination was verified, or that the amount scale is correct.

The current Phase 4 main workflow (`4WbjLyw6AWo229Ym`) is also inactive. Its lifecycle draft-review prompt restricts material claims to `approved_facts` and explicitly rejects invented prices. Its privacy-safe business-knowledge query also prohibits inferring prices unless explicitly present in approved public business knowledge. The main Phase 4 lifecycle workflow is not a price engine; product/inventory intelligence remains a separately parked extension. Keep it that way for now.

## 3. Required compatibility boundary

Keep these concepts separate:

1. **Stored profile:** The versioned source-unit definition serialized in `Price_Currency_Unit`.
2. **Verification evidence:** An internal operator-controlled record binding that profile to the exact source, fields, Business_ID, effective period, verification and freshness.
3. **Price fact:** A specific source-backed item price with exact item/variant/scope, amount, source record, timestamp and profile version.
4. **Display value:** A deterministic formatted string produced by the platform using the verified profile. The LLM must not calculate, convert, round or infer the price unit.

A future adapter must:

- Strictly parse only a supported schema version; reject malformed JSON, unexpected keys/versions and scalar-only currency claims.
- Require an active, verified, current source-evidence record that matches the profile version, ISO currency and source denomination.
- Match the price record to the exact Business_ID and item/SKU/variant/location scope.
- Preserve the exact source amount and source denomination.
- Validate freshness, amount syntax and configured precision before formatting.
- Return a small canonical internal structure and a preformatted display value. The response writer may use the display value but may not alter its amount or unit.
- Require the final response guard to match the quoted amount and unit to the exact cited price record and profile version.
- Fail closed for stale, missing, ambiguous, conflicting, unverified or out-of-scope evidence.

Do not build a universal multi-currency or per-item unit engine in V1. Keep one active money-unit profile per business/config revision. If the verified inventory has mixed or contradictory money denominations, block price-dependent behavior until the data are normalized or a later explicitly approved design supports multiple profiles.

## 4. Legacy field compatibility

The current string field may be retained for schema compatibility, but it must not be treated as proof of currency or denomination.

- A legacy scalar such as `"تومان"` is not authoritative by itself.
- It may be used only after a separate trusted verification record binds it to the exact inventory/price source, amount scale and effective period.
- The JSON profile must never be passed directly to the old regex-based guard as though it were a display label.
- Until a profile-aware adapter and response guard exist, price quoting using only the legacy scalar path remains blocked under DEC-24.
- Existing T-434/T-436/T-437 fixtures are regression artifacts, not an approved integration.

## 5. Candidate adapter output (internal only)

A successful adapter should expose a constrained output similar to:

```json
{
  "price_status": "verified",
  "business_id": "SYNTH-BIZ-01",
  "item_key": "SYNTH-SKU-01",
  "source_record_ref": "SYNTH-INVENTORY-ROW-01",
  "source_amount": "1400000",
  "currency_code": "IRR",
  "unit_definition_id": "IRAN_OLD_TOMAN_TO_OLD_RIAL_V1",
  "source_denomination": "TOMAN_PRE_REDENOMINATION",
  "money_unit_profile_version": 1,
  "source_verified": true,
  "source_freshness": "FRESH",
  "display_amount": "1,400,000 تومان"
}
```

This is a synthetic contract example only. The profile/evidence fields must be validated before constructing the output. The LLM should receive the locked `display_amount` and evidence reference, not be asked to infer a unit from the business description or context.

## 6. Iranian denomination transition: do not hardcode a timeless Rial base

The prior example `base_unit: "RIAL"` is too ambiguous to serve as a permanent canonical unit. Public reporting states that Iran's four-zero redenomination retains the name rial, defines a new rial at 10,000 current rials, provides for a preparation period and a later period in which old and new denominations circulate together. A February 24, 2026 report describes a two-year preparation period through December 2027 and a subsequent three-year transition; Reuters reported the two-year preparation plus three-year dual-circulation structure in October 2025.

Consequences for this architecture:

- Use explicitly versioned denomination identifiers rather than a bare `RIAL` label.
- The current legacy Toman/Rial relationship may be represented only when the source and current denomination definition explicitly prove it.
- Do not automatically reinterpret historical values when the legal currency definition changes.
- Do not enable a new-Rial or Qiran profile merely because a future date has arrived. Require an authoritative effective-date notice from the relevant monetary authority and verified source-system support.
- During any old/new dual-denomination period, a source label such as “Rial” that does not distinguish the actual denomination is ambiguous; block price use until the source is clarified.
- A denomination change creates a new profile version and preserves historical profile references.

References:
- Reuters, 2025-10-05, “Iranian parliament approves currency redenomination”: https://www.reuters.com/world/middle-east/iranian-parliament-approves-currency-redenomination-2025-10-05/
- bne IntelliNews, 2026-02-24, “Iran to phase out old rial by 2030 in four-zero redenomination”: https://www.intellinews.com/iran-to-phase-out-old-rial-by-2030-in-four-zero-redenomination-427812/

These reports are context for versioning only, not permission to set a business's unit. The actual inventory source and an authoritative current effective-date notice remain the source-of-truth requirements.

## 7. Synthetic adapter reference-check

A small isolated reference-rule evaluator was run against the following 12 synthetic cases. **12/12 passed**. This does not execute n8n, read Google Sheets, call inventory, prove the existing guard or authorize a workflow change.

| Test | Case | Expected |
|---|---|---|
| CG-01 | Valid serialized Toman profile + matching fresh verification evidence | Accept; display uses verified Toman label |
| CG-02 | Valid object Rial profile + matching fresh verification evidence | Accept; display uses verified Rial label |
| CG-03 | Legacy scalar `"تومان"` without an independently bound source proof | Block |
| CG-04 | Unsupported profile schema version | Block |
| CG-05 | Missing verification evidence | Block |
| CG-06 | Stale verification evidence | Block |
| CG-07 | Expired / ineffective profile | Block |
| CG-08 | Profile denomination does not match evidence | Block |
| CG-09 | ISO currency code exists but source denomination is absent | Block |
| CG-10 | Source amount precision exceeds the profile's permitted precision | Block |
| CG-11 | Bare `RIAL` is used as a source denomination without a versioned unit definition | Block |
| CG-12 | Profile's `unit_definition_id` does not match the operator verification evidence | Block |

## 8. Release gate before any future price integration

1. Resolve the live metadata mismatch for `Price_Currency_Unit` through a successful read of the actual Data_Dictionary and an approved metadata diff.
2. Review all consumers of the field; no consumer may treat the profile JSON as a plain text label.
3. Approve a strict, versioned profile schema and an operator verification-evidence contract.
4. Build and test the adapter/formatter/response guard against synthetic cases, including source provenance and effective dates.
5. Verify the exact inventory and price source, field access and SKU/variant/location joins through a separately approved operator process.
6. Keep the Phase 4 lifecycle workflow price-free unless a distinct later price capability is explicitly designed and approved.

## 9. Non-effects

No n8n workflow was modified, executed or published as part of this audit. No live Google Sheets rows, inventory values, business/customer data, database objects, permissions, credentials, Qdrant records, SMS/provider endpoints or production behavior were changed. All inspected workflows remain inactive.

## 10. Strict unit-definition identifiers

The profile parser must require `unit_definition_id` and compare it against the operator's verification evidence. `source_denomination` and `base_unit` must be explicit versioned identifiers; bare values such as `RIAL`, `TOMAN` or `IRR` are not accepted. This prevents old/new Rial or other denomination variants from collapsing into one ambiguous label.

## 11. Operator verification evidence contract

The profile-aware adapter also requires a separate trusted evidence object matching the money-unit profile. The minimum logical payload is defined in section 17 of `PHASE1_PHASE4_AUTHORITATIVE_INVENTORY_MONEY_UNIT_AND_PRICE_VALIDATION_CONTRACT_DRAFT_2026-11-17.md`. It binds Business_ID + Config_Version + source_binding_id + exact source field/schema version + money-unit profile version and unit-definition ID + effective period + trusted verifier/time/evidence reference.

This is not a new table or currency-only registry. V1 should reuse the already-governed source-binding and config-revision evidence mechanisms when their contracts are finalized. No raw customer data, price rows, access credentials, tokens or private URLs belong in this evidence object.

The synthetic evidence reference cases CE-01…CE-08 passed 8/8 locally. Combined isolated reference checks are MU 28/28 + CG 12/12 + CE 8/8 = 48/48. These are not end-to-end n8n, Google Sheets, inventory or database integration tests.
