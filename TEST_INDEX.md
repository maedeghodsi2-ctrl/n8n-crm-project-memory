## Latest checkpoint — T-304–T-307 (2026-10-16)

- **T-304 / Execution 2649 — PASS:** active Product_ID `" 1015 "` normalized to 1015; one result; no upsert.
- **T-305 / Execution 2651 — PASS:** active Service_ID `" 2048 "` normalized to 2048; one result; no upsert.
- **T-306 active baseline / Execution 2654 — diagnostic FAIL:** Persian-digit `Product_ID="۱۰۱۵"` remained a string in active version; result count 0; no upsert.
- **T-306 corrective retest / Execution 2661 — PASS in draft/manual mode:** the same input normalized to numeric 1015 and returned one result; no upsert. Prepatch snapshot `backups/product_indexer_t306_draft_id_normalization_prepatch_2026-10-16.json`; corrective artifact `backups/product_indexer_t306_persian_id_corrective_retest_execution2654_2661_2026-10-16.json`.
- **T-307 / Execution 2655 — PASS (expected empty):** conflicting exact Product_ID=1015 and Car=Peugeot 206 filters were both preserved; result count 0; no upsert.
- Draft now `409272f2-39c5-4dca-a3a8-154cd040533f`; active version stays `38f32a65-5c5e-456c-b565-893d197fc7e6`. Do not publish the whole draft. Next T-308 tests Arabic-Indic digit strings in the same ID filter.

