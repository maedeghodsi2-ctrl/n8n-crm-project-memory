## Latest checkpoint — T-297–T-303 active Product Indexer verification (2026-10-16)

- **T-297 / Execution 2642 — PASS (active version, Product):** explicit `mode=search`, exact `Car="پژو 206"`, price 1,000,000–1,400,000; IDs 1001/1006/1005 returned within bounds; Qdrant upsert absent. A tool timeout was reconciled by searching and inspecting Execution 2642, without retry.
- **T-298 / Execution 2643 — PASS (expected rejection):** active version rejected whitespace-only query before HTTP.
- **T-299 / Execution 2644 — PASS (expected rejection):** active version rejected unsupported `policy_catalog` domain before HTTP.
- **T-300 / Execution 2645 — PASS (active version, Service):** exact car filter returned 10 services; Service_ID=2048 ranked #1; all returned cars matched Peugeot 206; Qdrant upsert absent.
- **T-301 / Execution 2646 — PASS:** active Product_ID exact filter returned Product_ID=1015 only; no upsert.
- **T-302 / Execution 2647 — PASS:** active Service_ID exact filter returned Service_ID=2048 only; no upsert.
- **T-303 / Execution 2648 — PASS (expected rejection):** active Loader rejected an invalid numeric filter before HTTP.
- **Release boundary:** Product Indexer draft `bd050675-c316-4084-aebf-480bf446ae15` and active `38f32a65-5c5e-456c-b565-893d197fc7e6` differ in four shared-node parameter sets, two draft-only validators, and connections. Draft changes `HTTP Qdrant1` PUT URL/body, so publishing it solely for a regex fix is not safe. The active loader defaults to `index` if mode/operation is missing; that route was not tested.
- Main `bale_crm 2` remains unchanged/inactive at `c01d0f3b-583b-4afd-86ba-aa779cdac66d`. No index/upsert, data writes, activation/publication or messages.

## Latest checkpoint — T-276 parent caller isolation audit (2026-10-16)

- **R-276 / T-276 remains PARTIAL; no supported safe parent-caller mock route was found.** The fresh main-workflow pin preparation places all four in-scope Product/Service `Execute Workflow` nodes under `nodesSkipped`, meaning they execute normally rather than being pinned. The declared `test_workflow` interface has no per-node override; the Execute Sub-workflow node schema has no mock-output parameter.
- **Why not execute:** Product Lookup and Service Lookup both contain live HTTP POST gateways (retry enabled). Running parent callers could invoke those child requests; CRM callers are separately out of scope and their child reads Google Sheets.
- **Existing harness is not a caller harness:** `TEMP T-086 Answer System Integration (synthetic)` has 23 nodes and zero Execute Workflow, HTTP Request, Google Sheets, Qdrant or sender nodes. Searches for caller/mock/T-276 found no matching existing harness.
- **Read-only safety:** main `bale_crm 2` / `5JoiNHqrA5YFLnYS` remains `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, inactive/unpublished, zero triggers, 72 nodes / 91 edges, both TEMP nodes disabled and Response Guard disconnected. No workflow execution or mutation occurred during this capability audit; no newer runs appeared after the preceding T-281/T-282 suite.
- **Evidence:** `backups/bale_crm_2_t276_parent_caller_mock_capability_audit_2026-10-16.json`. Earlier isolated Product/Service subworkflow probes (Executions 2596–2601, 13/13) remain parser-contract evidence, but do not prove parent-caller exception recovery.
- **Project status is unchanged:** 15/18 goal groups (83.3%) have scoped positive evidence; 3/18 remain PARTIAL (Answer System gates 10/12 and Retrieval D). Tasks: 8 PASS, 1 PARTIAL (R-276), 1 BLOCKED (R-278). This is not production readiness.


## Latest checkpoint — T-281 scoped semantic benchmark PASS; T-282 scoped live filter PASS (2026-10-15)

- **T-281 / R-281 — PASS for the declared baseline sample, with specificity limits.** Four live supplemental queries pass declared target-rank/coverage criteria: Execution 2616 Service_ID=2042 #1; 2625 Service_ID=2045 #1; 2626 Product_ID=1009 #1; 2627 expected product IDs 1013/1015 at #1/#2. Existing Product T-2168–T-2171 and Service T-2172/T-2174/T-2175 smoke queries remain included. Narrow unfiltered top-10 precision can be 0.1; related/other-vehicle items appear below the target. Universal ranking quality is not claimed.
- **T-282 / R-282 — PASS within the scoped live filter matrix.** Executions 2617–2624 verify Product brand, vehicle+category, numeric price range; Service vehicle, vehicle+category, vehicle+specification; plus genuine no-match in both collections. Price bounds returned 1001/1006/1005 and correctly excluded 1004 below minimum. Pinned builder/parser remains 52/52 (2606–2613).
- **Safety:** Every new run explicitly used `mode=search`; Qdrant search POST and Gemini embedding POST ran, but Qdrant PUT/upsert did not. No workflow definitions, Sheets, CRM or Qdrant records were written. Main workflow remains version `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, inactive/unpublished, 72 nodes / 91 connections, TEMP disabled and Response Guard disconnected.
- **Evidence:** `backups/bale_crm_2_t281_t282_live_search_suite_executions2616_2627_2026-10-15.json`. Overall 15/18 goal groups (83.3%) have scoped positive PASS evidence; 3/18 remain PARTIAL (Answer System gates 10/12 and Retrieval D). Tasks: 8 PASS, 1 PARTIAL (R-276), 1 BLOCKED (R-278). This is not production readiness.


# Base-Phase Acceptance Closeout — CRM Answer System and Retrieval

**Closeout date:** 2026-10-15 (amended after scoped T-281/T-282 live retrieval benchmark)  
**Scope:** Existing base-phase goals only. No new architecture and no release authorization.  
**Disposition:** **PASS (scoped evidence closeout)** — all 18 goal groups have explicit status, evidence and limitations. This is not production readiness.

## Executive decision

| Measure | Result |
|---|---:|
| Goal groups | 18 = 13 Answer System gates + Retrieval Baseline A–E |
| Groups with scoped positive PASS evidence | 15/18 (83.3%) |
| Groups still PARTIAL | 3/18 (16.7%) |
| Entire groups wholly BLOCKED or NOT_STARTED | 0 / 0 |
| Roadmap tasks R-274–R-283 | 8 PASS, 1 PARTIAL, 1 BLOCKED |
| Explicit deferred/out-of-scope items | Real CRM history DEFERRED; `technical_specs`, activation/publication, real delivery and unapproved writes OUT_OF_SCOPE |

**Counting rule:** A group counts as having scoped positive PASS evidence only if a named subset meets its declared acceptance conditions. PARTIAL groups remain in the denominator even if some assertions passed. Assertion totals, repeated executions and task count do not increase the 15/18 ratio. This is evidence coverage, not release readiness.

**Three PARTIAL groups:** Answer System gates 10 and 12; Retrieval Baseline D. Retrieval B passes the declared semantic target-rank/top-10 sample and Retrieval C passes the scoped live filter/no-match matrix. R-276 remains PARTIAL at parent-caller scope; R-278 is BLOCKED because no extra-domain adapter exists. R-281 and R-282 are PASS within their stated sample/matrix; no-filter specificity and universal filter/domain coverage are not claimed. R-279 / Gate 13 / Retrieval E is PASS on the controlled fixed-input pair.

## Goal-group ledger (18 groups)

| Goal ID | Acceptance goal | Status | Evidence | Residual gap / limit |
|---|---|---|---|---|
| AS-01 | Simple product answer from valid records | PASS (scoped) | T-114, T-128–T-131, T-141; source attribution and known-price controls | Representative products and query shapes; not exhaustive catalog coverage |
| AS-02 | Simple service answer with required fields | PASS (scoped) | T-094, T-107; T-275 / Execution 2590, 13/13, duration answered while selected availability remained unresolved | Tested fields/schema only; no proof of real-time availability or booking |
| AS-03 | Mixed-domain request covers all explicit parts | PASS (with limitations) | T-267 / Execution 2580; T-269 / 2582; T-277 / 2602–2604, 35/35 | Configured synthetic `workspace` and `course_session` only; not every domain/order permutation |
| AS-04 | Exact filter/no-match is explained without broadening | PASS (scoped) | T-083, T-116, T-257 / Execution 2569 (13/13); live no-match Product/Service executions 2624/2618 | True Qdrant no-match observed for sentinel exact filters in each collection; other filters remain sample-bounded |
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
| RB-B | Semantic retrieval without filters, top-3/top-10 correctness | PASS (declared sample) | Product T-2168–T-2171, Service T-2172/T-2174/T-2175, supplemental live executions 2616/2625/2626/2627 | Targets 2042/2045/1009 rank #1; broad Product targets 1013/1015 rank #1/#2. Full top-10 retained. No-filter precision can be low because related/other-vehicle records appear; universal ranking is not claimed. Audit `backups/bale_crm_2_t281_t282_live_search_suite_executions2616_2627_2026-10-15.json` |
| RB-C | Exact structured filters and valid no-match | PASS (scoped live baseline matrix) | Pinned T-282, Executions 2606–2613 (52/52) plus live executions 2617–2624 | Product brand, car+category, car+price range; Service car, car+category, car+specification; true no-match in both collections. No upsert executed. Not exhaustive for all aliases/domains. `backups/bale_crm_2_t281_t282_live_search_suite_executions2616_2627_2026-10-15.json` |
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
| R-276 — caller-level retrieval error/empty | PARTIAL | Six isolated Product/Service success/empty/error-shape cases total 13/13; read-only audit `backups/bale_crm_2_t276_parent_caller_mock_capability_audit_2026-10-16.json` confirms all four parent callers are in `nodesSkipped`, Execute Sub-workflow has no mock-output parameter, and the existing synthetic harness has no caller/I-O nodes. Parent callers/native transport exceptions remain untested |
| R-277 — mixed-domain error/empty/partial | PASS (scoped) | Executions 2602–2604, 35/35; distinctions preserved; post-cleanup parity passed |
| R-278 — extra-domain genericity | BLOCKED | No existing non-Product/Service adapter; `backups/bale_crm_2_t278_domain_adapter_inventory_2026-10-15.json`; no execution or workflow mutation |
| R-279 — context/token reduction | PASS (scoped controlled comparison) | Baseline Execution 2614 vs Candidate D Execution 2615; identical pinned inputs; promptTokens 4,419→3,830 (−13.3288%); quality 10/10 each and cleanup parity PASS |
| R-280 — Service source/index reconciliation | PASS (historical snapshot-bounded) | Execution 2102; 11/11, 550 comparisons, zero mismatches; 2026-10-10 snapshot |
| R-281 — broaden semantic ranking | PASS (declared sample, scope-limited) | Original four Product/three Service smoke queries plus supplemental live targets in executions 2616, 2625, 2626 and 2627 meet the declared top-3/target-top-10 criteria. Specificity remains limited without structured filters; no universal guarantee implied |
| R-282 — structured-filter matrix | PASS (scoped live matrix) | Executions 2606–2613: 52/52 pinned assertions; executions 2617–2624 prove live representative matching and no-match across Product/Service |
| R-283 — evidence-based acceptance closeout | PASS (documentation/evidence scope) | This file reconciles all 18 groups, nine principles, ten task states and explicit limits; no release authorization implied |

## Workflow safety and freshness record

Main workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS` remains at version `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, inactive/unpublished, zero triggers, 72 nodes / 91 connections, both TEMP nodes disabled, original routes restored and Response Guard disconnected. Live Product Indexer search executions 2616–2627 used explicit search-only bodies, with no workflow definition changes and no Qdrant upsert. Every run's `HTTP Qdrant1` write node has zero runData entries. Audit: `backups/bale_crm_2_t281_t282_live_search_suite_executions2616_2627_2026-10-15.json`. The T-279 post-cleanup graph remains the safety baseline.

## Explicitly deferred / outside the base phase

- **DEFERRED:** real-customer CRM-history resolution/follow-up until usable genuine history and authorized scope exist. Synthetic history is not commercial validation.
- **OUT_OF_SCOPE:** `technical_specs`; workflow activation/publication; real Bale delivery; live booking/payment/scheduling; unapproved Google Sheets, CRM or Qdrant writes.
- **Remain PARTIAL/BLOCKED:** AS-12/R-278 additional-domain adapter; AS-05/R-276 parent-caller/native transport error injection; Retrieval D's universal config-driven genericity gap. RB-B/R-281 passes for its declared sample with specificity limits, and RB-C/R-282 passes for the scoped live matrix.

## Readiness decision

The base phase now has **15/18 goal groups with scoped positive evidence** and **3/18 still PARTIAL**. Evidence reconciliation is complete for a scoped closeout, but the project is **not certified production-ready**. Broader semantic ranking, parent-caller isolation, extra-domain adapter scope and other untested variants remain open. Keep the main production workflow inactive and unpublished; no deployment or real-send decision is implied.
