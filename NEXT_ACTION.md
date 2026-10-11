# NEXT ACTION — T-091 remove duplicate facts in exact-code fallback

## Verified live state
- Checkpoint recorded at `2026-10-11T16:31:38.474Z` UTC (`2026-10-11T19:31:38.474+03:00 Europe/Helsinki`).
- Main workflow: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, versionId `b21bdd75-f000-40ba-b47b-4cdbfdfee302`, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0.
- Product Indexer active versionId `38f32a65-5c5e-456c-b565-893d197fc7e6`, draft versionId `03fdb420-b7e7-425f-a3ea-3256cfdb0a4c`; source read node disabled. Its Data Loader maps Product_ID, Name, Category, Price, Inventory, Brand, Car, Description and does not carry unknown source columns.
- TEMP Caller Test Trigger/Input are enabled for one manual exact-code regression. Current input: `برای پژو 206 باتری می‌خوام؛ قیمت و موجودی مدل P-206-55 رو بگو`. After the next test, restore input to `تعویض روغن موتور برای پژو 206` and disable both nodes.
- Backup before the next code change: `backups/bale_crm_2_t091_pre_guard_dedup_2026-10-11.json`.

## T-091 evidence
- Execution 2310 actual gateway search returned Product_ID 1016 with no exact code field.
- Execution 2311 output initially attributed P-206-55 to the record and appended a disclaimer (FAIL/PARTIAL).
- Execution 2326 current-version retest: Product Lookup again returned record 1016. Response Guard replaced the sentence that asserted the code with a separate catalog-candidate statement, disclosed the exact code was unverified, and set `answer_status=partial`, `guard.status=review_required`. This core grounding check passed, but the final answer duplicated price and stock across the candidate sentence and the next sentence.

## Single next action
Make one targeted Response Guard correction: the fallback candidate sentence should identify the similar catalog record without embedding Price/Inventory; preserve those facts once if the writer's remaining answer has not already stated them. Keep the exact-code handling unchanged otherwise. Validate the node config, update one node, rerun the **same** input, inspect the final answer, then restore/disable temporary caller nodes and read back the inactive/unpublished state.

After that, continue T-091 source confirmation: directly read Product_ID 1016 and column headers in a safe read-only path. Do not assume source lacks code merely because Qdrant payload omits it. Do not activate Product Indexer's existing source node or allow indexing/upsert during the source audit.

## Acceptance criteria
- No wording may say or imply that P-206-55 is confirmed as Product_ID 1016 unless an exact source field supports the mapping.
- The catalog candidate may be shown as a *similar retrieved record*, with grounded fields only.
- Price/stock facts appear no more than once in the customer-facing answer.
- Exact code absence remains `partial/review_required`; no fabricated mapping.
- Google Sheets/Qdrant/CRM writes = 0, outbound messages = 0, publish/activation = 0.

## Guardrails
- Do not change Product Indexer's inline Gemini key or Qdrant auth/network/TLS.
- Keep `bale_crm 2` inactive/unpublished and Response Guard disconnected from any send node.
- No source-sheet/Qdrant/CRM writes during this audit.
- Main workflow: https://desktop-60tp8ff.tail10f800.ts.net/workflow/5JoiNHqrA5YFLnYS
