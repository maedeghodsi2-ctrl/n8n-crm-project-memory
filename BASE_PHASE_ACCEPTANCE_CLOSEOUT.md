# Base-Phase Acceptance Closeout — CRM Answer System and Retrieval

**Closeout date:** 2026-10-15 (amended after controlled T-279 pair and T-280 snapshot revalidation)  
**Scope:** Existing base-phase goals only. No new architecture and no release authorization.  
**Disposition:** **PASS (scoped evidence closeout)** — all 18 goal groups have explicit status, evidence and limitations. This is not production readiness.

## Executive decision

| Measure | Result |
|---|---:|
| Goal groups | 18 = 13 Answer System gates + Retrieval Baseline A–E |
| Groups with scoped positive PASS evidence | 13/18 (72.2%) |
| Groups still PARTIAL | 5/18 (27.8%) |
| Entire groups wholly BLOCKED or NOT_STARTED | 0 / 0 |
| Roadmap tasks R-274–R-283 | 6 PASS, 3 PARTIAL, 1 BLOCKED |
| Explicit deferred/out-of-scope items | Real CRM history DEFERRED; `technical_specs`, activation/publication, real delivery and unapproved writes OUT_OF_SCOPE |

**Counting rule:** A group counts as having scoped positive PASS evidence only if a named subset meets its declared acceptance conditions. PARTIAL groups remain in the denominator even if some candidate-run assertions passed. Assertion totals, repeated executions and task count do not increase 13/18. This is evidence coverage, not release readiness.

**Five PARTIAL groups:** Answer System gates 10 and 12; Retrieval Baseline B, C and D. R-276 remains PARTIAL at parent-caller scope; R-278 is BLOCKED because no extra-domain adapter exists; R-281 is PARTIAL because no safe live Qdrant ranking route is available; and R-282 is PARTIAL because pinned responses prove builder/parser behaviour, not live matching. R-279 / Answer System gate 13 / Retrieval E is now PASS on the controlled fixed-input pair.

## Goal-group ledger (18 groups)

| Goal ID | Acceptance goal | Status | Evidence | Residual gap / limit |
|---|---|---|---|---|
| AS-01 | Simple product answer from valid records | PASS (scoped) | T-114, T-128–T-131, T-141; source attribution and known-price controls | Representative products and query shapes; not exhaustive catalog coverage |
| AS-02 | Simple service answer with required fields | PASS (scoped) | T-094, T-107; T-275 / Execution 2590, 13/13, duration answered while selected availability remained unresolved | Tested fields/schema only; no proof of real-time availability or booking |
| AS-03 | Mixed-domain request covers all explicit parts | PASS (with limitations) | T-267 / Execution 2580; T-269 / 2582; T-277 / 2602–2604, 35/35 | Configured synthetic `workspace` and `course_session` only; not every domain/order permutation |
| AS-04 | Exact filter/no-match is explained without broadening | PASS (scoped) | T-083, T-116, T-257 / Execution 2569 (13/13); T-282-E1 / 2612 pinned empty result | Live Qdrant exact-match/no-match not proven by pinned responses; other filters remain sampled |
| AS-05 | Retrieval error must not become fabricated data or valid-empty/no-match | PASS (scoped; caller coverage PARTIAL) | T-084, T-117 / 2396, T-258 / 2570, T-259 / 2572 (15/15), T-277; T-276 isolated subflows total 13/13 | Native transport exceptions and parent Execute Workflow caller paths not safely injected; see R-276 |
| AS-06 | Retain valid facts when another domain is error/empty/partial | PASS (with limitations) | T-096 / 2359, T-127, T-269 / 2582, T-277 / 2602–2604 (35/35) | Tested permutations limited to configured domains/combinations |
| AS-07 | Clear short follow-up uses one known referent | PASS (narrow) | T-080 and T-097 | Only narrow reference/history shapes are established |
| AS-08 | Ambiguous follow-up clarifies instead of guessing | PASS (narrow) | T-098; T-113 / Execution 2388 | Additional ambiguity/history patterns remain sampled |
| AS-09 | Greeting-only answer avoids unnecessary retrieval | PASS (scoped) | T-262 / Execution 2575 (14/14); T-263 / 2576 (10/10) positive control | Broader casual intents and actual message delivery not covered |
| AS-10 | Currency, inventory, duration/availability and unsupported capability claims | PARTIAL | T-266 / 2579 (16/16); T-273 / 2586 (15/15); T-274 / 2587 (10/10); T-275 / 2590 (13/13) | Tested subcases pass; broader combinations and real booking/payment/scheduling remain unproven/out of scope |
| AS-11 | Multipart coverage with low duplication | PASS (scoped; representative cases) | T-264 / 2577 (15/15, 2 parts), T-267 / 2580 (20/20, 4), T-270 / 2583 (20/20, 6), T-271 / 2584 (21/21, 8), T-272 / 2585 (16/16 truncated fixture) | Representative requests only, not arbitrary unbounded request size |
| AS-12 | Language/structure genericity without hardcoding | PARTIAL | T-101, T-104, T-123, T-202–T-205; T-256 / 2568 synthetic terminal relation mapping; T-264 / 2577 (15/15); T-282 filters | End-to-end additional-domain lookup/index is BLOCKED: no existing non-Product/Service adapter |
| AS-13 | Reduce input tokens while preserving answer quality | PASS (controlled fixed-input comparison) | T-279 baseline Execution 2614 vs Candidate D Execution 2615: provider promptTokens 4,419→3,830 (−589; −13.3288%); identical pinned upstream planning/strategy outputs; only Writer Context code differed; 10/10 quality assertions on each side | Four-part answer, source IDs/fields, units, complete status and Guard passed preserved. Raw evidence: `backups/bale_crm_2_t279_controlled_baseline_execution2614_precleanup_2026-10-15.json` and `backups/bale_crm_2_t279_controlled_candidateD_execution2615_precleanup_2026-10-15.json`; audit `backups/bale_crm_2_t279_t280_revalidation_2026-10-15.json` |
| RB-A | Source/index record coverage and field parity | PASS (historical snapshot-bounded) | T-280 / historical Execution 2102; 50 Sheet rows and 50 Qdrant points; unique IDs 2001–2050; 11 fields × 50 = 550 comparisons, zero mismatches, 11/11 | Snapshot is 2026-10-10; freshness since then unverified |
| RB-B | Semantic retrieval without filters, top-3/top-10 correctness | PARTIAL | Existing four Product and three Service smoke queries T-2168–T-2175 | Broader rank benchmark not run: no safe read-only Qdrant route; T-281 audit records this boundary |
| RB-C | Exact structured filters and valid no-match | PARTIAL | T-282-P1/P2/P3, S1/S2/S3, E1, N1; Executions 2606–2613; 52/52, every HTTP node pinned | Filter construction and parsing only; live Qdrant matching/no-match unverified |
| RB-D | Config-driven relation rules and genericity | PARTIAL | T-249–T-256; configured Product/Service T-282 filters | Representative configured paths pass; no end-to-end extra-domain adapter |
| RB-E | Context/token efficiency with output quality preserved | PASS (controlled fixed-input comparison) | T-279 Executions 2614/2615: identical pinned upstream outputs, only Writer Context code changed; actual provider promptTokens 4,419→3,830 (−13.3288%), answer quality 10/10 each and cleanup parity PASS | Fixed four-part synthetic request only; not a universal savings guarantee. Audit `backups/bale_crm_2_t279_t280_revalidation_2026-10-15.json` |

## Nine success principles (cross-cutting contract)

The nine principles in `ANSWER_SYSTEM_DESIGN.md` §1 are not added to the 18-group denominator.

| Principle | Status | Evidence and limitation |
|---|---|---|
| 1. Cover every explicit part or disclose what remains unanswered | PASS (scoped) | T-267, T-270–T-272 and T-277 demonstrate 2/4/6/8-part and mixed-completeness cases; not unbounded message lengths |
| 2. Use only supported source facts; invent no values or capabilities | PASS (scoped) | T-266, T-273–T-275 test capability, currency, inventory and missing-field boundaries; commercial data is synthetic |
| 3. Distinguish success, valid-empty, error, missing-result, partial and not-requested | PASS on tested paths | T-259, T-269 and T-277 distinguish error/empty/partial; native transport and parent-caller coverage remains partial |
| 4. Combine domains without cross-attributing facts | PASS (scoped) | T-267 / 2580 and T-277 / 2602–2604 preserve source IDs/fields while another domain fails |
| 5. Resolve clear referents and clarify genuine ambiguity | PASS (narrow) | T-097/T-098 and T-113 / 2388; more history/referent variants remain sampled |
| 6. Match customer language and configured response style | PASS (scoped) | T-101/T-104/T-123 and T-267/T-277; style breadth is not exhaustive |
| 7. Keep important claims traceable to domain, record and field | PASS (scoped) | T-267, T-275 and T-279 inspect record IDs and source-field attribution |
| 8. Give each model only sufficient context, without removing context needed for accuracy | PASS for Writer fixed case; PARTIAL across all agents | T-279 controlled pair establishes 13.3288% Writer input-token reduction with all four parts preserved; it does not prove optimal context sizing for every other model node or request shape |
| 9. Keep workflows reversible/inactive until separately authorized | PASS (fresh post-cleanup read reverified) | After controlled Executions 2614/2615, the final read confirmed main workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS` at version `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, inactive/unpublished with zero triggers, 72 nodes / 91 connections, both TEMP disabled and Response Guard disconnected. Every node definition and canonicalized connection matches the controlled pretest graph. No additional mutation or execution occurred during the final post-cleanup verification. |

## Roadmap task disposition (R-274–R-283)

| Task | Final status | Evidence / rationale |
|---|---|---|
| R-274 — direct inventory answer | PASS (scoped) | T-274 / Execution 2587, 10/10; Inventory=4 answered from `SYNTH-PROD-A3.Inventory`; cleanup snapshot parity |
| R-275 — duration with missing availability | PASS (scoped) | T-275 / Execution 2590, 13/13; 6601.Duration answered; missing Availability remains canonical `service_availability`; cleanup verified with intended Guard code correction retained |
| R-276 — caller-level retrieval error/empty | PARTIAL | Six isolated Product/Service success/empty/error-shape cases total 13/13; parent callers and native transport exceptions are not safe to invoke with current pinning constraints |
| R-277 — mixed-domain error/empty/partial | PASS (scoped) | Executions 2602–2604, 35/35; distinctions preserved; post-cleanup parity passed |
| R-278 — extra-domain genericity | BLOCKED | No existing non-Product/Service adapter; `backups/bale_crm_2_t278_domain_adapter_inventory_2026-10-15.json`; no execution or workflow mutation |
| R-279 — context/token reduction | PASS (scoped controlled comparison) | Baseline Execution 2614 vs Candidate D Execution 2615; identical pinned inputs; promptTokens 4,419→3,830 (−13.3288%); quality 10/10 each and cleanup parity PASS |
| R-280 — Service source/index reconciliation | PASS (historical snapshot-bounded) | Execution 2102; 11/11, 550 comparisons, zero mismatches; 2026-10-10 snapshot |
| R-281 — broaden semantic ranking | PARTIAL | No safe direct Qdrant read route; do not replay accepted smoke queries or unpin HTTP |
| R-282 — structured-filter matrix | PARTIAL | Executions 2606–2613, 52/52 pinned builder/parser assertions; live Qdrant matching not established |
| R-283 — evidence-based acceptance closeout | PASS (documentation/evidence scope) | This file reconciles all 18 groups, nine principles, ten task states and explicit limits; no release authorization implied |

## Workflow safety and freshness record

Fresh live `get_workflow_details` revalidation confirms main workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS` at version `559539c0-c563-432d-8aca-3a7d1e2afb6d`, updated `2026-10-15T13:00:10.602Z`, inactive/unpublished, zero triggers, 72 nodes / 91 connections, both TEMP nodes disabled, original routes restored and Response Guard disconnected. Live node definitions and connections exactly match the T-279 post-cleanup snapshot. Product Indexer `HWl3w4iMas70Owsq` was inspected only; no HTTP node was run. No workflow modification or new execution occurred during this revalidation. Audit: `backups/bale_crm_2_t279_t280_revalidation_2026-10-15.json`.

## Explicitly deferred / outside the base phase

- **DEFERRED:** real-customer CRM-history resolution/follow-up until usable genuine history and authorized scope exist. Synthetic history is not commercial validation.
- **OUT_OF_SCOPE:** `technical_specs`; workflow activation/publication; real Bale delivery; live booking/payment/scheduling; unapproved Google Sheets, CRM or Qdrant writes.
- **Remain PARTIAL/BLOCKED:** RB-B/R-281 broader ranking; RB-C/R-282 live filter semantics; AS-12/R-278 additional-domain adapter; AS-05/R-276 parent-caller/native transport error injection.

## Readiness decision

The base phase has **13/18 goal groups with scoped positive evidence** and **5/18 still PARTIAL**. Evidence reconciliation is complete for a scoped closeout, but the project is **not certified production-ready**. The remaining items depend on safe read-only invocation capability or future authorized source/adapter scope—not repeating accepted pinned/synthetic tests. Keep the main production workflow inactive and unpublished; no deployment or real-send decision is implied.
