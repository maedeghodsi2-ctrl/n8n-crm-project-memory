## Active checkpoint — T-304–T-305 (2026-10-16)

- **T-304 / Execution 2649 — PASS (active Product):** string `Product_ID=" 1015 "` normalized to numeric exact ID 1015; one product returned; Qdrant upsert absent. Evidence: `backups/product_indexer_t304_active_string_product_id_execution2649_2026-10-16.json`.
- **T-305 — planned:** same exact-ID string normalization for Service_ID with surrounding whitespace, explicit `mode=search`; verify one result and no upsert.
- Active version `38f32a65-5c5e-456c-b565-893d197fc7e6`; draft `bd050675-c316-4084-aebf-480bf446ae15`. Main workflow remains unchanged/inactive.
