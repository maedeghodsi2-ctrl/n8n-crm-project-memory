# NEXT ACTION — isolate answer-path regression; defer Google Sheets until response/send-path tests are complete

## Latest continuation note — 2026-10-11T20:03:19.485Z UTC

- **User scope:** Do not investigate, modify, or add Google Sheets work to this phase. Finish the answer path and test the message-send path first; revisit Sheets afterward. This supersedes older next-step notes that suggested checking Google Sheets now.
- **Groq diagnosis from existing evidence:** Execution 2349 failed in `Groq - Customer State [GPT-OSS-120B]` / `Customer State & Style Analyst` with generic `Connection error.` Execution 2234 had previously passed a synthetic credential/model smoke test. The current evidence does **not** prove an invalid Groq key; transport/API connectivity and credential attachment remain distinguishable only by an isolated live test. Sanitized workflow snapshots do not reliably reveal the attached credential ID.
- **This continuation:** Read-only calls to n8n workflow details, execution details, workflow search, and credential inventory returned a tool-internal error before any new execution was created. No new test/execution ID exists; no workflow mutation was made in this continuation.
- **Next:** when n8n runtime tools are available, run one isolated synthetic Groq smoke test using the existing credential-test path (or equivalent isolated node test), without invoking Google Sheets, CRM writes, Qdrant writes, or outbound messages. Do not rerun the full workflow until the Groq result is known. Preserve the last checkpointed main workflow state as inactive/unpublished; live state was not re-read successfully in this continuation.

## User direction + latest result — 2026-10-11T20:09:30.364Z UTC

- **Scope set by user:** Do not investigate, modify, or add Google Sheets work now. Finish and test the answer path and the message-send path first; revisit Sheets afterward to avoid response-time impact. This supersedes earlier next steps about checking the Sheets connection now.
- **Execution 2355 — Groq credential smoke:** SUCCESS, manual execution of inactive workflow `TEMP - Groq Credential Smoke Test (inactive)` (ID `lTrzpy8mTuNLvcxP`), `2026-10-11T20:04:15.482Z`–`20:04:21.619Z`. All six synthetic branches returned `OK`; no Sheets, customer-data writes, or outbound messages. Note: the smoke workflow's Customer State branch currently uses `openai/gpt-oss-20b`, while the main Customer State node is set to `openai/gpt-oss-120b`, so the exact main-node/model combination is not fully proven by this smoke alone. The other 120B branches in the smoke workflow succeeded.
- **Execution 2349 failure detail:** the main Customer State model node error was `Client network socket disconnected before secure TLS connection was established` while connecting to `https://api.groq.com/openai/v1/chat/completions`. This indicates a connection/TLS transport interruption before the API could process authentication; it is not evidence of an invalid key. No credentials were changed.
- **T-095 answer-path retest:** not yet run. Read-only n8n calls became intermittent again while trying to retrieve the saved Build Answer Context output from execution 2349 for a mock-input run; no workflow mutation or new main-workflow execution was started. The last read confirmed main workflow version `9e1a96dd-7c17-4ccf-8f6b-9ebfa791ff09`, inactive/unpublished, 71 nodes.
- **Next:** once n8n tools are stable, retrieve the saved Build Answer Context output from execution 2349, feed it through a temporary direct-to-Answer-System test route (bypassing `Identify Business` / `Load Business Profile` and all live Sheets calls), run one mixed product+service answer-path regression with real Groq agents, then restore/disable the temporary route and live-read back. Keep Response Guard disconnected from any send path and do not publish the workflow.

## T-095 latest continuation checkpoint — 2026-10-11T18:39:54.117Z UTC

- **LIVE_VERIFIED:** Product Evidence Analyst CURRENT REQUEST projection remains applied. Main workflow `bale_crm 2` (ID `5JoiNHqrA5YFLnYS`) has current versionId `9e1a96dd-7c17-4ccf-8f6b-9ebfa791ff09`; it remains inactive/unpublished (`active=false`, `activeVersionId=null`, `triggerCount=0`), with 71 nodes.
- **EXECUTION_VERIFIED — Execution 2349:** `error`, `2026-10-11T17:42:36.316Z`–`2026-10-11T17:43:58.834Z`; `Groq - Customer State [GPT-OSS-120B]` / `Customer State & Style Analyst` failed with `Connection error.` before Product Evidence Analyst or Response Guard.
- **EXECUTION_VERIFIED — Execution 2354:** `error`, `2026-10-11T18:36:00.819Z`–`2026-10-11T18:36:28.842Z`; `Load Business Profile` failed with `The connection to the server was closed unexpectedly, perhaps it is offline.` before Product Evidence Analyst or Response Guard.
- **OFFLINE STRUCTURAL CHECK:** existing `Build Answer Context` input from Execution 2349 had two request tasks (product + service). Applying the exact projection logic to that saved payload retains `message`, `requested_domains=["product","service"]`, and one product task (domain/role/type/mission/filters), omitting the service task. Serialized request projection decreased from 798 to 386 characters. This is an offline evaluation of existing data, not an invocation of Product Evidence Analyst and not a regression PASS.
- **Credential diagnosis limit:** a read-only credential inventory found Google Sheets and Groq credential records, but the workflow details do not expose a reliable mapping from these nodes to exact credential IDs, and the tools available here do not confirm credential authentication/connectivity. No credentials were modified.
- **Result:** T-095 remains **BLOCKED/INCONCLUSIVE** — there is evidence the expression performs the intended structural projection, but no successful live run reached Product Evidence Analyst or Response Guard. Do not call it PASS/FAIL and do not start a third workflow execution before independently verifying the upstream connections.
- **LIVE_VERIFIED restoration:** TEMP Caller Test Trigger and TEMP Caller Test Input are both `disabled=true`; TEMP input is restored to the service-only request `تعویض روغن موتور برای پژو 206`. Response Guard has no outgoing connection. Workflow inactive/unpublished.
- **Next:** use the n8n UI to verify the exact Google Sheets credential used by Load Business Profile and Groq credential used by Customer State are correctly attached and healthy; do not change credentials blindly. Once both upstream connections are confirmed stable, resume the same T-095 scenario once and check the live Product Evidence output.
- No activation, outbound message, or deliberate CRM/Google Sheets/Qdrant write occurred as part of this audit.

## Immediate next action
1. Wait for n8n runtime calls to stabilize; no workflow mutation occurred after the last confirmed live version.
2. Retrieve saved output `Build Answer Context` from Execution 2349 and use it as mocked input to the downstream Answer System test route. Do not invoke live Sheets or CRM/Qdrant reads/writes.
3. Run one mixed product+service regression through actual Groq agents to verify Product Evidence's product-only request projection; inspect service evidence, retrieval status/coverage, record IDs, تومان currency, CRM `ask_now`/deferred state and Response Guard.
4. Restore original TEMP Caller Test Input code/connections, disable both TEMP nodes, read back the workflow, and update CURRENT_STATE / TEST_INDEX / SESSION_LOG / SESSION_COORDINATION. Do not publish or enable a send path.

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
