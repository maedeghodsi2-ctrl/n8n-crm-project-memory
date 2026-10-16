## Latest checkpoint — T-304–T-307 (2026-10-16)

- **T-304 / Execution 2649 — PASS:** active Product_ID `" 1015 "` normalized to 1015; one result; no upsert.
- **T-305 / Execution 2651 — PASS:** active Service_ID `" 2048 "` normalized to 2048; one result; no upsert.
- **T-306 / Execution 2654 — diagnostic FAIL:** active Loader leaves Persian digit `Product_ID="۱۰۱۵"` as string; result count 0; no upsert. Prepatch draft snapshot: `backups/product_indexer_t306_draft_id_normalization_prepatch_2026-10-16.json`.
- **T-307 / Execution 2655 — PASS (expected zero):** Product_ID=1015 and car=Peugeot 206 were both emitted as Qdrant `must` conditions; conflicting pair returned zero and no upsert. Evidence: `backups/product_indexer_t307_conflicting_product_car_filters_execution2655_2026-10-16.json`.
- One more execution (2656) appeared during run-history reconciliation with an inventory-range filter, but no corresponding predeclared test was present in the checkpoint read; it is not counted under T-307 here.
- **Next:** targeted draft-only normalization of Persian/Arabic-Indic digits in `addRecordIdFilter`, after snapshot; same-input corrective retest. Do not publish draft.

