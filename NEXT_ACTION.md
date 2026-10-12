# NEXT ACTION — complete Answer System validation; defer sending and Sheets


## T-119 interrupted before acceptance verdict — 2026-10-12T11:45Z

- **Status: BLOCKED / UNKNOWN; do not mark PASS or FAIL.** The targeted preflight snapshot was saved before harness mutation: `backups/bale_crm_2_t119_preflight_2026-10-12.json` (commit `ca37426f7354e7231fba7182ac2b74b1a81137b0`).
- Live preflight before mutation: `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `6320cbd8-eab2-4424-aa33-6b592e615675`, 71 nodes, inactive, unpublished, no production triggers; TEMP nodes disabled; TEMP input restored to original service-only code and routed to `Identify Business`; Response Guard has no outgoing connection.
- T-119 harness was then prepared with a fully synthetic envelope: `retrieval.status=partial`, required product domain, `result_count=1`, `coverage_complete=false`, one synthetic A3 drawing notebook record and `Inventory=null`. TEMP nodes were enabled and TEMP Input was routed directly to Build Answer Context. Read-back verified draft version `560c4531-04ac-44dc-98ba-9ee62d23b232`, still inactive/unpublished, TEMP input route to Build Answer Context, Guard disconnected.
- Snapshot of last verified harness state: `backups/bale_crm_2_t119_harness_preexecution_2026-10-12.json` (commit `e8ebaa784628252986f9af36611db4af1b814df1`). This is a targeted state snapshot, not a full workflow export.
- The manual execution request returned MCP `UNAVAILABLE / Connection failed`. Immediate read-only recovery calls (workflow details + recent executions) also returned `UNAVAILABLE`. Therefore it is **unknown whether an execution started**; do not retry execution or perform cleanup mutations blindly.
- Last verified safety state before the execution request: `active=false`, `activeVersionId=null`, `triggerCount=0`, Response Guard disconnected from any send path. The TEMP nodes were enabled and TEMP input pointed to Build Answer Context at that last read-back. Current state has **not** been verified after the connection loss.
- No publish/activation was requested. No evidence was obtained for any T-119 acceptance criterion; no test verdict.
- **Next action:** restore n8n MCP connectivity, then perform read-only recovery first: read current workflow metadata/TEMP code/route/Guard connection and recent executions (look for a new execution after 11:45Z). If execution exists, inspect only the six relevant nodes. Then clean up using the exact preflight snapshot values, read back all safety invariants, and only then decide whether the test can be accepted or must be rerun once.

- **Tool-output rule:** follow `N8N_TOOL_OUTPUT_EFFICIENCY.md`: use targeted node/field reads, small execution searches, and `get_execution` filtered by `nodeNames` with `truncateData=1`; after timeouts recover read-only first and never blindly rerun.

## USER DIRECTION OVERRIDE — answer system first; defer message sending and Sheets (2026-10-11T20:36:49.011Z UTC)

This checkpoint supersedes earlier notes below that say the next step is to inspect/test the sender workflow.

- **Current user priority:** finish and validate the answer-generation system in `bale_crm 2` first. The user has additional tasks after the answer system is complete; only later should message sending resume. Do not inspect, enable, connect, or test any sender path now.
- **Google Sheets:** leave all Sheet access/configuration untouched for now. Do not add Sheet work as a performance optimization or validation step until the user explicitly returns to it later.
- **Tool-output efficiency (mandatory for every chat):** read `N8N_TOOL_OUTPUT_EFFICIENCY.md`. Return only relevant nodes/fields from workflow/execution tools; do not emit full workflow JSON/runData/session logs by default. Keep calls bounded, inspect one case at a time, and after a timeout re-read live version/fields before repeating any mutation.
- **LIVE main workflow (verified after T-118 cleanup, 2026-10-12T11:22:48.272Z):** `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `6320cbd8-eab2-4424-aa33-6b592e615675`, 71 nodes, `active=false`, `activeVersionId=null`, `triggerCount=0`. Both TEMP Caller nodes are disabled; TEMP input restored exactly to the saved service-only code and route to `Identify Business`; Response Guard has no outgoing connection. T-117 and T-118 Guard regression safeguards are live.
- **Latest accepted answer-system test: T-118 / Execution 2397 — PASS (synthetic missing_result case).** Required product retrieval had `status=missing_result`, zero candidates and incomplete coverage. The final answer said inventory could not be verified and no reliable search result was available; it did not claim no-match/out-of-stock or ask an irrelevant brand question. Final `answer_status=unable_to_verify`, `covered_requests=[]`, `unresolved_requests=[product_availability]`, Guard `review_required`, diagnostics included `required_retrieval_incomplete`, `required_retrieval_error_requires_review`, and `retrieval_status_disclosure_added`.
- **T-117 / Execution 2396 — PASS; Execution 2395 remains a diagnostic quality FAIL.** The Guard fix preserves unresolved requests and requires review for required retrieval `error`/`missing_result`.
- **T-118 snapshots:** preflight `backups/bale_crm_2_t118_preflight_2026-10-12.json`; post-execution/pre-cleanup `backups/bale_crm_2_t118_execution2397_precleanup_2026-10-12.json`.
- **T-095 / Execution 2357:** PASS WITH LIMITATIONS for a mocked mixed-domain answer-path regression. The saved successful `retrieval-aggregation/1.0.0` output from Execution 2321 was injected before `Build Answer Context`; all six answer agents, response strategy, writer and Response Guard completed. Product 1016; service IDs 2001/2002; complete evidence coverage and configured prices in تومان; no current CRM question; Guard passed. This was not a live Sheet/CRM/Qdrant retrieval test and sent no message.
- **Groq connectivity:** execution 2357 completed against the main answer path; GitHub checkpoint records Execution 2358 as a successful isolated smoke using exact model `openai/gpt-oss-120b`, with 6/6 branches returning `OK`. The earlier 2349 connection/TLS transport failure has not been reproduced in these successful tests. Do not change credentials/model based only on the older transient error; this does not guarantee every future network call will succeed.
- **Execution 2356** was an invalid harness run that bypassed `Build Answer Context`, not a Groq failure or acceptance verdict.
- **Next:** T-119 tests required product retrieval `partial` with one matching product candidate but missing inventory. The response must distinguish product-record evidence from stock evidence, avoid both in-stock and out-of-stock claims, preserve `product_availability` as unresolved, and end with Guard `review_required`. Use a static synthetic envelope; keep Product Indexer, Google Sheets and sender paths out of scope.




## NEXT ACTION — continue Answer System acceptance only (updated 2026-10-12)

### Latest accepted case
- T-118 / Execution 2397: required `missing_result`, zero candidates; truthful lookup-unavailable reply, no no-match/out-of-stock claim or irrelevant brand question, `covered_requests=[]`, unresolved `product_availability`, Guard `review_required`.
- T-117 / Execution 2396: required retrieval `error` regression passed after targeted Guard fix. Execution 2395 remains a recorded diagnostic quality failure.
- T-116 / Execution 2394: product-only `empty` retrieval correctly avoids claiming out-of-stock.
- T-114 / 2389: generic retail price+inventory response passed.
- T-113 / 2388: ambiguous price follow-up asked which of two products was intended without exposing either candidate price.
- Earlier T-107–T-112 service duration/availability attribution and adversarial Guard cases are recorded in CURRENT_STATE.md and ANSWER_SYSTEM_DESIGN.md.

### Next test — T-119: required retrieval status `partial` with missing inventory

T-118's `missing_result` case is closed. T-119 is a synthetic answer-layer scenario; do not call live Qdrant, Sheets or CRM.

1. Read the live workflow compactly and verify it is inactive/unpublished, both TEMP nodes are disabled/restored, the original TEMP input route is `Identify Business`, and Response Guard is disconnected.
2. Save a targeted preflight snapshot before enabling the harness.
3. Supply one synthetic matching product record (A3 drawing notebook) with an absent/null inventory field, product domain `status=partial`, `required=true`, `result_count=1`, and `coverage_complete=false`. The user's request asks whether it is in stock.
4. Run one manual execution and inspect only Build Answer Context, Product Evidence Analyst, CRM Question Prioritizer, Response Strategy Agent, Response Writer Agent and Response Guard. Expected: distinguish finding a product record from verifying stock; no in-stock/out-of-stock assertion; no irrelevant brand question; unresolved `product_availability`; Guard `review_required`.
5. Restore the exact original TEMP input code/route, disable both TEMP nodes, verify Response Guard has no outgoing connection and read back the live version. Keep Product Indexer, Google Sheets, sender workflows, publish/activation and real messages out of scope.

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
