# NEXT ACTION — secure Indexer endpoints and API key before runtime tests

## Current live state
- Main workflow `bale_crm 2`: ID `5JoiNHqrA5YFLnYS`, versionId `c1b1416a-b68c-4009-bdf0-1848a0bf1102`, 71 nodes, inactive/unpublished, no active version, no production trigger.
- Product Indexer: ID `HWl3w4iMas70Owsq`, draft versionId `03fdb420-b7e7-425f-a3ea-3256cfdb0a4c`, active=true but activeVersionId=`38f32a65-5c5e-456c-b565-893d197fc7e6`; draft and active differ in four nodes. Two draft-only search validators have been added; they are not yet serving the active version.
- Product/Service Lookup endpoints call the Product Indexer `product-search` and `service-search` webhooks.
- Main workflow scaffold: schema validation PASS for 21 new nodes; runtime T-085 is still unrun; all six new Groq credentials are unassigned.
- Backup of restored main before-state: `backups/bale_crm_2_live_pre_recovery_49nodes_2026-10-11.json`.
- Indexer draft/active audit snapshot: `backups/product_indexer_draft_search_guards_2026-10-11.json`.

## Immediate priority
1. **Rotate/revoke the inline Gemini API key** present in the Product Indexer `HTTP Gemini` header. Do not paste any key in chat. Then replace the inline header with a secure credential-based setup.
2. Configure authentication for the Product Indexer webhooks before publishing a guarded version. The recorded request uses Tailscale Funnel, and the current node settings are unauthenticated. The shared loader defaults to indexing when mode/operation is absent, so search endpoints must remain query-only. The extra UUID webhook appears unreferenced by workflows available to MCP but may be an external ingestion path; do not disable it until external use is ruled out or it is authenticated.
3. Verify Qdrant's network binding/firewall. Current HTTP REST requests to `host.docker.internal:6333` work without an auth header; confirm Qdrant isn't externally reachable. For production/multi-host, configure Qdrant authentication and TLS.

## After security decisions
- Get explicit approval before publishing Product Indexer changes; never publish/activate automatically.
- Assign credentials to the six new Groq model nodes in `bale_crm 2` via n8n Credentials; don't paste secrets in chat.
- Then execute one controlled draft-only test as T-085 and record actual token usage if provided (otherwise label character counts as proxy), latency, errors and Agent outputs.
- Only after answer-system behavior passes should customer-sheet writeback be designed against the real sheet schema.

## Scope and safety
- No outbound Bale path, no real message sent.
- No writes to Google Sheets, Qdrant or CRM in this checkpoint.
- Survey and proactive follow-up/lifecycle messaging remain a later phase.
- The existing Product/Service search endpoints cannot be deleted as test nodes: the lookup subworkflows actively reference them.
