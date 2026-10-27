# T-414 — Indexer Route-Policy Candidate (Synthetic No I/O)

**Date:** 2026-10-27  
**Status:** PASS_SCOPED_N8N_NO_IO_INDEXER_ROUTE_POLICY_CANDIDATE  
**Accepted execution:** 3284

## Harness and result

- Workflow: [CRM T-414 Indexer Route Policy Candidate — Synthetic No I/O](https://desktop-60tp8ff.tail10f800.ts.net/workflow/hzJcfkC3iYp7UgbM)
- ID: `hzJcfkC3iYp7UgbM`; version `e8920290-9e93-4830-a394-9c1e951e53db`.
- Exactly two nodes: Manual Trigger and Code. Post-run read-back: inactive/unpublished, two nodes, no credentials and no HTTP/Qdrant/Sheets/sender I/O nodes.
- Execution 3284 SUCCESS, **18/18 cases PASS; 36/36 assertions PASS**.

## Behaviors covered

The candidate keeps query routes and ingestion authorization as separate server-defined policies.

- Query-only Product/Service routes reject missing or unsupported mode, `mode=index`, conflicting `mode/operation`, caller domain/collection overrides, empty query, malformed filters and invalid numeric filters.
- Valid product/service search produces the configured collection, preserves the query, and normalizes Persian/Arabic-Indic numeric record IDs to numeric payload IDs.
- A separate ingestion policy rejects missing index mode, unapproved source, or absent authorization. Its approved synthetic fixture returns only an index envelope; it does not write to Qdrant.

## What this does not do

T-414 is a **candidate policy test**, not a fix to the active `Product Indexer`, not an HTTP/Webhook endpoint test and not proof of live Qdrant filter behavior. The synthetic authorized-source ID is not a production approval. The active 13-node version and divergent 15-node draft remain unchanged and unpublished status remains as recorded.

## Next gate

Use T-414 alongside T-413 to prepare a narrowly reviewed candidate from the **active version**, ensuring that the three live webhook entry points receive server-derived route policies, that search can never select an upsert path, and that any ingestion route requires an explicitly authorized source. Before any publication decision, prove route-connection parity, test the actual candidate webhook boundary without connecting Qdrant, and read back the complete active/draft diff. Do not publish the existing divergent draft and do not execute `mode=index` while testing answer logic.


## Reproducible candidate source

- Code-node source from the final inactive/unpublished harness: [tests/t414_indexer_route_policy_candidate.js](../tests/t414_indexer_route_policy_candidate.js).
