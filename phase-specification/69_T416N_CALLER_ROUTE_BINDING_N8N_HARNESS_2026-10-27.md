# T-416N — Caller-Shaped Route Binding in Isolated n8n Harness

**Date:** 2026-10-27  
**Status:** PASS_SCOPED_N8N_NO_IO_CALLER_ROUTE_BINDING  
**Accepted execution:** 3329

## Result

**14/14 cases and 28/28 assertions PASS** in an isolated two-node Code-only n8n harness.

- Workflow: [CRM T-416N Compact Caller Route Contract — No I/O](https://desktop-60tp8ff.tail10f800.ts.net/workflow/msByZYHUYfajv6HI)
- ID: `msByZYHUYfajv6HI`; version `9db2f22b-b16a-4e05-9e97-edcc5ed75655`.
- Execution 3329 SUCCESS at 2026-10-27T20:16:05.267Z–20:16:05.537Z.
- Post-run read-back: two nodes, `active=false`, `activeVersionId=null`, no credentials or external-I/O nodes.

## Covered behavior

| Candidate case | Result |
|---|---|
| Product Lookup caller shape includes `lookup_type=service_search` but not domain | Product stays pinned to products |
| Caller attempts domain or collection override | Blocked |
| Missing mode, index on search route, or conflicting operation | Blocked |
| Service route body without explicit domain | Server-side route remains service/services |
| Service route with product-domain override | Blocked |
| Persian / Arabic-Indic product ID filters | Normalized to numeric ID |
| Generic ingestion without explicit index mode | Blocked |
| Ingestion body attempts `auth=true` | Not trusted |
| Unknown source authorization | Blocked |
| Synthetic approved server-side source | Returns in-memory ingestion envelope only; `qdrantWrite=false` |

## Boundaries

This is an **n8n runtime contract test of the candidate logic**, not a live endpoint or production integration test. Route key and trusted authorization are harness arguments representing server-side context, not request-body fields. The synthetic approved source is not a production source approval. No live Webhook, Product Indexer, Qdrant, Google Sheets, CRM or sender was invoked.

Source: [`tests/t416n_compact_caller_route_contract.js`](../tests/t416n_compact_caller_route_contract.js). Result: [`backups/t416n_caller_route_binding_execution3329_2026-10-27.json`](../backups/t416n_caller_route_binding_execution3329_2026-10-27.json).

## Next release gate

Port the tested policy to a narrowly reviewed candidate **based on the active Indexer graph**. The live `product-search` route must be server-bound to product, `service-search` to service, and neither search route may reach an upsert operation. Generic ingestion must remain blocked until the actual caller and trusted authentication/source contract are established. Do not publish the divergent 15-node draft wholesale.
