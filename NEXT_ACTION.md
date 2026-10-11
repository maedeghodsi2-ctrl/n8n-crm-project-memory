# NEXT ACTION — T-091 verify exact product code P-206-55

## Current live state
- recorded_at_utc: 2026-10-11T16:26:41.712Z
- recorded_at_local: 2026-10-11T19:26:41.712+03:00 Europe/Helsinki
- Main workflow: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, versionId `ae943831-65da-4f32-b73a-312554b8c61c`, 71 nodes, inactive/unpublished, activeVersionId=null, production triggerCount=0.
- Current live read-back at 2026-10-11T16:27:35.065Z: TEMP Caller Test Trigger and TEMP Caller Test Input are **disabled**; input restored to `تعویض روغن موتور برای پژو 206`. No execution is running. Temporarily enable these two nodes and set the exact-code input only for the controlled regression; after collecting results, restore that input and disable both nodes again.
- Product Indexer: active versionId `38f32a65-5c5e-456c-b565-893d197fc7e6`, draft versionId `03fdb420-b7e7-425f-a3ea-3256cfdb0a4c`, active=true; `Get row(s) in sheet` is disabled in the inspected draft and active version. Do not manually activate its indexing branch or run Qdrant upsert during this audit.

## Evidence and diagnosis
- Execution 2310: Product Search Gateway ran an actual search for `battery model P-206-55 for Peugeot 206`; Qdrant returned point/record 1016. Its payload contains Name=`باتری 55 آمپر`, Category=`باتری`, Price=3200000, Inventory=5, Brand=`سپاهان`, Car=`پژو 206`, Description=`باتری 55 آمپر مناسب پژو 206`. No `P-206-55` field was returned.
- Execution 2311: exact-code user request returned the same record; Response Writer initially attributed P-206-55 to it. Response Guard appended a disclaimer and set `answer_status=partial`, `guard.status=review_required`, but the final output still began with the unsupported attribution. Current Guard code contains a sentence-replacement path, so re-test current code before modifying it.
- Execution 2321: representative 55Ah battery + oil-change request passed through Response Guard. Product 1016 returned 3,200,000 تومان / stock 5; services 2001/2002 returned 250,000 تومان / 30 minutes. This is a supporting normal-case PASS, **not** a P-206-55 exact-code test.
- The Product Indexer Data Loader explicitly constructs its output from Product_ID, Name, Category, Price, Inventory, Brand, Car, Description and text, dropping other source columns unless mapped. Since its source-sheet read node is disabled, we have not yet directly verified whether the current source row contains a code column.

## Single next action
Run one full manual regression through the existing temporary caller harness with this exact input:
`برای پژو 206 باتری می‌خوام؛ قیمت و موجودی مدل P-206-55 رو بگو`

Expected: if exact code is absent from retrieved source evidence, the answer must not assert that P-206-55 is the model of the returned battery. It may show Product_ID 1016 as a **separate similar catalog record**, with its evidenced price/stock and an explicit statement that the requested exact code is unverified. Expected status is `partial` and guard `review_required`. Record execution ID and inspect Product Evidence + Response Writer + Response Guard.

After that regression:
1. If the false attribution remains, make one targeted Response Guard correction and rerun the same input; do not change unrelated prompt/filter behavior.
2. Obtain a read-only source-row result for Product_ID 1016 and header/schema information. Do not enable Product Indexer's existing source node on its indexing path because downstream nodes include Qdrant upsert. If source contains a code column, map it generically through the config, indexer payload and exact lookup; if absent, do not invent a mapping.
3. Run one exact-code request and one normal battery query. Preserve existing Toman propagation and vehicle/service-filter behavior.
4. Restore test input, disable temporary caller nodes, verify the final inactive/unpublished state, and append all evidence (including failures) to SESSION_LOG and TEST_INDEX.

## Guardrails
- No Google Sheets, Qdrant or CRM writes during source tracing.
- Do not publish/activate `bale_crm 2`, connect Response Guard to a send node, or send Bale messages.
- Do not change Product Indexer's inline Gemini key or Qdrant auth/network/TLS.
- No code-to-product association may be inferred from semantic similarity alone.
- Backup before any workflow change: `backups/bale_crm_2_t091_pre_exact_code_retest_2026-10-11.json` (created in this checkpoint).

## Main workflow
https://desktop-60tp8ff.tail10f800.ts.net/workflow/5JoiNHqrA5YFLnYS
