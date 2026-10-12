# n8n Tool Output Efficiency and Session Recovery Rules

Purpose: keep long n8n/CRM work reliable across ChatGPT sessions, prevent avoidable output overload, and make each step easier to verify. This is an operating rule for every future chat working on this project.

## Mandatory rule: return only the useful slice

**Do not print a full workflow, full execution JSON, or full session log by default.** Inspect the needed data inside the tool-orchestration call and return a short summary containing only the fields required for the next decision.

### 1. Read workflows narrowly
- For a live workflow read, report only: workflow ID/name, `versionId`, `updatedAt`, node count, `active`, `activeVersionId`, `triggerCount`.
- For each relevant node, return only its name, type, disabled state, and the exact parameter fields under review. Do not echo all node parameters if only one prompt or code field matters.
- Return connections only for the relevant source/target nodes (especially the TEMP test input route and Response Guard outgoing connection).
- Do not output the full workflow JSON to the chat. A server call may need to fetch it internally, but the orchestration layer must select and summarize fields before returning the result.

### 2. Read executions narrowly
- Use `get_execution` with `includeData=true`, `truncateData=1`, and `nodeNames` restricted to the few answer-path nodes being evaluated, where supported.
- Return only execution ID/status, start/stop time when relevant, last node executed, selected node statuses, and the fields needed to judge the case: answer text, answer_status, covered/unresolved requests, selected evidence IDs/fields, Guard status/checks/diagnostics.
- Never serialize the entire `resultData.runData` tree. Extract and return a compact node-by-node summary.
- Poll only when execution is actually running. Bound retries; do not repeat broad execution searches in every step when the execution ID is already known.

### 3. Keep GitHub reads targeted
- Fetch only the files needed for the current step. Return blob SHA, relevant matched lines, and short excerpts; do not print complete `SESSION_LOG.md` or entire design documents.
- For edits, re-fetch the target file and current SHA immediately before writing. Change only the intended sections and report commit SHA plus a compact verification summary.
- Store the durable technical details in GitHub, not in huge chat outputs. The next chat should read `CURRENT_STATE.md`, `NEXT_ACTION.md`, `SESSION_COORDINATION.md`, this file, and only the relevant test/design section.

### 4. Use targeted snapshots
- Default snapshot: workflow safety metadata plus exact nodes/parameters/connections being changed and the TEMP harness state. Mark it clearly as a targeted snapshot, not a full workflow export.
- Capture full workflow exports only when a structural, multi-node change or reliable full rollback genuinely requires them, and only after sanitizing secrets and unrelated execution/customer data.
- Never reconstruct or invent a snapshot from memory. Use exact live values or a previously saved snapshot.
- Compare parameter values/anchors or use exact saved content internally; do not print long prompts/code unless a specific excerpt is necessary to diagnose a failure.

### 5. Keep each tool step small and bounded
- One tool-orchestration call should do one bounded job: read/preflight, snapshot, patch/validate, execute, inspect result, or cleanup/read-back. Avoid a single long call combining unrelated edits, multiple tests, and documentation updates.
- Prefer targeted summaries under roughly 1–3 KB of returned text. If more is needed, return a concise finding and inspect the next field separately.
- Parallelize only a small number of independent short reads. Do not fan out many full workflow/execution/document fetches.
- After every successful mutation, perform an immediate targeted read-back of the changed fields and safety invariants.
- If a tool call times out, the write may or may not have completed. Do not blindly replay it. First re-read current version and relevant fields, then decide the smallest corrective action.

### 6. Preserve the test-safety protocol
- Before any mutation, freshly verify the live version, inactive/unpublished state, TEMP node code/disabled states and current route, and Response Guard's disconnected send route.
- Use one synthetic case per execution. Use a static envelope at `Build Answer Context` for answer-layer tests; only test the upstream classifier/retrieval path when that is the explicit target.
- After the run, inspect only relevant answer-path nodes, then clean up in small operations: restore exact original input code, restore original connection, disable TEMP nodes, restore any node parameters from snapshot, and read back those exact properties.
- Never activate/publish the workflow, send a real message, access/write live Sheets/CRM/Qdrant data, or enter the sender path during the answer-system phase.
- Do not declare a test PASS based on runtime success alone. Check the actual answer, request coverage, unresolved items, evidence attribution, and Guard outcome.

### 7. Manage interruptions without losing state
- A “Connection interrupted” / “Message delivery timed out” banner does not by itself identify the failing layer. It may be related to large/long tool outputs, repeated tool calls, ChatGPT response transport, or a backend/MCP connection. Do not assert one cause without evidence.
- Reduce risk by returning a durable result as soon as a bounded milestone is complete, avoiding giant outputs, and keeping the GitHub checkpoint current.
- After an interruption, the next chat must re-read live workflow metadata, relevant node fields, known execution IDs and cleanup state before doing anything. Treat the last GitHub version as *last-known*, not live-verified, until re-read.
- Log failed diagnostic attempts as failures; keep them separate from accepted test results. Do not hide error runs when summarizing the case.
- Keep user-facing updates concise and concrete: what was verified, what failed, current safety state, and the single next action. Avoid repeated progress narration.

## Handoff expectation
At session start, the next chat should:
1. Read `CURRENT_STATE.md`, `NEXT_ACTION.md`, `SESSION_COORDINATION.md`, this file, and only the test/design sections relevant to the next test.
2. Read the current live workflow using a compact returned summary; never dump the whole workflow.
3. Resume at the stated next test, currently T-118 (required `missing_result` with zero candidates), unless a fresh live read shows the checkpoint has changed.
4. Keep Product Indexer, Google Sheets, and sender workflow out of scope until the user explicitly changes priority.


### 8. Ambiguous execute timeout — special rule
- If `execute_workflow` returns a timeout, MCP connection failure, or transport interruption, classify the outcome as **unknown**, not “not executed” and not PASS/FAIL.
- First perform read-only recovery: fetch compact live workflow metadata and the relevant test harness state; then query the newest known execution IDs (`get_execution` by ID where known) and, only if needed, make one small recent-execution search. Inspect start/stop/status/lastNodeExecuted and the targeted answer nodes.
- Do not send the same execution request again until the prior attempt has been ruled out or its result retrieved. If it cannot be resolved, log T-test status as BLOCKED/UNKNOWN, leave the harness untouched except for a state-confirmed safe cleanup, and hand off exact known facts.
- Keep `executionMode=manual`, one synthetic test per execution, and no publish/activation or live sender/data operations. Update GitHub after the bounded recovery milestone rather than returning a giant narrative.


Updated: 2026-10-12

## Mandatory retrieval rules
1. Prefer **targeted reads** over whole-workflow exports. Read metadata plus only named nodes/connections relevant to the current test. Summarize locally: versionId, updatedAt, active/activeVersionId/triggerCount, selected node parameter checks, TEMP harness state/route, Guard outgoing connection.
2. For executions, first search with a small limit (usually 3–6) and the workflow ID. Then retrieve one execution with includeData=true, nodeNames containing only relevant nodes, and truncateData=1 (or 2 only if needed). Never request every node's full input/output by default.
3. If exact full data is needed to build a synthetic payload or restore a node, retrieve only that node/field. Avoid emitting complete workflow JSON or complete execution JSON into the conversation.
4. In functions.exec, transform tool results locally and emit a compact summary. Do not print huge raw MCP payloads. Prefer one logical action per call; avoid parallelizing multiple potentially flaky n8n operations. If a call times out or returns UNAVAILABLE, do not infer whether the mutation/execution happened.
5. After an ambiguous timeout, perform read-only recovery first: (a) workflow metadata + relevant node states, (b) small recent-execution search, (c) targeted execution details. Never blindly repeat execute or update.
6. Use short work segments: preflight/snapshot; one change; read-back; one synthetic run; targeted output inspection; cleanup; final read-back; GitHub checkpoint. Send a concise user-visible checkpoint between segments when useful.
7. Record in GitHub: test ID, execution ID, pass/fail/limitations, relevant node findings, snapshot path/commit, cleanup read-back version, and next action. Never mark unknown/timed-out runs as pass.
8. Before any mutation, verify exact live version and expected node/connection state. If version/state differs from checkpoint, stop and reconcile instead of applying stale changes.
9. Do not publish/activate, send real customer messages, touch Google Sheets, or work on Product Indexer/sender paths unless the user explicitly changes scope.
10. Keep output small but do not omit facts required for safe continuation: current live version, inactive state, exact TEMP node state and route, Guard connection state, last known execution IDs/statuses, current test status, and next action.

## Current known checkpoint after T-120 — updated 2026-10-12

- Workflow: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`.
- LIVE-VERIFIED cleanup: version `e7afdbca-bc88-4e7d-b1c3-6a65c577ba10`, updatedAt `2026-10-12T12:38:19.203Z`, 71 nodes, inactive/unpublished, `activeVersionId=null`, `triggerCount=0`. TEMP Caller Trigger/Input disabled; exact original service-only input and route to `Identify Business` restored; Response Guard disconnected.
- T-119 / Execution 2399 remains PASS (7/7): required product `partial` with matching row and `Inventory=null` now returns unresolved `product_availability`, `answer_status=unable_to_verify`, `covered_requests=[]`, Guard `review_required`.
- T-120 / Execution 2400 is retained as a diagnostic FAIL for noncanonical missing-price identifiers (`price_inquiry`, `price`) and status `partial`. Execution 2401 PASS (8/8) after the targeted Guard fix: product-only required `partial` with a matching row and missing/null Price now returns unresolved `product_price`, no price-only coverage, `answer_status=unable_to_verify` when no facts are covered, and Guard `review_required`.
- T-120 snapshots: `backups/bale_crm_2_t120_preflight_2026-10-12.json`; `backups/bale_crm_2_t120_execution2400_prepatch_2026-10-12.json`; `backups/bale_crm_2_t120_guard_postpatch_pretest_2026-10-12.json`; `backups/bale_crm_2_t120_execution2401_precleanup_2026-10-12.json`; `backups/bale_crm_2_t120_patch_postcleanup_2026-10-12.json`.
- n8n has surfaced existing `DISCONNECTED_NODE` warnings for `Edit Fields` and `Parse Validator Output`; neither was changed and both answer-path test runs completed through Response Guard.
- Next proposed case, not run: T-121, numeric source Price with no declared currency unit; verify the number is preserved, currency is not invented, the missing unit is disclosed, and Guard/status are appropriate.
- Answer System remains incomplete. Keep Product Indexer, Google Sheets and sender paths out of scope; never publish/activate or send real messages in this phase.