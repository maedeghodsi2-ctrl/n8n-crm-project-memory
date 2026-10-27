# T-409 — Planner mapper → request-part lineage chain (2026-10-27)

**Status:** `PASS_SCOPED_LOCAL_SYNTHETIC_PLANNER_LINEAGE_CHAIN`  
**Result:** **9/9 chain cases PASS, 0 failures** in an isolated JavaScript execution using the committed T-407 and T-408 candidate functions. No n8n workflow, LLM, live source, network, or external I/O was invoked.

## Evidence
- Chained source: [`tests/t409_planner_lineage_chain.js`](../tests/t409_planner_lineage_chain.js).
- Report: [`backups/t409_planner_lineage_chain_2026-10-27.json`](../backups/t409_planner_lineage_chain_2026-10-27.json).
- Prerequisites: [T-407 lineage validator](../tests/t407_request_part_lineage_contract.js), [T-408 Planner mapper](../tests/t408_planner_to_request_part_mapper_candidate.js).

## What the chain establishes
The candidate mapper can produce a request-part ledger that the candidate lineage validator accepts for a single fact, multiple facts in one assignment, mixed product/service domains, a user-requested part in an optional domain, and an explicitly marked optional enrichment task with no request-part link. It also confirms fail-closed behavior when the current-style Planner assignment lacks requested facts, a configured fact key is unsupported, final context drops a part, or the unrequested-enrichment marker is removed.

## Important contract reconciliation
A task can have no `request_assignment_ids` only when it is explicitly labeled `request_link_status="unrequested_enrichment"` and `user_requested=false`, and only for an optional task. Missing task links without these explicit markers still block. An optional task that maps to a real request assignment is marked `mapped` and `user_requested=true`. This prevents `task_role=optional` from being mistaken for whether the user asked for the answer part.

## Limits / next gate
This is a source-to-source test of synthetic candidates. It does not prove that the main Planner currently generates `requested_parts`, that `supported_fact_keys` exists in current business configuration, or that the LLM extracts every fact from arbitrary language. The live main draft still could not be read because n8n MCP calls failed internally.

Next: retry read-only access to current `bale_crm 2`; if T-406's historical finding still applies, port the reconciled T-407/T-408 chain into a separate inactive/unpublished no-I/O n8n harness. Do not modify the main workflow or any external data/send path before that harness passes and independent DATA-008 / ID-001 gates are resolved.
