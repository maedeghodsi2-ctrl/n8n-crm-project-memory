# Gate 10 / Gate 12 Residual Evidence Map — 2026-10-29

## Counting rule

A PASS here means only the named acceptance scenario has supporting scoped evidence. It is not a global Gate pass, live business-source proof, or production-readiness statement. Previous accepted test executions are reused, not rerun unchanged.

## Gate 10 — Evidence correctness and unsupported claims

| Gate 10 case | Evidence reused / added | Mapped status | Remaining constraint |
|---|---|---|---|
| A1: Availability missing; valid Duration preserved; no positive Availability claim | T-380 and T-382–T-386 scoped results; use only the exact supported row/phrase combinations from their reports | PASS_SCOPED for tested row-level variants; Gate 10 remains PARTIAL | Do not extrapolate beyond tested phrasings/record-selection shapes |
| A2: explicit Availability retained with row-specific evidence | T-382–T-386 positive controls | PASS_SCOPED for tested variants | Not every language paraphrase has been tested |
| A3: no unsupported booking/reservation-success claim | T-424, executions 3440 negative and 3441 Availability-only positive control, exact current draft Guard copied into isolated candidate | PASS_SCOPED: 2/2 cases, 13/13 assertions | No booking action or sender executed; source/capability was synthetic |
| A4: an explicit supported booking capability/action is configured and accurately reported | No acceptance evidence authorizes a live booking action or operation | OPEN / NOT IN SCOPE until an approved booking operation + source contract exists | Availability/count is not an actual reservation. No sender/action path may be enabled to close this today |
| A5: independently requested Price/currency/Inventory/Duration, partial data and missing fields | T-334–T-339 plus later scoped product/service field-ledger cases (e.g. T-347/T-352/T-355/T-356); preserve each case's own assertions | PARTIAL with substantial scoped field coverage | Do not claim whole-combination coverage; enumerate only combinations not already accepted before adding more tests |

### T-424 outcome (Gate 10 A3 only)

- Candidate: `2dGgZEQ6xxV05s5k`, version `2876a51e-a8f6-4a2e-ac2a-15fab14e4f51` (copied exact main `Response Guard` code), inactive/unpublished, eight Manual Trigger/Code nodes, no credentials/I/O.
- Execution 3440 rewrote a synthetic successful-booking claim into evidence-limited capacity information plus explicit no-booking disclosure, removed `booking_request` from `covered_requests`, added it to `unresolved_requests`, and returned `partial / review_required`.
- Execution 3441 confirmed that a supported Availability-only response remains unchanged and complete/passed, without an inappropriate booking disclaimer.
- This did not modify or execute `bale_crm 2`.

## Gate 12 / R-278 — Generic retrieval adapter contract

| Group B case | Existing/additional evidence | Mapped status | Remaining constraint |
|---|---|---|---|
| B1: configured non-Product/Service source, correct source/collection, ID and fields | None that reaches an approved real source | BLOCKED_ON_APPROVED_SOURCE | Owner must later approve source and schema |
| B2: unsupported domain fails closed before I/O | T-387, execution 2978 | PASS_SCOPED synthetic contract | Does not build a real adapter |
| B3: unknown alias/filter never silently broadens search | T-425, execution 3442 cases G12-B3-UNKNOWN-FILTER and G12-B3-KNOWN-FILTER-CONTROL | PASS_SCOPED: unknown filter rejected, no decoy returned; known alias maps exactly | Synthetic allow-list only, not production alias approval |
| B4: exact ID filter returns only intended row in real source | No approved extra-domain source | BLOCKED_ON_APPROVED_SOURCE | Contract-only exact ID is insufficient for R-278 end-to-end |
| B5: relation mapping preserves target, field, ID and units | No approved extra-domain source/schema | BLOCKED_ON_APPROVED_SOURCE | Do not invent relation or physical field mappings |
| B6: valid empty differs from error | T-387 execution 2979 | PASS_SCOPED synthetic contract | Not a real source probe |
| B7: source/transport failure differs from empty/no-match | T-387 execution 2980 | PASS_SCOPED synthetic contract | Not a real source probe |
| B8: partial source record preserves present facts and marks only missing requested fields unresolved | T-425, execution 3442 cases G12-B8-PARTIAL-RECORD and COMPLETE-CONTROL | PASS_SCOPED: 2/2 controls | Synthetic configured fields only |
| B9: Latin/Persian/Arabic-Indic IDs plus negative near-match | T-429 Execution 3468, 15 cases / 83 assertions PASS: generic adapter contract covers Latin, Persian, Arabic-Indic and mixed digits, leading zeros, alphanumeric/zero IDs, exact equality, prefix/suffix/near-match negatives, tenant scope and duplicate ambiguity | PASS_SCOPED_GENERIC_ID_CONTRACT_ONLY | Synthetic allow-list/records only; no provider filter or approved real non-Product/Service source. R-278 remains BLOCKED; Product Indexer T-415/T-416 are not extra-domain proof. |
| B10: explicit `mode=search`; missing/invalid modes reject with no indexing | T-387 execution 2981 already covered `mode=index`; T-425 execution 3442 covers missing and `fetch_all` invalid modes | PASS_SCOPED for these three rejection forms | No real adapter/index route was called; side-effect flags remain false |

### T-425 outcome (contract-only)

- Candidate: `WHLi4aZI5QEXSdSx`, version `e575f60c-5fa4-4a00-b262-c2213be8fa3b`, inactive/unpublished, four Manual Trigger/Code nodes, no credentials or I/O.
- Execution 3442: six cases / 38 assertions passed. Unknown filter produced `invalid_request/unsupported_filter`, empty records and explicit unresolved; configured alias `status → Status` mapped exactly. Partial record preserved `Name`, did not fabricate `Owner`, and returned `partial` with precisely `Owner` unresolved; complete control remained `success`. Missing mode and `fetch_all` both returned `search_mode_required` without records.
- The candidate registry and `policy_catalog` records are all synthetic. No approved source was queried, and T-387's five earlier cases were not repeated.

## Queue after this audit

1. P2 evidence map updated; do not replay T-380/T-382–T-386, T-334–T-339 or T-387 cases unchanged. Gate 10 remains PARTIAL because A4 is not approved/configured and A5 has residual combinations.
2. Gate 12 contract gaps B3/B8/B10 now have scoped candidate evidence; B2/B6/B7 reuse T-387. B1/B4/B5 remain blocked by approved source/schema; B9 remains open.
3. Proceed to P3 customer memory/state rollover with synthetic no-I/O cases, while reusing T-388, T-390 and T-391 evidence rather than rerunning them wholesale.
4. Later owner-run Gemini reconciliation controls physical column mappings and real-source R-278; do not guess those mappings.

Main `bale_crm 2` (`5JoiNHqrA5YFLnYS`) remained inactive/unpublished and unchanged by T-424/T-425. Product Indexer and all source/write/send paths were untouched.


## B9 update — generic locale-digit/exact-ID contract (2026-10-30)

- [T-429 spec 86](86_T429_GENERIC_EXACT_ID_NORMALIZATION_2026-10-30.md) adds a synthetic no-I/O exact ID contract: 15/15 cases, 83/83 assertions PASS, execution 3468.
- B9 normalization/near-match contract now has scoped evidence. This is not proof of provider query behavior or an actual extra-domain source. R-278 remains BLOCKED on approved real source/schema; B1/B4/B5 remain blocked and other open conditions are unchanged.
