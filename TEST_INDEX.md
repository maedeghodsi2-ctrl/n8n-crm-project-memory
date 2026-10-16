## Active checkpoint — T-306 / Execution 2654

- **T-306 — diagnostic FAIL:** `Product_ID="۱۰۱۵"` was not converted to numeric ID 1015; Qdrant received string match `metadata.Product_ID="۱۰۱۵"` and returned zero results. `HTTP Qdrant1` did not execute.
- Evidence: `backups/product_indexer_t306_active_persian_digit_product_id_execution2654_2026-10-16.json`.
- The active code uses `Number(value)` without first converting Persian digit characters; ASCII string `" 1015 "` already passes under T-304.
- **T-307 start status:** unconfirmed. The n8n execute call and subsequent run-history/read calls failed with a connection error before returning an execution ID. Reconcile recent executions before retrying.
- Main workflow unchanged/inactive; do not publish the divergent Product Indexer draft.

## Latest checkpoint — T-304–T-305 (2026-10-16)

- **T-304 / Execution 2649 — PASS:** active Product route converted string `Product_ID=" 1015 "` to exact numeric 1015; one result, no upsert.
- **T-305 / Execution 2651 — PASS:** active Service route converted string `Service_ID=" 2048 "` to exact numeric 2048; one result, no upsert. Evidence: `backups/product_indexer_t305_active_string_service_id_execution2651_2026-10-16.json`.
- Both explicit `mode=search`; active version `38f32a65-5c5e-456c-b565-893d197fc7e6` unchanged, draft unpublished, main workflow unchanged.
- **T-306 next:** test Persian-digit string Product_ID normalization, which is a separate input representation from ASCII numeric strings.

## Active checkpoint — T-304–T-305 (2026-10-16)

- **T-304 / Execution 2649 — PASS (active Product):** string `Product_ID=" 1015 "` normalized to numeric exact ID 1015; one product returned; Qdrant upsert absent. Evidence: `backups/product_indexer_t304_active_string_product_id_execution2649_2026-10-16.json`.
- **T-305 — planned:** same exact-ID string normalization for Service_ID with surrounding whitespace, explicit `mode=search`; verify one result and no upsert.
- Active version `38f32a65-5c5e-456c-b565-893d197fc7e6`; draft `bd050675-c316-4084-aebf-480bf446ae15`. Main workflow remains unchanged/inactive.
