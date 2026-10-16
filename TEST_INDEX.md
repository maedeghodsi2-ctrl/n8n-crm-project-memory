## Latest checkpoint — T-318 (2026-10-16)

- **T-318 / Execution 2669 — diagnostic FAIL on active:** Persian-digit `Service_ID="۲۰۴۸"` remains a string filter and returns zero results; `HTTP Qdrant1` absent. Evidence: `backups/product_indexer_t318_active_persian_service_id_diagnostic_execution2669_2026-10-16.json`.
- Draft/manual T-316 / Execution 2666 passed the same case. Active version is not corrected; do not publish the divergent draft.
- **Next:** continue safe active search-only validation or work on existing isolated Answer System harness; R-276 remains PARTIAL and R-278 BLOCKED.

## Latest checkpoint — T-308–T-317 (2026-10-16)

- **T-308 / Execution 2656 — PASS:** inventory numeric range 10–15; all seven inventory values in bounds; no upsert.
- **T-309 / Execution 2657 — PASS:** `min_inventory` / `max_inventory` aliases mapped correctly with exact Car filter; Products 1015 and 1009 returned within bounds.
- **T-310 / Execution 2658 — PASS:** `inventory_gt=13`, `inventory_lte=14` returned only Inventory 14.
- **T-311 / Execution 2659 — PASS:** `inventory={eq:13}` returned only Product 1015 / Inventory 13.
- **T-312 / Execution 2660 — PASS:** `inventory_gte=13`, `inventory_lt=14` returned only Inventory 13.
- **T-313 / Execution 2662 — PASS (expected rejection):** invalid inventory.min failed before HTTP nodes.
- **T-314 / Executions 2663 and 2665 — PASS in draft/manual mode:** Arabic-Indic Product_ID normalized to 1015; 2665 is a repeat.
- **T-315 / Execution 2664 — PASS:** price min/max aliases produced a 1.2M–1.3M range and returned Product 1005 / Price 1.25M.
- **T-316 / Execution 2666 — PASS in draft/manual mode:** Persian-digit Service_ID normalized to 2048; one result.
- **T-317 / Execution 2667 — diagnostic FAIL on active:** Arabic-Indic Product_ID remained a string; zero results. No upsert.
- T-306 / Execution 2661 remains a draft/manual corrective PASS for Persian-digit Product_ID; active baseline Execution 2654 remains a diagnostic fail. Draft fixes are not published.
- Active Product Indexer: `38f32a65-5c5e-456c-b565-893d197fc7e6`; draft `409272f2-39c5-4dca-a3a8-154cd040533f`.
- **Next:** T-318 checks Persian-digit Service_ID on the published active version. Do not publish the divergent draft.

## Latest checkpoint — T-304–T-307 (2026-10-16)

- **T-304 / Execution 2649 — PASS:** active Product_ID `" 1015 "` normalized to 1015; one result; no upsert.
- **T-305 / Execution 2651 — PASS:** active Service_ID `" 2048 "` normalized to 2048; one result; no upsert.
- **T-306 active baseline / Execution 2654 — diagnostic FAIL:** Persian-digit `Product_ID="۱۰۱۵"` remained a string in active version; result count 0; no upsert.
- **T-306 corrective retest / Execution 2661 — PASS in draft/manual mode:** the same input normalized to numeric 1015 and returned one result; no upsert. Prepatch snapshot `backups/product_indexer_t306_draft_id_normalization_prepatch_2026-10-16.json`; corrective artifact `backups/product_indexer_t306_persian_id_corrective_retest_execution2654_2661_2026-10-16.json`.
- **T-307 / Execution 2655 — PASS (expected empty):** conflicting exact Product_ID=1015 and Car=Peugeot 206 filters were both preserved; result count 0; no upsert.
- Draft now `409272f2-39c5-4dca-a3a8-154cd040533f`; active version stays `38f32a65-5c5e-456c-b565-893d197fc7e6`. Do not publish the whole draft. Next T-308 tests Arabic-Indic digit strings in the same ID filter.

