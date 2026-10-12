# NEXT ACTION — complete Answer System validation; defer sending and Sheets


## Latest checkpoint — T-128 through T-130; per-product/per-attribute coverage and Guard normalization (2026-10-12)

- **Live workflow after T-130 cleanup:** `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `e83c2b9b-4a06-49cf-82dc-91e40dbd3b91`, updatedAt `2026-10-12T14:34:28.529Z`, 71 nodes, `active=false`, `activeVersionId=null`, `triggerCount=0`. TEMP Caller nodes disabled; original input code and route to `Identify Business` restored; `Response Guard` disconnected. T-119/T-120/T-122/T-123/T-124 fixes, T-127 CRM prompt rule, and T-129/T-130 item-specific unresolved preservation remain present.
- **T-128 / Execution 2409 — PASS WITH LIMITATION.** Two named products, one with `Price=89000`, one with `Price=null`, required retrieval partial. Price attribution/no fabrication passed; Guard duplicated the item-specific missing-price request with generic `product_price`. T-129 addressed this.
- **T-129 / Execution 2410 — PASS, 11/11 targeted checks.** Response Guard's partial-product-price branch now suppresses generic `product_price` only when each missing-price row is already represented by a specific unresolved request matching product name/ID. Known price stayed with the correct product; missing price stayed item-specific; partial status and Guard review were preserved.
- **T-130 baseline / Execution 2411 — PASS WITH LIMITATION.** Asked price and inventory for two products with complementary missing fields: notebook `Price=89000, Inventory=null`; pen `Price=null, Inventory=12`. The answer correctly attributed known values and did not invent missing values, but Guard appended generic `product_availability` beside the specific notebook-inventory unresolved request.
- **T-130 after targeted Guard fix / Execution 2412 — PASS, 13/13 targeted checks.** Only the partial-product-availability canonicalization block in Response Guard changed. It now preserves item-specific missing-inventory requests and suppresses generic `product_availability` only when every missing-Inventory row is represented by a matching product-specific unresolved request. Final result: notebook price and pen inventory covered; notebook inventory and pen price remain specifically unresolved; no generic `product_price`/`product_availability` duplicates; `answer_status=partial`, Guard `review_required`, no unnecessary question.
- Snapshots: T-128 `backups/bale_crm_2_t128_preflight_2026-10-12.json`, `backups/bale_crm_2_t128_execution2409_precleanup_2026-10-12.json`, `backups/bale_crm_2_t128_patch_postcleanup_2026-10-12.json`; T-129 `backups/bale_crm_2_t129_guard_prepatch_2026-10-12.json`, `backups/bale_crm_2_t129_guard_patched_pretest_2026-10-12.json`, `backups/bale_crm_2_t129_execution2410_precleanup_2026-10-12.json`, `backups/bale_crm_2_t129_patch_postcleanup_2026-10-12.json`; T-130 `backups/bale_crm_2_t130_preflight_2026-10-12.json`, `backups/bale_crm_2_t130_execution2411_precleanup_2026-10-12.json`, `backups/bale_crm_2_t130_availability_guard_patched_pretest_2026-10-12.json`, `backups/bale_crm_2_t130_execution2412_precleanup_2026-10-12.json`, `backups/bale_crm_2_t130_patch_postcleanup_2026-10-12.json`.
- **Architecture assessment remains open.** The two duplicate markers were related local Guard contract issues, now corrected with scoped changes. This does not prove six agents are sufficient, nor that a redesign is required. Do not claim completeness from narrow synthetic tests. Continue generic matrix testing: multi-product/multi-attribute requests, overlapping variants, mixed domains, ambiguity/follow-ups, empty/error/partial retrieval, conflicting source evidence, exact identifier mismatch, and attribution across each agent handoff. If failures recur across independent scenarios after narrow fixes, document the common failure and review role contracts/evidence lineage before adding nodes/agents.
- **Known copy issue:** T-129's Persian missing-price wording was repetitive; T-130's revised Writer phrasing was more concise. Keep copy quality as a separate regression criterion.
- **Next:** T-131 — test partial/empty retrieval with two similar product variants and a distinguishing attribute (e.g. model/size), ensuring exact-vs-similar candidates are not conflated, each requested attribute stays tied to the correct record, and unresolved items are neither generalized nor duplicated.
- Existing n8n `DISCONNECTED_NODE` warnings for `Edit Fields` and `Parse Validator Output` remain; neither node was changed. No sender path, real customer data, external CRM/Sheets/Qdrant writes, publication, activation, or outbound messages in T-128–T-130.
## USER DIRECTION OVERRIDE — answer system first; defer message sending and Sheets

- Finish validating the answer-generation system in `bale_crm 2` before resuming sender work. Do not inspect, enable, connect, or test a sender path now.
- Leave Google Sheets/Qdrant data and configuration untouched; no CRM writeback. Use synthetic answer-layer envelopes for focused tests.
- Current workflow state is the T-127 cleanup version shown above: inactive/unpublished, 71 nodes, zero production triggers, TEMP nodes disabled/restored, Response Guard disconnected.
- Latest results: T-124 disclosure refinement PASS; T-125 revealed a prompt-level unnecessary-question defect; T-126 full-retrieval control confirmed the trigger condition; T-127 passed after adding a service factual-query rule to CRM Question Prioritizer.
- Do not claim full coverage or assume six agents are sufficient. Distinguish prompt/node/data-contract/orchestration defects from a demonstrated architectural limitation.
- Follow `N8N_TOOL_OUTPUT_EFFICIENCY.md`: selected fields only, bounded execution output and compact read-back.

## NEXT ACTION — continue generic Answer System validation only (updated 2026-10-12)

### Latest cases
- T-127 / Execution 2408 — PASS after CRM Question Prioritizer prompt patch. Repeated T-125 partial-service case: ask_now=null, no unresolved service_price_and_duration, both request parts covered; service catalogue incompleteness disclosed, answer_status partial, Guard review_required.
- T-126 / Execution 2407 — PASS control with same request and records but service retrieval success/full: no page-count question; both domains covered, complete, Guard passed.
- T-125 / Execution 2406 — FAIL before prompt change: service retrieval partial and returned record had Price=35000/Duration=20 minutes; CRM asked page count without a source-backed pricing dependency and Strategy incorrectly marked these requested facts unresolved.
- T-124 / Execution 2405 — PASS for field-level partial disclosure; known numeric Price/Inventory were not called unconfirmed, missing currency still unresolved.
- T-123 / Execution 2404 — PASS for tested localized grouped-decimal output `۱٬۲۳۴٫۵ تومان`, with a 10/10 bounded static normalization matrix.
- T-122 / Execution 2403 — PASS after regex-escaping correction for decimal price.
- T-121 / Execution 2402 — PASS WITH LIMITATIONS for numeric price with no currency metadata.
- T-120 / Execution 2401 — PASS 8/8; T-119 / Execution 2399 — PASS 7/7; T-118 / Execution 2397 — PASS; T-117 / Execution 2396 — PASS (2395 remains diagnostic FAIL).

### Next test — T-128: multi-product per-record field association

Use synthetic answer-layer data with two explicitly named product records. One has a numeric Price and the other has Price null/missing; required product retrieval is partial. Verify the known price stays associated with only its own Product_ID/name, the second item's price remains unresolved, no price is copied across items, no currency/price is invented, and no irrelevant question is created. Inspect Product Evidence, CRM Question Prioritizer, Strategy, Writer and Guard. Snapshot before; run once; cleanup and final read-back after.

### Coverage and architecture rule

Do not mark the Answer System complete. Continue acceptance over product/service, mixed and multi-intent requests; success/empty/error/missing_result/partial/truncation; per-record missing fields; localized numbers/currency; conflicting evidence; ambiguous references; model timeout/invalid JSON; merge edge cases; and durable customer-memory changes. For each failure isolate one reproduction, then classify it as prompt-level, deterministic-node, data/contract, orchestration/merge or a demonstrated architecture limit. The T-125/127 example was fixed at prompt level; it is not evidence that adding/removing agents is required.

### Safety and scope
Keep workflow inactive/unpublished. No Product Indexer, live Sheets/Qdrant/CRM data, sender path, real messages or production activation. Every test must restore TEMP input/route, disable both TEMP nodes, disconnect Response Guard, save snapshots and verify live version.

## Latest continuation — exact Groq 120B smoke confirmed; answer path passed (2026-10-11T20:19:22.539Z UTC)

- **Execution 2358 — PASS.** Re-ran the existing inactive Groq synthetic smoke workflow with `Credential Model Customer State` temporarily set to `openai/gpt-oss-120b`, matching the main workflow's configured Customer State model. All six branches returned `OK`; duration 3.8 seconds. No Sheets, customer data, or send path was involved. The smoke workflow's original model `openai/gpt-oss-20b` was restored afterward and live-read-back verified; smoke workflow version now `bf7968d0-57a0-4da9-82f3-afa3cfe9db43`, inactive/unpublished, 14 nodes.
- Combined with Execution 2357, T-095 projection/answer-path regression is **PASS WITH LIMITATIONS**. The earlier main execution 2349 error is consistent with a transient network/TLS interruption; it still does not prove the production path is permanently stable, but the exact model-120B synthetic smoke now passes.
- **Current main workflow unchanged since cleanup:** `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, version `c5edfa2b-384f-4408-aa6e-3a336dc938d5`, inactive/unpublished, 71 nodes, TEMP caller nodes disabled, Response Guard disconnected.
- **Next blocker is send-path visibility, not Groq or Sheets:** older workflow `bale_crm` (ID `AmF6qbmcUcx46BqE`) is listed inactive but `availableInMCP=false`; reading its graph requires MCP access to be enabled from its workflow card/settings. Enable MCP access only; do not activate/publish. Then inspect the actual sender and test safely on a mock/test destination. Keep Google Sheets untouched until response/send-path tests are complete.


## Historical interim note before executions 2355/2357

- At this point in the project log, n8n calls had failed intermittently. The subsequent Groq precheck (2355) and mocked T-095 regression (2357) completed successfully; their current results are recorded in the completion checkpoint below.

## Outbound send-path discovery — 2026-10-11T20:16:57.434Z UTC

- Main workflow `bale_crm 2` (ID `5JoiNHqrA5YFLnYS`) has no node whose name/type indicates sending, and `Response Guard` has no outgoing connection. It remains inactive/unpublished, version `c5edfa2b-384f-4408-aa6e-3a336dc938d5`, 71 nodes.
- The older workflow `bale_crm` (ID `AmF6qbmcUcx46BqE`) appears in the workflow list as inactive with one trigger, but `availableInMCP=false`; `get_workflow_details` returns: “Workflow is not available in MCP. Enable MCP access from the workflow card in the workflows list, or from the workflow settings.” Its node graph cannot be inspected through current tools until enabled.
- Node search did not find a native Bale send node; HTTP Request is available generically, but no grounded Bale endpoint/config can be inferred safely. No endpoint was guessed and no message was sent.
- **Required user-side step:** enable MCP access on the existing `bale_crm` workflow card/settings (do not activate or publish it). Then inspect the actual send path read-only and test using a mock/test destination. Keep Sheets deferred until response and send-path tests are complete.

## T-095 completion checkpoint — 2026-10-11T20:14:35.202Z UTC

- **Execution 2355 — Groq smoke precheck: PASS.** The six synthetic credential/model branches returned `OK` in ~6 seconds. No Sheets access or outbound message. The smoke workflow's Customer State branch used 20B; the main node remains configured for 120B.
- **Execution 2356 — harness iteration, not an acceptance test.** Four agents returned outputs, then `Build Response Planning Context` failed because the test injected *after* `Build Answer Context`; it was an invalid test route. The main workflow was restored after the attempt.
- **Execution 2357 — T-095 mixed product+service answer-path regression: SUCCESS / PASS WITH LIMITATIONS.** It used the saved `retrieval-aggregation/1.0.0` output from successful baseline Execution 2321 and fed it into `Build Answer Context`; no live Sheets/CRM/Qdrant lookup ran. Actual Groq agents, response strategy, writer and Response Guard executed to completion. Product evidence retained ID 1016 and complete one-of-one coverage; service evidence retained IDs 2002/2001 and complete two-of-two coverage. Prices remained 3,200,000 تومان and 250,000 تومان, duration 30 minutes, answer_status=complete, unresolved_requests=[], ask_now=null, one battery-brand preference remained deferred, and Guard status=passed.
- **Projection evidence:** the input had two domain tasks and requested_domains still contains product + service; the Product Evidence CURRENT REQUEST projection included only the product task (domain/task role/type/mission/filters). Serialized request size in this baseline was 865 characters unprojected versus 442 projected (about 49% fewer characters for that portion; character proxy, not token count). Service Evidence and downstream synthesis remained intact.
- **RESTORE LIVE-VERIFIED after 2357:** workflow `bale_crm 2` (ID `5JoiNHqrA5YFLnYS`) is back to 71 nodes; current versionId `c5edfa2b-384f-4408-aa6e-3a336dc938d5`; inactive/unpublished, activeVersionId=null, triggerCount=0; both TEMP Caller nodes disabled; TEMP input restored to service-only request and its original connection to Identify Business; Response Guard has no outgoing/send connection. No Sheets, CRM or Qdrant writes and no outbound messages.
- **User scope:** Google Sheets stays untouched until the answer path and message-send path have both been completed/tested; this is intentional to avoid adding latency to answer generation.
- **Next:** enable MCP access for the existing `bale_crm` workflow (ID `AmF6qbmcUcx46BqE`) from its workflow card/settings, without activating/publishing. Then inspect the actual sender and test with a mock/test destination. Do not connect Response Guard to production send or send to real customers. Revisit Sheets only after the send-path test and user's decision.

## Historical checkpoint before executions 2355/2357 — 2026-10-11T18:39:54.117Z UTC

- **LIVE_VERIFIED:** Product Evidence Analyst CURRENT REQUEST projection remains applied. Main workflow `bale_crm 2` (ID `5JoiNHqrA5YFLnYS`) has current versionId `9e1a96dd-7c17-4ccf-8f6b-9ebfa791ff09`; it remains inactive/unpublished (`active=false`, `activeVersionId=null`, `triggerCount=0`), with 71 nodes.
- **EXECUTION_VERIFIED — Execution 2349:** `error`, `2026-10-11T17:42:36.316Z`–`2026-10-11T17:43:58.834Z`; `Groq - Customer State [GPT-OSS-120B]` / `Customer State & Style Analyst` failed with `Connection error.` before Product Evidence Analyst or Response Guard.
- **EXECUTION_VERIFIED — Execution 2354:** `error`, `2026-10-11T18:36:00.819Z`–`2026-10-11T18:36:28.842Z`; `Load Business Profile` failed with `The connection to the server was closed unexpectedly, perhaps it is offline.` before Product Evidence Analyst or Response Guard.
- **OFFLINE STRUCTURAL CHECK:** existing `Build Answer Context` input from Execution 2349 had two request tasks (product + service). Applying the exact projection logic to that saved payload retains `message`, `requested_domains=["product","service"]`, and one product task (domain/role/type/mission/filters), omitting the service task. Serialized request projection decreased from 798 to 386 characters. This is an offline evaluation of existing data, not an invocation of Product Evidence Analyst and not a regression PASS.
- **Credential diagnosis limit:** a read-only credential inventory found Google Sheets and Groq credential records, but the workflow details do not expose a reliable mapping from these nodes to exact credential IDs, and the tools available here do not confirm credential authentication/connectivity. No credentials were modified.
- **Result:** T-095 remains **BLOCKED/INCONCLUSIVE** — there is evidence the expression performs the intended structural projection, but no successful live run reached Product Evidence Analyst or Response Guard. Do not call it PASS/FAIL and do not start a third workflow execution before independently verifying the upstream connections.
- **LIVE_VERIFIED restoration:** TEMP Caller Test Trigger and TEMP Caller Test Input are both `disabled=true`; TEMP input is restored to the service-only request `تعویض روغن موتور برای پژو 206`. Response Guard has no outgoing connection. Workflow inactive/unpublished.
- **Next:** use the n8n UI to verify the exact Google Sheets credential used by Load Business Profile and Groq credential used by Customer State are correctly attached and healthy; do not change credentials blindly. Once both upstream connections are confirmed stable, resume the same T-095 scenario once and check the live Product Evidence output.
- No activation, outbound message, or deliberate CRM/Google Sheets/Qdrant write occurred as part of this audit.

## Deferred scope — sender workflow and Google Sheets

Per the current user direction, do **not** inspect, enable, connect, or test the sender workflow until the Answer System is accepted. Do not touch Google Sheets during this phase. Keep Response Guard disconnected from all send paths; do not publish or send real messages.

## Pre-change baseline (historical)
- Last confirmed main workflow state before the uncertain write: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, versionId `629926f7-2822-44bf-8270-9d2f4c8b0730`, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0.
- Baseline mixed-domain execution: 2321, success, 2026-10-11T16:23:21.353Z–16:25:09.089Z. All six Answer System agents and Response Guard succeeded.
- TEMP Caller Test Trigger/Input were disabled at the last live read; TEMP input was restored; Response Guard has no outgoing connection.
- A full sanitized pre-change workflow snapshot was committed at `backups/bale_crm_2_t095_pre_product_evidence_projection_2026-10-11.json` (commit `6e0c69d693a710f6bb7849ce26e12b62ec8658da`). Snapshot workflow version: `629926f7-2822-44bf-8270-9d2f4c8b0730`.
- Projection audit report: `backups/bale_crm_2_t095_projection_audit_2026-10-11.json`.

## T-095 baseline audit
Character counts are character-count proxies, not provider token usage:
| Agent | User context chars | System prompt chars | Combined proxy |
|---|---:|---:|---:|
| Customer State & Style Analyst | 3,860 | 1,282 | 5,142 |
| CRM Question Prioritizer | 4,139 | 1,957 | 6,096 |
| Product Evidence Analyst | 2,051 | 2,497 | 4,548 |
| Service Evidence Analyst | 1,965 | 2,863 | 4,828 |
| Response Strategy Agent | 5,949 | 2,175 | 8,124 |
| Response Writer Agent | 6,632 | 4,327 | 10,959 |

The concrete redundancy is that Product Evidence and Service Evidence each get the full request object including the opposite domain's task details. The current single-change candidate is only the CURRENT REQUEST projection on Product Evidence Analyst: preserve the original message, requested_domains, and all product-domain tasks including mission and filters; omit non-product task details. Leave product status/records/customer priorities and the system prompt unchanged.

## Historical checkpoint — test deferred pending successful live read-back
An `update_workflow` call for that one prompt property timed out before returning validation/update/read-back results. The subsequent n8n read-only calls returned MCP connection errors. **Whether that mutation committed is unknown.** A test has not been run after the attempt.

1. Reconnect and read the live main workflow/version and the exact `Product Evidence Analyst.parameters.text`.
2. Compare it to the pre-change snapshot:
   - If unchanged, validate the proposed node config, apply the one projection update once, and read it back.
   - If already changed, verify that the text exactly matches the intended projection before testing; do not reapply it.
   - If workflow version or content differs for another reason, stop and reconcile with the current live version first.
3. Run exactly one controlled mixed product+service regression using the existing approved caller route. Do not create a parallel execution to bypass a transport failure.
4. Acceptance checks: Product Evidence sees only product task details; service evidence remains intact; both domain statuses/coverage and evidence IDs remain correct; price unit remains تومان; approved `ask_now`/deferred-question semantics remain unchanged; Response Guard passes for the normal mixed request.
5. Read back live state, disable/restore any temporary caller nodes if touched, and update CURRENT_STATE / TEST_INDEX / SESSION_LOG / NEXT_ACTION / SESSION_COORDINATION. Preserve this audit's character-count proxy and calculate an after-change count from the actual rendered projection.

## Closed exact-code issue — do not restart
- Product source read Execution 2304 confirmed 20 rows and headers `Product_ID, Name, Category, Price, Inventory, Brand, Car, Description`; there is no SKU/Product_Code/Model_Code field.
- Product_ID 1016 is “باتری 55 آمپر” for Peugeot 206, Price=3,200,000, Inventory=5, Brand=سپاهان. Do not map P-206-55 to it without a real source code.
- Execution 2346 is the accepted exact-code guard regression: similar catalog candidate only, price/stock once, clear disclosure that P-206-55 was not found, `answer_status=partial`, `guard.status=review_required`.

## Guardrails
- Keep `bale_crm 2` inactive/unpublished; do not connect Response Guard to a send node or send Bale messages.
- No Google Sheets/Qdrant/CRM writes during T-095, and no outbound messages.
- Do not change Product Indexer's inline Gemini key or Qdrant auth/network/TLS.
- Preserve evidence IDs/fields, retrieval status/coverage, business A001 price_currency_unit=تومان, customer active-case/open-question state, and approved `ask_now`.
- Do not modify Service Evidence, Response Strategy, Response Writer, or other projections in the same change.

## Main workflow
https://desktop-60tp8ff.tail10f800.ts.net/workflow/5JoiNHqrA5YFLnYS
