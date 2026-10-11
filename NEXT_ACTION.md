# NEXT ACTION — inspect Execution 2354, then restore TEMP test path

## T-095 latest continuation checkpoint — 2026-10-11T18:36:12.893Z UTC

- **LIVE_VERIFIED:** Product Evidence Analyst CURRENT REQUEST projection is applied. Main workflow `bale_crm 2` (ID `5JoiNHqrA5YFLnYS`) currently has versionId `2b2cfece-cd85-42e1-99b1-c16308f3867b`; it remains inactive/unpublished (`active=false`, `activeVersionId=null`, `triggerCount=0`). The two temporary caller nodes are enabled solely for this single manual test, and TEMP input is the mixed Peugeot 206 battery + oil-change request.
- **EXECUTION_VERIFIED start:** manual Execution 2354 was accepted with status `started`. Follow only execution 2354; do not make a parallel run.
- Prior retry Execution 2349 ended with `error` caused by `Connection error.` in `Groq - Customer State [GPT-OSS-120B]` before Product Evidence Analyst or Response Guard ran; it is not a verdict on the projection.
- **Expected checks:** Product Evidence Analyst receives product-only task details; Service Evidence output remains intact; statuses/coverage and IDs stay source-backed; configured price unit is تومان; CRM `ask_now`/deferred-question semantics remain stable; Response Guard passes for the normal mixed request.
- **Next:** read execution 2354 until terminal state, at most two reads; then restore TEMP input to service-only `تعویض روغن موتور برای پژو 206`, disable both TEMP caller nodes and read back. Keep workflow inactive/unpublished. If the Groq connection error recurs, stop and classify T-095 as BLOCKED/INCONCLUSIVE, not projection PASS/FAIL.
- No production activation, outbound messages, or Google Sheets/Qdrant/CRM writes have been performed as part of this audit.

## Immediate next action
1. Inspect n8n Execution 2354 only. If still running, check the same execution again; do not launch another.
2. Capture the relevant Agent inputs/outputs and the first error if any. An `error` from Groq's Customer State agent before Product Evidence Analyst is a blocked/inconclusive projection regression, not a pass.
3. Once Execution 2354 is terminal, restore TEMP Caller Test Input to `تعویض روغن موتور برای پژو 206`, disable both TEMP Caller Test Trigger and TEMP Caller Test Input, and read back the live workflow/version plus inactive/unpublished state.
4. Update CURRENT_STATE, TEST_INDEX, SESSION_LOG (append only), NEXT_ACTION and SESSION_COORDINATION with the observed final result. Do not publish/activate, send messages, or write to CRM/Sheets/Qdrant.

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
