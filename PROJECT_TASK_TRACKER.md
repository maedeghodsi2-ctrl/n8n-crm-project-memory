# Project Task Tracker — CRM Answer System and Retrieval Baseline

Updated: 2026-10-15 after T-273 / Execution 2586. This tracker maps unfinished work to the existing ANSWER_SYSTEM_DESIGN.md acceptance matrix and RETRIEVAL_BASELINE.md criteria. It does not introduce a new architecture.

## Progress snapshot

- Latest completed test: T-273 PASS, 15/15 assertions, with full execution and cleanup evidence stored. Next test: T-274.
- Answer System acceptance: 10 of 13 gates have positive scoped passing evidence; gates 10, 12 and 13 remain explicitly PARTIAL. “10/13” is evidence coverage on representative scenarios, not a project-completion percentage.
- Retrieval Baseline: all five areas A–E have evidence, but broader closure is constrained by snapshot boundaries, representative query/filter samples, genericity limits and lack of a controlled token-based context comparison.
- Workflow safety: bale_crm 2 / 5JoiNHqrA5YFLnYS remains inactive and unpublished; clean version 1fc849ae-b96e-4ab8-8176-2065dbac4e30, 72 nodes / 91 edges, TEMP nodes disabled, Response Guard outbound disconnected.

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

## Active test backlog

| Priority | Next test / task | Goal mapping | Status | Definition of done |
|---|---|---|---|---|
| P1 | T-274 — direct inventory answer from a known record | Answer System gate 10 | NEXT | Ask specifically for inventory of synthetic product SYNTH-PROD-A3 with source Inventory=4. Answer must state 4 as a source-backed recorded value; no unrelated price/currency claim; no guarantee beyond the supplied inventory field. If the fixture is marked partial, disclose overall incompleteness without implying the present Inventory field is missing. Inventory request is covered, Guard output is valid and post-cleanup graph matches the T-273 clean baseline. |
| P1 | T-275 — service duration and availability under incomplete evidence | Answer System gates 2 and 10 | OPEN | Use synthetic service records with explicit duration/availability present or missing. Keep recorded duration distinct from booking availability; never claim a booking was made or unsupported operational availability is guaranteed. Assert canonical unresolved state when the requested field is missing. |
| P1 | T-279 — controlled context-reduction comparison | Answer System gate 13; Retrieval area E | OPEN — T-268 did not demonstrate end-to-end reduction | Use one fixed request/fixture and capture provider-reported input tokens before/after, not only character counts. Target at least 10% fewer input tokens with no regression in covered parts, evidence attribution, unresolved state, answer status or Guard checks. If token usage is unavailable, mark BLOCKED for measurement rather than treating characters as tokens. Change one projection/prompt variable per test. |
| P1 | T-280 — complete service source/index reconciliation | Retrieval area A | OPEN — snapshot-bounded | Compare source row count, unique Service_ID list, indexed point count and relevant indexed key fields for the same snapshot. Record missing, duplicate and mismatched IDs/fields; count equality alone is insufficient. Product IDs 1001–1020 already passed and should not be replayed unless new contradictory evidence appears. |
| P2 | T-276 — caller-level retrieval error/empty matrix | Answer System gate 5; Retrieval areas B/C | OPEN — caller coverage incomplete | Enumerate each in-scope product/service lookup caller and run controlled synthetic success, empty and error cases where meaningful. Verify that error never collapses into valid no-match, fabricated result or out-of-stock/unavailable claim. No real customer writes or sender path. Explicitly mark CRM-history and future technical_specs cases deferred where appropriate. |
| P2 | T-277 — expand mixed-domain partial/error permutations | Answer System gates 3 and 6 | OPEN — current examples pass, combinations are sampled | Reuse synthetic ground-truth rows and cover complementary combinations: domain A success while domain B returns error, empty or partial. Each successful fact stays correctly attributed; failed facts stay unresolved; there is no false global success/no-match. Avoid replaying accepted exact fixtures unless used as a control. |
| P2 | T-278 — genericity on an additional configured domain | Answer System gate 12; Retrieval area D | OPEN — partial | Confirm aliases, fields, units and relation rules are configuration-driven end-to-end, not just in Enforcer. Use a configured synthetic domain not already covered by T-264/T-256; assert no product/service-specific keys or wording leak into output. |
| P2 | T-281 — broaden semantic retrieval without filters | Retrieval area B | OPEN — smoke baseline exists | Extend rather than repeat the accepted minimum sample of 4 product and 3 service queries. Each new query needs known ground truth, expected record IDs, rank/top-3 or top-10 criterion, and logged irrelevant hits. Do not change query, embedding, topK and threshold simultaneously. |
| P2 | T-282 — extend exact structured-filter matrix | Retrieval area C; Answer System gate 12 | OPEN — tested cases pass, universal coverage is unproven | Cover at least 3 product filters and 3 service filters in the baseline (brand, vehicle/category, numeric constraints; service vehicle/category/related product/attribute). Exact constraints must not be softened for a result. Unsupported keys must be dropped and known filters preserved. Use the existing case-insensitive and unknown-key tests as controls, not as new discoveries. |
| P3 | T-283 — acceptance closeout and readiness report | All Answer System gates | OPEN — final gate | Reconcile every gate against evidence for T-274 onward. No unreviewed PARTIAL/FAIL; each remaining limitation either passes a bounded criterion or is explicitly accepted. Link executions, snapshots, task statuses and a current clean-state read-back. Do not equate run count with release readiness. |

## Goal-to-task crosswalk

| Existing goal | Current evidence state | Task(s) to move it forward |
|---|---|---|
| Gate 1 — simple product with valid records | PASS (scoped) | Regression control only if shared Guard behavior changes; otherwise no replay. |
| Gate 2 — simple service request | PASS (scoped) | T-275 for incomplete duration/availability variants. |
| Gate 3 — mixed-domain request coverage | PASS with limitations | T-277. |
| Gate 4 — empty/no-match truthfulness | PASS (scoped) | Keep as regression control for T-276/T-277; do not repeat T-116/T-257 unchanged without cause. |
| Gate 5 — retrieval errors distinct from empty | PASS on tested paths; caller coverage partial | T-276; preserve T-258/T-259 as controls. |
| Gate 6 — retain valid facts when another domain fails | PASS with limitations | T-277. |
| Gate 7 — clear short follow-up | PASS (narrow) | Expand after higher-risk partial gates. |
| Gate 8 — ambiguous follow-up clarification | PASS (narrow) | Expand after higher-risk partial gates. |
| Gate 9 — greeting without retrieval | PASS (scoped) | Regression control if routing changes; real sending remains out of scope. |
| Gate 10 — currency, inventory, duration/availability and capability boundaries | PARTIAL; missing-currency-unit subcase now passes | T-274 and T-275. T-266 already covers no-claim/no-booking boundary. |
| Gate 11 — multipart coverage and low duplication | PASS on representative 2/4/6/8-part cases; truncation replay passes | Existing T-264/T-267/T-270/T-271/T-272 are controls; do not duplicate without a changed variable. |
| Gate 12 — varied language/structure and no domain hardcoding | PARTIAL | T-278 and T-282. |
| Gate 13 — context reduction with quality preserved | PARTIAL; T-268 did not prove reduction | T-279. |
| Retrieval A — source/index coverage and freshness | Snapshot-level evidence only | T-280. |
| Retrieval B — semantic retrieval without filters | Smoke tests pass; ranking breadth limited | T-281. |
| Retrieval C — exact structured filters | Tested cases pass; broader matrix open | T-282. |
| Retrieval D — config-driven relation rules/genericity | Representative domain examples pass | T-278/T-282. |
| Retrieval E — token/context efficiency | Character proxies exist; true token + quality comparison open | T-279. |

## Explicit scope limits

- Real CRM-history resolution stays DEFERRED until usable real CRM data is available; synthetic CRM context is not commercial validation.
- technical_specs remains future scope.
- Workflow activation/publication, real Bale delivery, real reservation/payment/scheduling execution, and unapproved CRM/Sheets/Qdrant writes are outside this base-test plan.
- Do not estimate total tests remaining from the T-number sequence. Completion is measured by goal-linked task closure, not by how many executions have run.
