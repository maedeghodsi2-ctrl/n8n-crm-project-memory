# NEXT ACTION — complete Answer System validation; defer sending and Sheets


## Latest checkpoint — T-121 to T-123 price/currency validation (2026-10-12)

- Live workflow after T-123 cleanup: bale_crm 2 / 5JoiNHqrA5YFLnYS, version 32d59495-391b-4b4c-8450-03760f6195ef, 71 nodes, active=false, activeVersionId=null, triggerCount=0. Both TEMP Caller nodes disabled; exact original TEMP input code and route to Identify Business restored; Response Guard has no outgoing connection. T-119, T-120, T-122 and T-123 fixes present.
- T-121 / Execution 2402 — PASS WITH LIMITATIONS. Synthetic product Price=89000, Inventory=4, required retrieval partial, no currency-unit metadata. Output preserved 89000, invented no currency, disclosed unspecified unit, unresolved price_currency_unit, answer_status=partial, no question, Guard review_required. The generic partial-results disclosure also called price/inventory unconfirmed although numeric fields existed on the matching record.
- T-122 / Execution 2403 — PASS after one-line Guard fix. Reproduced malformed escapeRx: decimal 89.5 ریال was not changed to configured تومان, while integer 89000 did normalize. Only the regex-escape replacement was corrected to the standard \$& form; integrated synthetic output 89.5 تومان, answer_status=complete, unresolved empty, Guard passed.
- T-123 / Execution 2404 — PASS for the tested localized grouped-decimal case. The price-variant block now adds grouped decimal forms and U+066B decimal variants. Synthetic Price=1234.5, business unit تومان, full retrieval; final answer: «قیمت دفتر طراحی A3: ۱٬۲۳۴٫۵ تومان». answer_status=complete, unresolved empty, no question, Guard passed with configured_currency_applied_to_source_prices. A separate 10-case static matrix using the updated logic passed 10/10 across Western/Persian/Arabic-Indic digits, grouping separators, decimal marks, and multiple fractional digits. This remains bounded, not exhaustive, numeric coverage.
- Snapshots: T-121 backups/bale_crm_2_t121_preflight_2026-10-12.json, backups/bale_crm_2_t121_execution2402_precleanup_2026-10-12.json, backups/bale_crm_2_t121_patch_postcleanup_2026-10-12.json; T-122 backups/bale_crm_2_t122_prepatch_2026-10-12.json, backups/bale_crm_2_t122_execution2403_precleanup_2026-10-12.json, backups/bale_crm_2_t122_patch_postcleanup_2026-10-12.json; T-123 backups/bale_crm_2_t123_prepatch_2026-10-12.json, backups/bale_crm_2_t123_execution2404_precleanup_2026-10-12.json, backups/bale_crm_2_t123_patch_postcleanup_2026-10-12.json.
- n8n continues to report existing disconnected-node warnings for Edit Fields and Parse Validator Output; neither was changed, and T-121 through T-123 reached Response Guard.
- Genericity/architecture: these focused passes do not prove completeness or that six agents are sufficient. Still uncovered: multi-intent/multi-product, mixed service+product edges, negative/zero/very-large and malformed prices, conflicting source values, upstream/agent timeout or invalid JSON, branch-merge behavior, truncation, and long-term CRM preference/change behavior. No structural limitation has yet been demonstrated; reproduced issues so far were deterministic Guard logic. Continue the matrix before deciding whether any gap requires architectural redesign.
- Next: T-124, inspect and test the partial-retrieval disclosure so it distinguishes incomplete catalog coverage from fields actually present on the matching record. No live Google Sheets/CRM/Qdrant retrieval or writes, sender path, real messages, workflow publication or activation occurred.

## USER DIRECTION OVERRIDE — answer system first; defer message sending and Sheets

- Finish validating the answer-generation system in bale_crm 2 before resuming sender work. Do not inspect, enable, connect, or test a sender path now.
- Leave Google Sheets and Qdrant data/configuration untouched; do not write CRM data. Use synthetic answer-layer envelopes for focused tests.
- Current live main workflow is the T-123 cleanup version shown in the latest checkpoint above; inactive/unpublished, 71 nodes, zero production triggers, TEMP nodes disabled/restored, Response Guard disconnected.
- Latest accepted tests: T-121 PASS WITH LIMITATIONS, T-122 PASS after decimal regex correction, and T-123 PASS for one localized grouped-decimal runtime case plus a 10/10 bounded static matrix. Outcomes only apply to tested cases.
- Do not claim full coverage or assume six agents are sufficient. Record uncovered dimensions and classify reproduced failures as prompt/node, data-contract, orchestration/merge, or demonstrated architectural limitation.
- Follow N8N_TOOL_OUTPUT_EFFICIENCY.md: use bounded selected-node output and compact read-back; do not dump full workflow/execution/session data.

## NEXT ACTION — continue generic Answer System validation only (updated 2026-10-12)

### Latest accepted cases
- T-123 / Execution 2404: localized grouped-decimal format — PASS for the tested case. Synthetic Price=1234.5, configured unit تومان; final ۱٬۲۳۴٫۵ تومان, complete, unresolved empty, Guard passed. Static normalization matrix passed 10/10 cases using the updated logic.
- T-122 / Execution 2403: decimal price 89.5 with configured unit — PASS after correcting one malformed regex escaping expression.
- T-121 / Execution 2402: numeric Price 89000 but no currency-unit metadata — PASS WITH LIMITATIONS; no currency invented, unresolved price_currency_unit, Guard review_required; default partial disclaimer overstates uncertainty.
- T-120 / Execution 2401: required product partial with Price null — PASS 8/8, unresolved product_price, unable_to_verify, Guard review_required.
- T-119 / Execution 2399: required product partial with Inventory null — PASS 7/7, unresolved product_availability, unable_to_verify, Guard review_required.
- T-118 / Execution 2397: required product missing_result with zero candidates — PASS, no out-of-stock inference.
- T-117 / Execution 2396: required product retrieval error — PASS; Execution 2395 remains a retained diagnostic FAIL.

### Next test — T-124: field-level precision of partial-retrieval disclosure

Inspect the exact live Guard predicate/template that appends the generic partial-results sentence. Reproduce T-121's boundary: a matching returned product record has numeric Price and Inventory, retrieval is partial because broader catalog coverage is incomplete, and no currency unit exists. Expected: preserve uncertainty about coverage and currency but do not inaccurately imply known numeric Price/Inventory fields are missing or unverified. Do not change code until the baseline output is captured; then make one targeted edit and one regression run, followed by cleanup.

### Generic coverage / architecture review

Do not mark the Answer System complete or conclude that six agents are enough yet. Current reproduced defects are deterministic Guard problems and do not prove an architectural limitation. Continue a generic acceptance matrix covering:
- product-only, service-only, mixed product+service, multi-intent/multi-product and short follow-up requests;
- retrieval success, empty, error, missing_result, partial, upstream failure and truncation;
- missing/null/nonnumeric price, inventory/availability, currency and other requested attributes;
- localized digit/separator formats, zero/negative/very large prices, conflicting source facts and unsupported currency/quality/compatibility claims;
- ambiguous references, CRM-known facts, changing preferences, open questions, complaints and question suppression;
- malformed/contradictory agent JSON, timeout/rate limiting, skipped-branch merge behavior, context truncation and evidence/record-ID drift.
For every gap, isolate a reproduction before changing anything. Classify as prompt-level, deterministic-node bug, data/contract issue, orchestration/merge issue, or demonstrated architectural limitation. Only the last category justifies a design-level discussion.

### Scope guardrails
Keep the workflow inactive/unpublished. Do not touch Product Indexer, live Sheets/Qdrant/CRM data, sender paths, real messaging or production activation. Before every test, read safety metadata and the exact TEMP route; afterward restore TEMP input/route, disable TEMP nodes, disconnect Response Guard, save snapshots and verify the final live version.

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
