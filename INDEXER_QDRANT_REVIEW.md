# Product Indexer / Qdrant Review — 2026-10-11

## Scope and live IDs
- Product Indexer: `HWl3w4iMas70Owsq`
- Product Lookup: `Sos2bwKzNFh1Bnoq`
- Service Lookup: `gONgzHHGqdCHDDge`
- Service Indexer: `mEad1xwhDxR63Mmg` (inactive)
- Main workflow: `bale_crm 2` / `5JoiNHqrA5YFLnYS`

## Trigger and routing findings
Product Indexer currently reports `active=true`, draft version `03fdb420-b7e7-425f-a3ea-3256cfdb0a4c`, active version `38f32a65-5c5e-456c-b565-893d197fc7e6`, 15 draft nodes and 3 webhook triggers. Active and draft differ in four node parameters: `Default Data Loader1`, `HTTP Qdrant1`, `Product Search Webhook`, and `Service Search Webhook`. Therefore the draft's current configuration is not what the active version is serving.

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
