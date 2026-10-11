# NEXT ACTION — one controlled retry of T-095

## T-095 latest continuation checkpoint — 2026-10-11T18:35:03.368Z UTC

- **LIVE_VERIFIED:** the Product Evidence Analyst request projection is applied and read back. Workflow `bale_crm 2` (ID `5JoiNHqrA5YFLnYS`) currently has versionId `a8301613-dddc-421b-8ace-8e2926d91209`, remains inactive/unpublished (`active=false`, `activeVersionId=null`, `triggerCount=0`), and still has 71 nodes. Only the Product Evidence Analyst CURRENT REQUEST projection was the intended persistent change; its product-only task filter remains present.
- **EXECUTION_VERIFIED:** manual Execution 2349 started `2026-10-11T17:42:36.316Z`, stopped `2026-10-11T17:43:58.834Z`, status `error`. Upstream retrieval/planning reached Knowledge Builder successfully, but `Groq - Customer State [GPT-OSS-120B]` / `Customer State & Style Analyst` failed with `Connection error.` before Product Evidence Analyst or Response Guard ran. This is **not** a pass/fail verdict on the projection; do not count it as a regression pass.
- **LIVE_VERIFIED restoration:** `TEMP Caller Test Trigger` and `TEMP Caller Test Input` are both disabled. TEMP input code is restored to the original service-only request: `تعویض روغن موتور برای پژو 206`. The workflow remains inactive/unpublished; Response Guard has no outgoing connection.
- **Next:** one retry of the same logical T-095 mixed product+service regression is allowed because Execution 2349 is confirmed stopped and the temporary route is restored. Before retry, update this checkpoint, temporarily set the same mixed input and enable only the two existing TEMP caller nodes; read back; execute one manual run and inspect that execution ID only. Afterward restore the service-only input and disable both nodes, then read back. If the same Groq connection error recurs, stop and mark T-095 blocked/inconclusive; do not launch another duplicate.
- No production activation, outbound messages, or Google Sheets/Qdrant/CRM writes have been performed as part of this audit. Keep all existing guardrails.

## Immediate next action

1. The previous manual execution `2349` has stopped with `error`; no parallel execution is running. Its failure was a model `Connection error` at Customer State, before Product Evidence Analyst or Response Guard.
2. Current live state was read back after restoration: version `a8301613-dddc-421b-8ace-8e2926d91209`; workflow inactive/unpublished; both TEMP caller nodes disabled; TEMP input is service-only; projection change remains applied.
3. For one retry of this same scenario (same logical Test ID T-095, not a new test), temporarily change TEMP Caller Test Input to: `برای پژو 206 باتری 55 آمپر می‌خوام؛ قیمت و موجودیش رو بگو و هزینه تعویض روغن موتور برای همین خودرو چقدره؟`, enable TEMP Caller Test Trigger and TEMP Caller Test Input, and read back all three settings before execution. Do not publish/activate.
4. Before starting, log the pending retry in CURRENT_STATE and TEST_INDEX. Execute exactly once through the existing manual caller, then inspect that execution ID. Required checks: Product Evidence Analyst runs and its CURRENT REQUEST contains only product task details; Service Evidence remains intact; both retrieval statuses/coverage and evidence IDs remain correct; product price unit is تومان; CRM `ask_now`/deferred semantics remain unchanged; Response Guard passes.
5. Regardless of test outcome, disable both TEMP nodes, restore service-only jsCode `تعویض روغن موتور برای پژو 206`, and read back the workflow version, inactive state, TEMP values and disabled flags.
6. If the same Groq model connection error recurs, stop; classify the projection regression as BLOCKED/INCONCLUSIVE and do not launch another duplicate. Do not write to Google Sheets, Qdrant, CRM or send messages.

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

## Immediate step — do not execute a test yet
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
