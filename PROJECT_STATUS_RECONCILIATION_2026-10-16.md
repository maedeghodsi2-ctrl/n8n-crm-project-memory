## Blocker — T-380 post-T-379 regression preflight could not verify live n8n (2026-10-16)

- **T-380 status: NOT STARTED.** In this continuation, read-only n8n workflow reads/searches failed at the tool layer; no fresh live workflow readback was obtained. No n8n mutation, staging, execution, or publication command was issued here. Do not count T-380 as tested.
- **Authoritative last recorded baseline:** T-379 PASS, recorded in [the project status reconciliation](PROJECT_STATUS_RECONCILIATION_2026-10-16.md) and [the T-379 postpatch verification artifact](backups/bale_crm_2_t379_response_guard_promotion_postpatch_verification_2026-10-16.json). That record reports main `bale_crm 2` version `9e49c2d7-7c87-4f2d-8726-b66d0478cf9a`, inactive/unpublished, 72 nodes / 71 connection-source entries, Guard code length 85,063; isolated harness restored to original fixture + reduced Guard, inactive/unpublished, 23 nodes / 22 connection-source entries; Product Indexer unchanged. These are **previously verified values, not a fresh read during this check**.
- **T-380 hypothesis:** rerun the selected-service missing-Availability regression against the post-T-379 main Guard code, only inside the existing isolated synthetic harness. Synthetic product P1 has `Inventory=4`; selected service S1 has `Duration=25 دقیقه` but no `Availability`; unrelated service S2 has `Availability=موجود`. The expected answer preserves P1.Inventory and S1.Duration, does not borrow S2.Availability, marks exactly one canonical `service_availability` unresolved, excludes unsupported Availability from S1 evidence, stays `partial / review_required`, and includes no unsupported service availability claim.
- **Before T-380:** regain working read-only n8n access; inspect current main/harness/Product Indexer versions, activity, node/connection counts, exact fixture and Guard code, and recent execution history. Only proceed if the state matches the recorded baseline or fully reconcile the difference first. Then save a pretest snapshot, stage the exact main Guard in the harness, execute only the synthetic harness, inspect runData, restore exact original harness fixture + reduced Guard, and verify cleanup.
- **Hard boundaries:** keep `bale_crm 2` inactive/unpublished; do not run main or parent callers; no real messages/sender, HTTP/Qdrant/Sheets/CRM writes, `mode=index`, or Product Indexer draft publication. R-276 remains PARTIAL, R-278 remains BLOCKED; the 15/18 scoped evidence ratio remains the official Base-Phase count and is not production readiness.

# Project Status Reconciliation — 2026-10-16

## How to read this status

This is a reconciliation of the official Base-Phase acceptance ledger and the latest read-back-verified Guard work through T-379. The official baseline remains **15/18 goal groups (83.3%) with scoped positive evidence**, with three groups still PARTIAL. The test count is not the completion percentage: repeated regressions strengthen evidence for specific cases but do not close a goal unless that goal's full acceptance scope is met.

Authoritative baseline: [BASE_PHASE_ACCEPTANCE_CLOSEOUT.md](BASE_PHASE_ACCEPTANCE_CLOSEOUT.md). Roadmap tasks: [PROJECT_TASK_ROADMAP.md](PROJECT_TASK_ROADMAP.md). Latest promotion evidence: [T-379 postpatch verification](backups/bale_crm_2_t379_response_guard_promotion_postpatch_verification_2026-10-16.json).

## All 18 goal groups

| Goal | Required behavior | Status | Scope/remaining limit |
|---|---|---|---|
| AS-01 | Simple product answer from valid records | **PASS — scoped** | Representative catalog and query shapes; not exhaustive catalog coverage. |
| AS-02 | Simple service answer with required fields | **PASS — scoped** | Tested fields/schema only; no claim of real-time availability or booking. |
| AS-03 | Mixed-domain request covers all explicit parts | **PASS — with limitations** | Tested configured synthetic `workspace` and `course_session` combinations; not every domain/order permutation. |
| AS-04 | Exact filter/no-match explained without broadening | **PASS — scoped** | Representative exact filters and true no-match in Product/Service; other filter aliases remain bounded. |
| AS-05 | Retrieval error is not fabricated as empty/no-match | **PASS — scoped; caller coverage partial** | Isolated parser/error shapes pass; native transport exceptions and parent Execute Workflow caller path are not safely isolated. |
| AS-06 | Retain valid facts when another domain errors/empty/partial | **PASS — with limitations** | Representative mixed combinations pass; all domain permutations are not proven. |
| AS-07 | Clear short follow-up uses one known referent | **PASS — narrow** | Only sampled follow-up/history shapes. |
| AS-08 | Ambiguous follow-up asks instead of guessing | **PASS — narrow** | Additional ambiguity/history forms remain sampled. |
| AS-09 | Greeting-only message avoids unnecessary retrieval | **PASS — scoped** | Broad casual intents and actual delivery path not covered. |
| AS-10 | Currency, inventory, duration/availability, and unsupported capability boundaries | **PARTIAL** | Guard regressions T-372–T-379 improve per-record inventory claims, selected-service evidence, and missing-duration ledger handling. Broader combinations plus real booking/payment/scheduling remain unproven/out of scope. |
| AS-11 | Multipart coverage with low duplication | **PASS — representative cases** | Representative 2/4/6/8-part and truncated requests; not arbitrary unbounded request size. |
| AS-12 | Language/structure genericity without domain hardcoding | **PARTIAL** | No approved end-to-end additional-domain lookup/index adapter. |
| AS-13 | Reduce input tokens while preserving answer quality | **PASS — controlled comparison** | Fixed-input Writer comparison 4,419 → 3,830 prompt tokens (−13.3288%), both sides 10/10 scoped quality assertions; not a universal savings guarantee. |
| RB-A | Source/index record coverage and field parity | **PASS — historical snapshot-bounded** | 50 source rows vs 50 Qdrant points; IDs 2001–2050; 550 field comparisons; zero mismatches as of 2026-10-10. Freshness after that snapshot is unverified. |
| RB-B | Semantic retrieval without filters, top-3/top-10 correctness | **PASS — declared sample** | Selected targets hit top ranks; unfiltered precision/specificity can be low. No universal ranking claim. |
| RB-C | Exact structured filters and valid no-match | **PASS — scoped live matrix** | Representative Product/Service exact filters, ranges, and no-match; not exhaustive across every alias/domain. |
| RB-D | Config-driven relation rules and genericity | **PARTIAL** | Representative Product/Service paths pass, but no approved end-to-end extra-domain adapter. |
| RB-E | Context/token efficiency with output quality preserved | **PASS — controlled comparison** | Same fixed four-part request and identical pinned upstream outputs; Writer Context changed alone; 4,419 → 3,830 tokens, quality 10/10 on both sides. |

**Goal-group subtotal:** 15/18 have scoped positive evidence; AS-10, AS-12, and RB-D remain PARTIAL. This is an acceptance-evidence ratio, not production readiness.

## All 10 roadmap tasks R-274–R-283

| Task | Status | Evidence/remaining action |
|---|---|---|
| R-274 — Direct inventory answer | **PASS — scoped** | T-274 / Execution 2587 (10/10); Inventory=4 answered and attributed to the source row. New T-377/T-378 extend row-level Guard regressions but do not change the task's scoped status. |
| R-275 — Duration with missing availability | **PASS — scoped** | T-275 / Execution 2590 (13/13); selected Duration answered, missing selected Availability canonicalized as `service_availability`. |
| R-276 — Caller-level retrieval error/empty | **PARTIAL** | Child subflow parser cases pass, but parent `Execute Workflow` nodes cannot be safely mocked by the available harness; live child HTTP POST gateways make direct parent calls unsafe. Keep blocked from direct execution. |
| R-277 — Mixed-domain error/empty/partial permutations | **PASS — scoped** | T-277 / Executions 2602–2604, 35/35 across the declared synthetic combinations. |
| R-278 — Genericity on an additional configured domain | **BLOCKED** | Read-only inventory found no existing non-Product/Service adapter. Do not invent one or claim end-to-end coverage. |
| R-279 — Reduce Writer prompt/context tokens while preserving quality | **PASS — controlled** | Fixed-input comparison, 4,419 → 3,830 prompt tokens (−13.3288%); 10/10 quality assertions on both sides. |
| R-280 — Service source/index reconciliation | **PASS — historical snapshot-bounded** | 50 rows/points and 550 field comparisons with zero mismatches on the 2026-10-10 snapshot; freshness since snapshot is not asserted. |
| R-281 — Semantic retrieval baseline | **PASS — declared sample, specificity limits** | Sample target top-rank/top-10 checks pass; no-filter retrieval is not treated as universally precise. |
| R-282 — Structured filter/no-match matrix | **PASS — declared scope** | Representative live Product/Service filters and no-match pass; not every possible alias is covered. |
| R-283 — Evidence-based Base-Phase closeout | **PASS — documentation scope** | 18 goal groups mapped and current limitations recorded; no release authorization implied. |

Task subtotal remains **8 PASS, 1 PARTIAL (R-276), 1 BLOCKED (R-278)**.

## Latest Guard work, T-372–T-379

| Test | Verdict | Key finding |
|---|---|---|
| T-372 / Exec 2748 | **Diagnostic partial; not promotable** | Writer output used empty evidence field arrays; first candidate did not reconstruct covered source-backed fields and left duplicate generic Inventory unresolved. |
| T-373 / Exec 2749 | **Diagnostic fail; not promotable** | Row-field filter worked, but unrelated service S2 remained cited and caused a false missing-Availability unresolved item. |
| T-374 / Exec 2750 | **Diagnostic fail; not promotable** | Answer-level inventory sanitizer wrongly removed the known P1 Inventory=4 claim when P2 lacked Inventory. |
| T-375 / Exec 2751 | **Pass — negative control only** | Known P1 inventory preserved; P2 missing inventory not claimed. Candidate was not eligible alone because its positive control had not passed. |
| T-376 / Exec 2752 | **Candidate failure, not a main-workflow defect** | Double-escaped regex/sentence-splitting in the temporary candidate removed the whole positive-control answer. Corrected before T-377. |
| T-377 / Exec 2753 | **PASS 14/14** | Corrected negative case: P1 inventory=4 retained; P2 inventory missing/unresolved; selected S1 Availability retained; Duration canonicalized once; unrelated S2 excluded. |
| T-378 / Exec 2754 | **PASS 14/14** | Positive case: P1 Inventory=0 and P2 Inventory=7 both preserved; selected S1 Availability + Duration=30 minutes; unrelated S2 not cited; Guard passed. |
| T-379 | **PASS — promotion read-back** | Only the existing main `Response Guard` `jsCode` was changed from 78,092 to 85,063 characters, after T-377/T-378 passed. Main remains inactive/unpublished, graph remains 72 nodes/71 connection sources, no main execution was run. |

### Live workflow states after T-379

- Main `bale_crm 2` (`5JoiNHqrA5YFLnYS`): draft version `9e49c2d7-7c87-4f2d-8726-b66d0478cf9a`, inactive/unpublished, 72 nodes / 71 connection-source entries, existing `Response Guard` code length 85,063.
- Synthetic harness `pQKaLWyvJKUYJ0QJ`: clean fixture and clean Guard restored exactly; inactive/unpublished, 23 nodes / 22 connection-source entries.
- Product Indexer `HWl3w4iMas70Owsq`: draft `409272f2-39c5-4dca-a3a8-154cd040533f`, active version `38f32a65-5c5e-456c-b565-893d197fc7e6`; no change, and do not publish its divergent draft.

Evidence: [T-372 result](backups/bale_crm_2_t372_minimal_main_guard_delta_result_execution2748_2026-10-16.json), [T-373 result](backups/bale_crm_2_t373_current_main_guard_delta_result_execution2749_2026-10-16.json), [T-374 result](backups/bale_crm_2_t374_selected_row_evidence_result_execution2750_2026-10-16.json), [T-375 result](backups/bale_crm_2_t375_row_level_inventory_claim_result_execution2751_2026-10-16.json), [T-376 candidate failure](backups/bale_crm_2_t376_positive_control_prepatch_candidate_result_execution2752_2026-10-16.json), [T-377 PASS](backups/bale_crm_2_t377_corrected_regex_row_inventory_result_execution2753_2026-10-16.json), [T-378 PASS](backups/bale_crm_2_t378_corrected_candidate_positive_control_result_execution2754_2026-10-16.json), [T-379 postpatch verification](backups/bale_crm_2_t379_response_guard_promotion_postpatch_verification_2026-10-16.json).

## Remaining priorities and safety boundary

1. Continue Gate 10 regressions on the newly promoted Guard using only isolated synthetic data. Next: symmetric test where the selected service has Duration but lacks Availability, while an unrelated service has Availability; ensure the Guard neither borrows the unrelated field nor marks a valid selected field unresolved.
2. Keep R-276 PARTIAL: do not call parent callers until a supported safe mock/isolation route exists.
3. Keep R-278 BLOCKED: do not create or assume an adapter for a domain not actually configured.
4. Product Indexer active Persian/Arabic-Indic exact-ID filtering remains unresolved. Current draft differs from active in code/routing/PUT settings and remains unsafe to publish under the narrow code-preservation scope.
5. Keep main inactive/unpublished. No real messages, no sender route, no Sheets/CRM/Qdrant writes, no `mode=index`, and no main-workflow run. No production-readiness claim.
