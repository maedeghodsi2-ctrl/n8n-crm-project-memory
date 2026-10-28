# T-417 — Active-Indexer Route-Graph Candidate (Created, Runtime Test Not Verified)

**Date:** 2026-10-28  
**Status:** VALIDATED_CANDIDATE_GRAPH_RUNTIME_TEST_BLOCKED_BY_MCP_CONNECTION

## Candidate workflow

- Workflow: [CRM T-417 Active Indexer Route Graph — No I/O](https://desktop-60tp8ff.tail10f800.ts.net/workflow/SKpifO3CrybYwciz)
- ID: `SKpifO3CrybYwciz`; version at last pre-test read-back: `4343bc28-ee76-4c93-9a1e-612fb1849cb2`.
- Last confirmed state **before** attempting its test: inactive/unpublished, 13 nodes, no credentials, no HTTP/Google Sheets/Qdrant/embedding/sender nodes.
- Graph: three synthetic Webhook triggers with test-only paths → three fixed route taggers → shared server route guard → IF gate → exact active Loader code body → operation Switch → search/index Code sentinels. Rejected input goes to a Code-only rejection sentinel.

## Execution status

The batch test call returned an MCP `UNAVAILABLE / Connection failed` error before an execution ID was returned. Subsequent workflow/execution read-back calls also returned the same connection error. Therefore **no accepted runtime result is claimed, and post-attempt workflow state is not yet re-verified**. The graph had no external-I/O nodes at its last confirmed read-back, but post-run state still requires verification.

## Next action

When n8n read-only access recovers, inspect execution history first, then run pinned synthetic route cases one at a time. Verify valid product/service searches reach the search sentinel; invalid/missing mode, `index`, conflict, route/domain/collection override and bad query reach only the rejection sentinel; rejected paths never run the Loader or index sentinel; and the workflow remains inactive/unpublished with no credentials/I/O nodes.

This candidate has not modified the production Product Indexer or `bale_crm 2`.
