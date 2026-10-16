## Latest checkpoint — T-306 Persian-digit ID correction passes in draft (2026-10-16)

- Active-version baseline Execution 2654 remains a diagnostic fail: `Product_ID="۱۰۱۵"` stayed a string and returned zero records; Qdrant upsert did not run.
- **Corrective retest T-306 / Execution 2661 — PASS on draft/manual mode.** A narrow change in `Default Data Loader1.addRecordIdFilter` converts Persian and Arabic-Indic digit characters to ASCII before numeric coercion. Same input now emits numeric `Product_ID=1015`, returns exactly one `فیلتر روغن 405` record, and parser count=1; `HTTP Qdrant1` absent.
- Draft version moved from `bd050675-c316-4084-aebf-480bf446ae15` to `409272f2-39c5-4dca-a3a8-154cd040533f`; **active version remains** `38f32a65-5c5e-456c-b565-893d197fc7e6`. Evidence: `backups/product_indexer_t306_persian_id_corrective_retest_execution2654_2661_2026-10-16.json`; prepatch full snapshot: `backups/product_indexer_t306_draft_id_normalization_prepatch_2026-10-16.json`.
- Release boundary unchanged: do not publish the divergent draft; main `bale_crm 2` remains unchanged/inactive. No writes or messages.

## Latest checkpoint — T-307 conflict-filter control; T-306 ID locale gap (2026-10-16)

- **T-307 / Execution 2655 — PASS (expected empty):** explicit `mode=search`, Product_ID=1015 **and** Car=Peugeot 206. Loader preserved both exact conditions under Qdrant `must`; the contradictory product/car pair returned count 0, parser count 0, and `HTTP Qdrant1` was absent. This proves the active route does not silently drop one of these two exact filters. Evidence: `backups/product_indexer_t307_conflicting_product_car_filters_execution2655_2026-10-16.json`.
- **T-306 / Execution 2654 — diagnostic FAIL retained:** Persian-digit `Product_ID="۱۰۱۵"` stayed a string exact match and returned no results. Evidence: `backups/product_indexer_t306_active_persian_digit_product_id_execution2654_2026-10-16.json`.
- **Prepatch snapshot for the narrow draft correction:** `backups/product_indexer_t306_draft_id_normalization_prepatch_2026-10-16.json`. Next step is to normalize Persian/Arabic-Indic digits in the existing `addRecordIdFilter` function only, test the exact T-306 input on draft/manual mode, and verify one result plus no Qdrant upsert.
- **No release:** Product Indexer draft `bd050675-c316-4084-aebf-480bf446ae15` differs from active `38f32a65-5c5e-456c-b565-893d197fc7e6` including its PUT/upsert mapping/URL and graph routing; do not publish. Main `bale_crm 2` remains inactive/unpublished and unchanged. R-276 remains PARTIAL; R-278 remains BLOCKED.

## Latest checkpoint — active webhook paths tested and draft release boundary (2026-10-16)

- Active Product Indexer `38f32a65-5c5e-456c-b565-893d197fc7e6`: T-297/T-301 verified Product live search and Product_ID exact match; T-300/T-302 verified Service live search and Service_ID exact match. T-298/T-299/T-303 rejected blank query, unsupported domain and malformed numeric filter before HTTP. All successful search tests confirmed `HTTP Qdrant1` was absent from runData.
- Draft `bd050675-c316-4084-aebf-480bf446ae15` differs from active in four shared-node parameter sets plus two draft-only validator nodes and their routing. `Default Data Loader1` code differs; `HTTP Qdrant1` PUT URL/body differs; both search webhooks' response settings differ. Full compact delta: `backups/product_indexer_active_vs_draft_delta_audit_2026-10-16.json`.
- **Do not publish the draft just to deploy T-295's regex correction.** The change would also promote a different PUT/upsert mapping/body and graph routes. Active-version missing-mode/index behavior is NOT_TESTED because it could write points.
- The active loader defaults to `index` when both mode and operation are absent. Search calls in this checkpoint explicitly used `mode=search`. The main workflow remains outside execution and unchanged.

# Product Indexer / Qdrant Review — 2026-10-11

## Scope and live IDs
- Product Indexer: `HWl3w4iMas70Owsq`
- Product Lookup: `Sos2bwKzNFh1Bnoq`
- Service Lookup: `gONgzHHGqdCHDDge`
- Service Indexer: `mEad1xwhDxR63Mmg` (inactive)
- Main workflow: `bale_crm 2` / `5JoiNHqrA5YFLnYS`

## Trigger and routing findings
Product Indexer currently reports `active=true`, draft version `03fdb420-b7e7-425f-a3ea-3256cfdb0a4c`, active version `38f32a65-5c5e-456c-b565-893d197fc7e6`, 15 draft nodes and 3 webhook triggers. Active and draft differ in four shared-node parameter sets (`Default Data Loader1`, `HTTP Qdrant1`, `Product Search Webhook`, and `Service Search Webhook`), plus two draft-only validator nodes and their routing edges. Therefore the draft's current configuration is not what the active version is serving.

- `Product Lookup` calls `https://desktop-60tp8ff.tail10f800.ts.net/webhook/product-search`.
- `Service Lookup` calls `https://desktop-60tp8ff.tail10f800.ts.net/webhook/service-search`.
- Both webhooks feed `Default Data Loader1`; the loader can output either `operation=search` or `operation=index`.
- A legacy UUID webhook (`041989bd-549c-4673-a845-88b9c12f4a87`) also feeds the loader. No reference to this path was found in the n8n workflows available to MCP, but this does not rule out an external indexing client. The same path appears on the inactive Service Indexer; do not activate both with the duplicated path.
- The old manual test path (`When clicking ‘Execute workflow’` → `HTTP Request` → `Get row(s) in sheet`) is disabled.
- The Product/Service search webhooks are live lookup dependencies, not test-only inputs. Do not delete/disable them unless their callers are moved first.

## Draft-only change performed
Two deterministic Code nodes were added to the Product Indexer draft:
- `Validate Product Search Request`: rejects requests unless `mode=search`, domain is product, and query is non-empty.
- `Validate Service Search Request`: rejects requests unless `mode=search`, domain is service, and query is non-empty.

They sit between the corresponding Webhook and `Default Data Loader1`. Schema validation passed. No execution was run because the active workflow routes to real Qdrant/Gemini services. No publish occurred; the active version remains unchanged, so these guards are not yet serving production.

## Security issues requiring action before publishing
1. **Webhook authentication is currently unset** on all three Product Indexer webhooks. A recorded request contained a Tailscale Funnel marker, confirming requests are arriving through that externally reachable route. The loader defines `mode = p.mode || p.operation || "index"`. Without an auth boundary and route-level restrictions, a public request may use the index route and reach Qdrant upsert.
2. **Inline Gemini key:** the `HTTP Gemini` node stores an `x-goog-api-key` value directly in the node parameters. It is deliberately not reproduced here. Revoke/rotate that key now and migrate to a protected credential-based configuration. Do not paste keys into chat.
3. **Qdrant API:** the node uses the supported Qdrant REST API at `http://host.docker.internal:6333`, including `POST /collections/:name/points/search` and `PUT /collections/:name/points`. Current requests have no Qdrant auth header. HTTP is not inherently wrong for a trusted local container network, but Qdrant self-hosted deployments are not secure by default: verify interface binding and host firewall, and add authentication/TLS when traffic crosses a network or might be reached by untrusted clients.
4. **Version mismatch:** active version uses a hardcoded `products` collection in `HTTP Qdrant1`, while the draft uses the dynamically selected collection from the loader. The active loader and draft loader also differ. Do not claim the draft's service indexing/upsert adjustments are live until a separately authorized publication and regression test.
5. **Legacy UUID endpoint:** no internal caller was found in available workflows; do not disable it until external use is excluded, or require authentication if it remains the data-ingestion entry point.

## Safe next steps
- Rotate/revoke the inline Gemini API key and remove inline secrets from the workflow.
- Create/assign webhook authentication through n8n Credentials; pass credentials from lookup clients securely.
- Confirm whether the UUID webhook is an external index-ingest endpoint.
- Verify Qdrant network binding/firewall/auth/TLS.
- Then review and test the guarded draft with a separately scoped test. Do not publish/activate without explicit authorization.

## Official references
- Qdrant security: https://qdrant.tech/documentation/security/
- Qdrant point upsert REST API: https://api.qdrant.tech/api-reference/points/upsert-points
- Gemini API key security: https://ai.google.dev/gemini-api/docs/api-key
- n8n HTTP Request credentials: https://docs.n8n.io/integrations/builtin/credentials/httprequest
