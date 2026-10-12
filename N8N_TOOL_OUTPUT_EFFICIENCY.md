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

## Current known checkpoint after T-130-SP — updated 2026-10-12

- Workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS`, cleanup version `f6b28405-14e3-4be8-af97-a5500193ff7a`, updatedAt `2026-10-12T15:03:09.084Z`, 71 nodes, `active=false`, `activeVersionId=null`, `triggerCount=0`.
- Post-cleanup read-back: `TEMP Caller Test Trigger` and `TEMP Caller Test Input` disabled; exact original TEMP input code restored; TEMP Input -> Identify Business restored; Response Guard has no outgoing connection. Legacy warnings on `Edit Fields` and `Parse Validator Output` were not modified.
- T-124 / 2405 PASS (partial-field disclosure); T-125 / 2406 FAIL (unsupported page-count question under partial service); T-126 / 2407 PASS control (same case with full retrieval); T-127 / 2408 PASS after one CRM Question Prioritizer prompt-only fix.
- T-128 / 2409 PASS WITH LIMITATIONS and T-129 / 2410 PASS: multi-product Price attribution and suppression of redundant generic `product_price` over product-specific unresolved entries.
- T-130 / 2412 PASS, 13 checks: two products with complementary missing Price/Inventory fields; correct association retained, no generic price/availability duplicates.
- T-130-SP / 2414 PASS, 9 checks: stored synthetic T-120 single-product case (one record, Price=null, required product retrieval partial). Writer output contract said complete/covered; Guard corrected to `unable_to_verify`, `covered_requests=[]`, one standard `product_price` unresolved, `review_required`. No unrelated question or invented price/currency.
- T-131 / 2413 PASS, 11 checks: exact G2 vs distinct G2 Pro price attribution.
- T-132 read-only graph audit found Request Validator has no output edge while Parse Validator Output has no input edge and feeds Merge2. Keep this orchestration concern separate/unpatched; it is not proof by itself of architectural insufficiency.
- Snapshot paths: `backups/bale_crm_2_t129_postcleanup_verified_preT130_2026-10-12.json` (verified baseline), `backups/bale_crm_2_t130_sp_execution2414_postcleanup_2026-10-12.json` (verified final state).
- Next: T-133 conflicting source values for one requested product/attribute. Use selected node names, synthetic envelope and one controlled mutation; read-back after cleanup. Do not print full execution/workflow JSON or touch real retrieval/send nodes.
