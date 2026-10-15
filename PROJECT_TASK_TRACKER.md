# Project Task Tracker — CRM Answer System and Retrieval Baseline

Updated: 2026-10-15 after T-277 / Executions 2602–2604; T-279/T-280 evidence retained. This tracker maps unfinished work to the existing ANSWER_SYSTEM_DESIGN.md acceptance matrix and RETRIEVAL_BASELINE.md criteria. It does not introduce a new architecture.

## Progress snapshot

- Latest Answer System test: T-277 PASS, 35/35 across existing Executions 2602–2604; cleanup parity passed. T-278 adapter audit is BLOCKED (T-256 proves terminal Enforcer mapping only; no non-Product/Service adapter exists). T-279 remains scoped PASS and T-280 historical snapshot PASS. Next task: T-282. T-276 remains PARTIAL because safe parent-caller tests are blocked by possible HTTP gateway execution.
- Answer System acceptance: 11 of 13 gates now have positive scoped passing evidence; gates 10 and 12 remain PARTIAL. Gate 13 passed the controlled T-279 comparison on a fixed four-part request; this is not universal performance coverage. “10/13” is evidence coverage on representative scenarios, not a project-completion percentage.
- Retrieval Baseline: all five areas A–E have evidence; A is snapshot-bounded and B/C/D remain partial for breadth, while E now passes a fixed provider-token comparison under T-279. Broader source/index and semantic/query coverage limitations remain.
- Workflow safety: `bale_crm 2` / `5JoiNHqrA5YFLnYS` remains inactive/unpublished at version `600eb1c8-c4db-4d9b-903e-a69a08ca1226`, 72 nodes / 91 edges, zero triggers, TEMP nodes disabled, original test/Knowledge Builder routes restored, Response Guard disconnected. Current graph exactly matches T-279 post-cleanup snapshot; T-275 Guard fix and T-279 Writer-context projection are intentional retained code changes.

## Status rules

- DONE (scoped): the named behavior passed with input, actual output, Test/Execution IDs and cleanup evidence. It does not prove every variant.
- NEXT: the next approved test; start from a fresh live snapshot.
- OPEN: known gap or planned acceptance expansion.
- BLOCKED / DEFERRED: cannot be completed in the current base phase without missing real data or explicit authorization.
- A task closes only when its behavioral assertions pass and post-cleanup node/connection parity is verified. A successful n8n execution alone is not enough.

## Completed checkpoint

| Work item | Goal mapping | Status | Evidence |
|---|---|---|---|
| T-273: missing currency unit under partial retrieval | Answer System gate 10 | DONE (scoped, 15/15) | Execution 2586; Price=89000 preserved, no unit invented, explicit missing-unit disclosure, price remains covered, price_currency_unit unresolved, answer partial / Guard review_required. Post-cleanup exact parity. Four backups/bale_crm_2_t273_* snapshots. |
| T-274: direct inventory answer under partial retrieval | Answer System gate 10 | DONE (scoped, 10/10) | Execution 2587; recorded Inventory=4 answered and covered, evidence SYNTH-PROD-A3.Inventory, no unrelated price/currency or real-time availability claim, partial disclosure preserved. Four backups/bale_crm_2_t274_* snapshots; exact post-cleanup parity. |
| T-275: selected service duration plus missing availability | Answer System gates 2 and 10 | DONE (scoped, final 13/13; Execution 2590) | Duration=25 دقیقه answered from Service_ID 6601; selected Availability absent while unrelated 6602 had Availability=موجود; partial/review_required; canonical unresolved `service_availability` exactly once. Executions 2588/2589 retained as PARTIAL diagnostics; Execution 2590 confirms final Guard normalization. Ten `backups/bale_crm_2_t275_*` artifacts; cleanup verified. |
| T-279: controlled context reduction with quality preserved | Answer System gate 13; Retrieval area E | DONE (scoped, 9/9; Candidate D Execution 2595) | Provider-reported Writer prompt tokens 4,382→3,830 (−12.60%, 552 tokens); writer-context JSON 10,194→7,702 chars; all four T-267 values/units/evidence preserved, answer complete, Guard passed. Candidates A–C did not meet threshold and remain diagnostic evidence. Ten `backups/bale_crm_2_t279_*` snapshots; cleanup exact. |
| T-280: paired Service source/index reconciliation | Retrieval Baseline area A | DONE (scoped historical snapshot, 11/11; Execution 2102) | 50 Sheet rows and 50 Qdrant service points; exact unique Service_ID set 2001–2050; no missing/extra/duplicates or point-vs-payload mismatch; 11 fields × 50 = 550 checks, 0 mismatches. Full paired raw data/ledger saved in `backups/bale_crm_2_t280_service_source_index_audit_execution2102_2026-10-15.json`. Snapshot is 2026-10-10, not a 2026-10-15 freshness claim. |
| T-277: mixed-domain partial/error/empty permutations | Answer System gates 3 and 6 | DONE (scoped, 35/35 across Executions 2602–2604) | Workspace error + course success (12/12); valid-empty + success (11/11); partial/truncated + success (12/12). Successful course facts and attribution preserved; no error-to-empty collapse; partial case disclosed incompleteness; cleanup restored exact 72-node/91-edge baseline. Evidence in `backups/bale_crm_2_t277_*`. |

## Active test backlog

| Priority | Next test / task | Goal mapping | Status | Definition of done |
|---|---|---|---|---|




| P1 | T-276 — caller-level retrieval error/empty matrix | Answer System gate 5; Retrieval areas B/C | PARTIAL — parent callers BLOCKED by live HTTP side-effect risk | Six isolated Product/Service cases pass 13/13, but parent Execute Workflow callers would execute normally and may call configured HTTP gateways. Do not run without supported mock/pin isolation; native transport exceptions remain untested. |
| P1 | T-278 — configuration-driven genericity on an additional configured domain | Answer System gate 12; Retrieval area D | BLOCKED — no existing extra-domain adapter | T-256 / Execution 2568 proves only synthetic terminal Enforcer mapping (`POLICY_CATALOG_NAME`→`Name=Policy Z1`). Read-only audit `backups/bale_crm_2_t278_domain_adapter_inventory_2026-10-15.json` found no non-Product/Service adapter; Product Indexer supports product/service only. End-to-end T-278 would require new adapter/architecture, outside scope. |
| P1 | T-282 — expand exact structured-filter matrix | Retrieval Baseline C; Answer System gate 12; success principles 2 and 4 | NEXT | Test existing Product Indexer query-filter construction in test mode with every HTTP node pinned. Assert 3 Product + 3 Service filter mappings, a valid empty result, and unsupported-domain fail-closed behavior. No real HTTP/Qdrant request; pinned tests prove builder/parser contracts, not live matching. |

| P2 | T-278 — genericity on an additional configured domain | Answer System gate 12; Retrieval area D | OPEN — partial | Confirm aliases, fields, units and relation rules are configuration-driven end-to-end, not just in Enforcer. Use a configured synthetic domain not already covered by T-264/T-256; assert no product/service-specific keys or wording leak into output. |
| P2 | T-281 — broaden semantic retrieval without filters | Retrieval area B | OPEN — smoke baseline exists | Extend rather than repeat the accepted minimum sample of 4 product and 3 service queries. Each new query needs known ground truth, expected record IDs, rank/top-3 or top-10 criterion, and logged irrelevant hits. Do not change query, embedding, topK and threshold simultaneously. |
| P2 | T-282 — extend exact structured-filter matrix | Retrieval area C; Answer System gate 12 | OPEN — tested cases pass, universal coverage is unproven | Cover at least 3 product filters and 3 service filters in the baseline (brand, vehicle/category, numeric constraints; service vehicle/category/related product/attribute). Exact constraints must not be softened for a result. Unsupported keys must be dropped and known filters preserved. Use the existing case-insensitive and unknown-key tests as controls, not as new discoveries. |
| P3 | T-283 — acceptance closeout and readiness report | All Answer System gates | OPEN — final gate | Reconcile every gate against evidence for T-275 onward. No unreviewed PARTIAL/FAIL; each remaining limitation either passes a bounded criterion or is explicitly accepted. Link executions, snapshots, task statuses and a current clean-state read-back. Do not equate run count with release readiness. |

## Goal-to-task crosswalk

| Existing goal | Current evidence state | Task(s) to move it forward |
|---|---|---|
| Gate 1 — simple product with valid records | PASS (scoped) | Regression control only if shared Guard behavior changes; otherwise no replay. |
| Gate 2 — simple service request | PASS (scoped) | T-107 and T-275 cover duration-present and selected missing-availability interaction; broader schema combinations remain sample-bounded. |
| Gate 3 — mixed-domain request coverage | PASS with limitations | T-269 and T-277 (35/35 across reverse error/empty/partial permutations); bounded to workspace/course_session. |
| Gate 4 — empty/no-match truthfulness | PASS (scoped) | Keep as regression control for T-276/T-277; do not repeat T-116/T-257 unchanged without cause. |
| Gate 5 — retrieval errors distinct from empty | PASS on tested paths; caller coverage partial | T-276; preserve T-258/T-259 as controls. |
| Gate 6 — retain valid facts when another domain fails | PASS with limitations | T-269 plus T-277 workspace error/empty/partial with course_session success; broader domains remain sampled. |
| Gate 7 — clear short follow-up | PASS (narrow) | Expand after higher-risk partial gates. |
| Gate 8 — ambiguous follow-up clarification | PASS (narrow) | Expand after higher-risk partial gates. |
| Gate 9 — greeting without retrieval | PASS (scoped) | Regression control if routing changes; real sending remains out of scope. |
| Gate 10 — currency, inventory, duration/availability and capability boundaries | PARTIAL; currency-unit, direct-inventory, and tested service-field branches pass | T-275 confirms a mixed duration-present/availability-missing request and canonical unresolved state; T-266 covers the no-claim/no-booking boundary. Broader variants remain sample-bounded. |
| Gate 11 — multipart coverage and low duplication | PASS on representative 2/4/6/8-part cases; truncation replay passes | Existing T-264/T-267/T-270/T-271/T-272 are controls; do not duplicate without a changed variable. |
| Gate 12 — varied language/structure and no domain hardcoding | PARTIAL; `policy_catalog` terminal Enforcer behavior is scoped PASS, extra-domain end-to-end adapter BLOCKED | T-278 audit artifact; T-282 may add scoped Product/Service filter evidence but does not close the extra-domain adapter gap. |
| Gate 13 — context reduction with quality preserved | PASS (scoped fixed four-part comparison) | T-279 Candidate D / Execution 2595: 4,382→3,830 provider prompt tokens, −12.60%; future prompts remain sample-bounded. |
| Retrieval A — source/index coverage and freshness | PASS at a bounded historical snapshot (2026-10-10); freshness after that window unverified | T-280 paired audit and raw comparison artifact; do not repeat unless a newer paired snapshot is required. |
| Retrieval B — semantic retrieval without filters | Smoke tests pass; ranking breadth limited | T-281. |
| Retrieval C — exact structured filters | Tested cases pass; broader matrix open | T-282. |
| Retrieval D — config-driven relation rules/genericity | Representative domain examples pass | T-278/T-282. |
| Retrieval E — token/context efficiency | PASS (scoped fixed provider-token comparison) | T-279 Candidate D / Execution 2595 meets the ≥10% threshold and preserves output quality; generalization beyond the fixed fixture is not claimed. |

## Explicit scope limits

- Real CRM-history resolution stays DEFERRED until usable real CRM data is available; synthetic CRM context is not commercial validation.
- technical_specs remains future scope.
- Workflow activation/publication, real Bale delivery, real reservation/payment/scheduling execution, and unapproved CRM/Sheets/Qdrant writes are outside this base-test plan.
- Do not estimate total tests remaining from the T-number sequence. Completion is measured by goal-linked task closure, not by how many executions have run.
