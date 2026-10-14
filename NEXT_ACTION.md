# NEXT ACTION — Recover T-236 staging after n8n MCP connection failure

## Status — T-236 BLOCKED; execution and cleanup unconfirmed

The test used a synthetic generic service task with empty filters and no relation/source/default/target values in the message or mission. The Enforcer was isolated through the existing TEMP harness; no model or retrieval/integration node was on the test path.

The manual execute call failed with `UNAVAILABLE: McpServerError: Connection failed` before returning an execution ID. Follow-up live workflow and execution-history reads also failed. Therefore do not assume Execution 2547 did or did not run.

- Last verified version: `5c8fdbfe-4915-4cb8-8ee0-6c2edd0c349b`
- Last verified: 72 nodes / 86 staged edges, inactive/unpublished, TEMP trigger/input enabled, synthetic T-236 code staged, TEMP input → Merge3 input 0 & 1 → Enforcer, Enforcer terminal.
- Last known execution before T-236 attempt: 2546.
- Pre-execution snapshot: `backups/bale_crm_2_t236_preexecution_no_relation_signal_2026-10-14.json`
- Block record: `backups/bale_crm_2_t236_blocked_mcp_connection_2026-10-14.json`

## First action when the connector reconnects

1. Read live `bale_crm 2` (ID `5JoiNHqrA5YFLnYS`) and search its recent executions. Do not repeat execution blindly.
2. If Execution 2547 exists, retrieve its actual input/output. If it does not exist, still clean up the staged harness before deciding whether to retry.
3. Restore the exact T-235 post-cleanup baseline from `backups/bale_crm_2_t235_execution2546_postcleanup_2026-10-14.json`: restore TEMP caller code; disable both TEMP nodes; restore TEMP Caller Test Input → Identify Business; restore If.main ordering; Planner Agent → Merge3 input 1; If → Planner Agent and Merge3; Merge3 → Task Generator Agent → Enforce Configured Relation Filters → Merge4 input 1. Remove TEMP → Merge3 test edges.
4. Verify 72 nodes / 90 connections, exact node/config/connection parity with T-235 baseline (retaining the approved Enforcer patch), TEMP disabled, inactive/unpublished, fail-closed Switch outputs 3/5 intact and Response Guard unchanged. Save the post-cleanup snapshot.
5. Only after clean-state verification, evaluate Execution 2547 if present, or re-stage T-236 from its saved snapshot and repeat it if no execution occurred and the connector is healthy. Before any repeat, re-save a fresh pre-execution snapshot and check execution history again.

Do not alter Enforcer code, prompts, models or mappings for T-236. No real CRM/Sheets/Qdrant I/O, new nodes, external messages, Activate or Publish.
