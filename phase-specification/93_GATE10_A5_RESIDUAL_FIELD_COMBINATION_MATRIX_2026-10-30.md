# Gate 10 A5 — Price / Currency / Inventory / Service Field Coverage Matrix

**Date:** 2026-10-30  
**Status:** PARTIAL — accepted scoped coverage is broad, but not all intersections have been proven.  
**Purpose:** Deduplicate the existing T-334–T-356 evidence before authorizing any additional test. This is a coverage reconciliation, not a new runtime test.

## 1. Counting rule

- Count only a successful accepted execution or an explicit successful retest.
- Do not count a failed intermediate run as accepted just because the workflow execution status was `success`.
- Preserve separate cases for user-request scope, source-field presence, selected-record identity, retrieval completeness and evidence/ledger consistency.
- Do not infer a complete Cartesian-product test matrix or a precise number of remaining tests from a selected set of fixtures.
- A scoped PASS covers only the named fixture and assertions; it is not a global Gate 10 PASS.

## 2. Accepted Product-field coverage

| Requested scope / source condition | Accepted evidence | Confirmed behavior |
|---|---|---|
| Price + Inventory present; currency/unit absent; complete retrieval | T-334 / execution 2688, 14/14 | Both requested numeric facts preserved, unit not invented, missing unit disclosed, `price_currency_unit` unresolved, review required. |
| Price + Inventory present; currency/unit absent; partial retrieval | T-335 / execution 2689, 17/17 | Known Price and Inventory survive; only missing currency unit remains unresolved; incomplete retrieval disclosed without calling known values unconfirmed. |
| Price present; Inventory absent from request | T-338 / execution 2693, 17/17 | Price-only response; no inventory volunteered; no currency invented; unit unresolved. |
| Price only under partial retrieval; unit absent | T-340 retest / execution 2696, 18/18 | Price-only evidence retained; exactly one canonical incomplete-retrieval caveat; no Inventory volunteered. |
| Inventory present; Price absent; partial retrieval | T-336 / execution 2690, 17/17 | Known Inventory retained; only product Price unresolved; no price/currency or zero-stock claim fabricated. |
| Inventory-only request; complete retrieval | T-337 / accepted execution 2692, 16/16 | Only Inventory reported; co-present Price not volunteered; no unrelated fields. |
| Inventory-only request; partial retrieval | T-339 / execution 2694, 18/18 | Known Inventory retained with incomplete-results caveat; no Price/currency volunteered; no live availability claim. |
| Partial-retrieval caveat behavior where Writer omitted it | T-341 / execution 2697, 19/19 | Guard added exactly one canonical caveat while preserving the known Inventory evidence; no Price/currency claim. |

## 3. Accepted Service-field coverage

| Requested scope / selected-row condition | Accepted evidence | Confirmed behavior |
|---|---|---|
| Availability + Duration both present on selected Service row | T-343 / execution 2700, 15/15; T-346 / execution 2704, 13/13 | Both fields reported and evidenced from the same selected Service record; complete / Guard passed; no booking/completion claim. |
| Availability present, Duration missing on selected row; unrelated row contains Duration | T-347 / execution 2705, 14/14 | Availability retained; exactly `service_duration` unresolved; unrelated Duration not borrowed; evidence only lists selected Availability. |
| Duration present, Availability missing on selected row | T-345 / execution 2703, 13/13 | Duration retained; Availability uncertainty disclosed; generic Availability removed from covered ledger; missing Availability removed from evidence; partial / review required. |

## 4. Accepted mixed Product + Service coverage

| Combined request / source condition | Accepted evidence | Confirmed behavior |
|---|---|---|
| Product Inventory + Service Duration; both facts present; both retrievals partial; Service Availability not requested | T-342 retest / execution 2699, 18/18 | Inventory and Duration retained with correct domain evidence; one canonical retrieval caveat; no false Availability unresolved item; no Price/currency claim. |
| Product Inventory + Service Availability + Duration all present on selected rows | T-350 / execution 2708, 9/9; T-356 / execution 2716, 12/12 | All requested parts covered; selected Service row used for both service fields; unrelated Service Duration not borrowed; complete / Guard passed. |
| Product Inventory + Service Duration present; selected Service Availability missing | T-349 / execution 2707, 8/8 | Product Inventory and Service Duration retained; Service Availability unresolved once and not covered; unsupported Availability removed; unrelated Service row not cited. |
| Product Inventory absent; selected Service Availability present; selected Service Duration absent | T-355 / execution 2715, 12/12 | Unsupported Inventory claim removed and removed from covered ledger; Inventory and Service Duration unresolved once each; Service Availability retained; unrelated Duration not borrowed. |
| Mixed current-main prompt recheck: Inventory + Service Availability present; Service Duration absent vs present positive control | T-352 / executions 2802 and 2804, 13/13 negative + 12/12 positive | Prior `fields=[]` observation did not reproduce with exact current answer-path parameters; negative and positive evidence were row-scoped; unrelated Service Duration not cited. No new Guard patch justified by that earlier observation. |

## 5. Failed intermediate executions — do not count as accepted coverage

| Attempt | Result | Accepted resolution / disposition |
|---|---|---|
| T-340 / execution 2695 | 19/20; duplicate incomplete-retrieval caveat | T-340 retest / 2696 passed 18/18 after disclosure-deduplication correction. |
| T-342 / execution 2698 | 18/20; duplicate caveat and false Availability intent caused by matching «موجودی» | T-342 retest / 2699 passed 18/18 after targeted Guard correction. |
| T-344 / execution 2701 | Availability remained incorrectly covered and cited despite missing on selected row | T-345 / 2703 passed after ledger correction; T-346 / 2704 positive control passed. |
| T-348 / execution 2706 | Mixed Product+Service ledger/evidence conflict | Targeted negative/positive retests T-349 / 2707 and T-350 / 2708 passed. |
| T-351 / execution 2709 | 9/10; empty evidence fields | T-352 exact-current-prompt recheck passed both negative and positive controls (13/13 and 12/12); no additional Guard patch justified. |
| T-353 / execution 2713 | 8/9; Writer emitted Inventory without source value; Guard removed claim but ledger still conflicted | T-354 / 2714 still showed ledger conflict; T-355 / 2715 passed 12/12 after ledger reconciliation. T-356 / 2716 passed the positive control. |

## 6. Confirmed coverage boundary and remaining A5 gap

The accepted evidence above establishes useful Product-only, Service-only and mixed Inventory+Service behavior. It does **not** establish every combination across:

- Product Price present / absent;
- currency-unit present / absent;
- Product Inventory present / absent;
- Service Availability present / absent;
- Service Duration present / absent;
- complete / partial retrieval;
- one or multiple selected Service records.

The specific intersection not demonstrated by the inspected T-334–T-356 artifacts is a **mixed Product Price + missing currency-unit request together with Service Availability and/or Duration**. Existing Price tests are Product-only; accepted mixed-domain cases centre on Inventory plus Service fields. Do not count this intersection as passed until there is an exact source-backed fixture and accepted result.

### Recommended next bounded candidate

After the current exact Response Guard and its required context-building nodes can be staged in an isolated no-I/O harness with synthetic model outputs pinned (no actual Groq calls), add only the following targeted pair:

1. Positive control: Product Price exists but unit is absent; selected Service Availability and Duration both exist. Preserve the numeric Price without appending a guessed currency, preserve both selected Service facts, cite each field to the correct domain/record, mark the currency unit unresolved, and do not add unrelated inventory or booking claims.
2. Negative control: same mixed request, but one requested selected-Service field is absent (or Product Price is absent in a separate explicitly declared variant). Keep only the present supported facts, mark exactly the missing request part unresolved, and never borrow a field from an unrelated Service row.

Do not implement a Guard patch before a reproducible failure. Do not use a reduced Guard or an in-memory rewrite as a substitute for exact current Guard evidence. If exact harness staging cannot be achieved safely, record the candidate as blocked rather than run an invalid approximation.

## 7. Gate decision

- A5 remains **PARTIAL**. The matrix is a deduplication and coverage map, not closure evidence.
- A4 remains **OPEN / NOT AUTHORIZED** until an actual booking operation and source contract are explicitly approved. Service Availability does not mean a reservation was made.
- The result does not authorize any live workflow execution, Google Sheets/CRM/Customer_State/Qdrant writes, sender action or publication.
- Reuse accepted evidence above; do not rerun unchanged T-334–T-356 cases.


## Supplemental cross-domain Price / Service intersection — 2026-10-31

The specific intersection identified in this matrix is now covered by the new targeted regression set:

- **T-436 / Execution 3511 — PASS by complete output review:** Product Price exists with no source currency unit; selected Service Duration exists and Availability is missing. The exact patched Guard removes the unsupported Availability claim, preserves Product Price and Service Duration, keeps only `service_availability` and `price_currency_unit` unresolved, and does not create generic `price` unresolved.
- **T-441 / Execution 3526 — PASS 10/10 assertions:** exact current main Build Answer Context, Build Response Planning Context, Build Response Writer Context and Response Guard were executed together in a synthetic no-I/O harness. Product Price exists with no currency unit; selected Service Availability and Duration are present. Product Price remains numeric with unit uncertainty disclosed, both Service fields remain covered, evidence IDs/fields remain correctly scoped, only `price_currency_unit` is unresolved, and Guard remains partial/review_required.
- **T-437 / Execution 3512 — PASS by complete output review:** explicit Service Price request continues to validate and preserve Service.Price with configured `تومان`.

**Updated decision:** the previously missing mixed Product Price + missing currency + Service field intersection is now **PASS_SCOPED** for the tested positive and negative fixtures, including one deterministic integrated pipeline pass. Do not replay the same cases unchanged.

**A5 overall remains PARTIAL** because this targeted pair does not prove every Cartesian combination across all Product Price/Inventory, currency, Service Availability/Duration, selected-row count and retrieval-completeness states. This is a scoped closure of the named intersection, not a universal Gate 10 PASS. Booking A4 remains not authorized/out of scope.

Evidence: [Spec 96](96_T436_T437_MIXED_PRICE_SERVICE_GUARD_REGRESSION_2026-10-30.md) and [Spec 99](99_RESPONSE_BUILDER_DRAFT_INTEGRATION_AND_ACCEPTANCE_2026-10-31.md).
