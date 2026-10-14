# NEXT ACTION — restore n8n connectivity before retrying T-197

## Immediate state — T-197 is BLOCKED before execution; live baseline is clean (2026-10-14)

- T-196 / Execution 2504 PASS and cleanup/read-back PASS.
- T-197 pretest snapshot: `backups/bale_crm_2_t197_empty_source_name_valid_source_pretest_2026-10-14.json`.
- Two attempts to apply the T-197 fixture returned `UNAVAILABLE: Connection failed`. After each failed request, a fresh live read confirmed the update did not apply. Last confirmed state: version `ad46d033-4acb-4164-b514-9ede9bc62064`, inactive/unpublished, 72 nodes / 90 edges, TEMP nodes disabled, original TEMP code and both original graph edges intact. No T-197 execution was made.
- **Stop all writes while n8n returns connection errors; do not keep retrying.** When connectivity is stable again, read live state, compare with the pretest snapshot, and only then apply the T-197 synthetic fixture once. If the update fails, read again before deciding next action.
- T-197 fixture target remains: required asset_catalog/service_catalog, optional policy_catalog; service_catalog data source has `source_name=""` and `source="synthetic_service_catalog"`; its domain config is fully retrieval-ready but has no `source`. Require valid three-task JSON and `optional_domains=["policy_catalog"]`, with Task Generator output terminal.
- No publication, real customer/CRM/Sheets/Qdrant retrieval, or outbound message.

---

## Immediate blocker — T-197 fixture update returned connection error (2026-10-14)

- T-196 execution 2504 and cleanup are PASS; the full T-196 post-cleanup snapshot exists at `backups/bale_crm_2_t196_execution2504_result_fields_only_postcleanup_2026-10-14.json`.
- A full T-197 pretest snapshot was saved at `backups/bale_crm_2_t197_empty_source_name_valid_source_pretest_2026-10-14.json`.
- The request to apply the T-197 fixture to `5JoiNHqrA5YFLnYS` returned `UNAVAILABLE: Connection failed`. Fresh n8n reads and workflow search also returned connection failures. **The mutation state is unknown and T-197 was not executed. Do not repeat the write blindly and do not execute the workflow.**
- Last confirmed live state before the T-197 write attempt was version `ad46d033-4acb-4164-b514-9ede9bc62064`: inactive/unpublished, 72 nodes / 90 edges; both TEMP nodes disabled; original TEMP code and both original routes restored.
- Next step: read `get_workflow_details` for exactly `5JoiNHqrA5YFLnYS` until a successful fresh read is available. Inspect TEMP Input code/disabled flag, TEMP Input route, Task Generator output route, node count and edge count. If clean baseline still holds, re-capture a fresh pretest snapshot before applying T-197 once. If T-197 fixture was applied, restore the baseline and verify cleanup before anything else. No T-197 execution until exact fixture + terminal Agent + all safety guards are read back.
- Keep `bale_crm` / `AmF6qbmcUcx46BqE` out of scope. Don't publish, activate, access real customer records, run CRM/Sheets/Qdrant lookups, or send a message.

---

## Latest checkpoint — T-196 PASS / Execution 2504; cleanup verified (2026-10-14)

T-196 tested the `result_fields`-only readiness marker. service_catalog had `data_sources.source_name="synthetic_service_catalog"`; its domain config had `result_fields`, `filter_fields`, and `task_types`, but no `source`, `record_id`, or `retrieval`. Actual output was valid JSON with exactly asset_catalog|required, service_catalog|required, policy_catalog|optional and `optional_domains=["policy_catalog"]`. Model and Agent succeeded. Execution was terminal at Task Generator Agent.

Cleanup/read-back PASS: live version `ad46d033-4acb-4164-b514-9ede9bc62064`, inactive/unpublished, zero triggers, 72 nodes / 90 edges, full connections and node objects equal the T-196 pretest snapshot after fixture cleanup. Both TEMP nodes disabled, original code and routes restored, Customer State cap 768, fail-closed Switch outputs 3/5 and disconnected Response Guard preserved. Snapshot: `backups/bale_crm_2_t196_execution2504_result_fields_only_postcleanup_2026-10-14.json`.

## Next action — T-197: empty source_name with valid data_sources.source fallback

Test one distinct property of the source predicate: empty `source_name` must not block a valid `data_sources.service_catalog.source`.
- Planner: required `["asset_catalog","service_catalog"]`; optional `["policy_catalog"]`.
- Fully configure asset_catalog and policy_catalog.
- service_catalog `data_sources` entry must be exactly `{source_name:"", source:"synthetic_service_catalog"}`.
- service_catalog `domain_configs` must include normal readiness metadata (record_id, retrieval, filter_fields, result_fields, task_types), with **no `domain_configs.service_catalog.source`**. This isolates the data_sources.source fallback; the only intentional absence/empty condition is source_name.
- Use the existing TEMP test input; do not add nodes. Keep synthetic fixture and Task Generator output terminal, prompt/systemMessage/model/temperature unchanged.
- Read live state and compare to `backups/bale_crm_2_t196_execution2504_result_fields_only_postcleanup_2026-10-14.json`; save a fresh full pretest snapshot before any mutation. Apply fixture only after checks pass. Read back the exact fixture, wiring, disabled flags, terminal Agent output and protected settings before executing once.
- PASS requires model success and exactly three tasks (asset|required, service|required, policy|optional), valid JSON, `optional_domains=["policy_catalog"]`, last executed node Task Generator Agent.
- If the model call fails due network/TLS/service, record BLOCKED and stop; don't change prompt or architecture. Restore original TEMP code and both original edges, disable both TEMP nodes, verify all 72 nodes / 90 edges and exact pre/post config/connection parity, and save a full post-cleanup snapshot.
- Do not publish/activate; do not access real customer records, CRM, Google Sheets, Qdrant, or send messages.

## Testing-method / layout rule

Do not create new test nodes or reposition nodes unnecessarily. Keep canvas paths tidy; preserve the current user-arranged positions unless a clear crossing/overlap requires a separately logged layout change. Editing Edit Fields and executing a downstream node can traverse upstream customer/business context nodes. Use that pattern only for full-path tests with inputs and side effects safely controlled. For isolated readiness predicates, continue using the existing synthetic TEMP input and terminal Agent output.

---

## Latest checkpoint — T-195 PASS and cleanup verified (Execution 2492; 2026-10-14)

T-190 was confirmed PASS by Execution 2483. T-195's prior Execution 2489 was blocked by Groq TLS; the controlled retry, Execution 2492, succeeded with valid JSON containing exactly three tasks (asset|required, service|required, policy|optional) and `optional_domains=["policy_catalog"]`. The Agent output was terminal; no downstream retrieval ran.

Cleanup is verified from live n8n read-back and a new full snapshot: version `8fb96d51-eb3c-4629-8861-4cd71c01cf66`, inactive/unpublished, 72 nodes / 90 edges, both TEMP nodes disabled, original TEMP code and both original graph paths restored, all connections equal baseline, and functional node settings unchanged. Three canvas positions were manually adjusted by the user and are retained. Snapshot: `backups/bale_crm_2_t195_execution2492_postcleanup_2026-10-14.json`.

## Next action — T-196: result_fields-only readiness marker

Test the third configured-readiness alternative in the deterministic availability predicate, without changing production code or prompt:
- Keep Planner synthetic: required `["asset_catalog","service_catalog"]`; optional `["policy_catalog"]`.
- Keep asset_catalog and policy_catalog fully configured.
- For service_catalog, keep `data_sources.service_catalog.source_name="synthetic_service_catalog"`; in `domain_configs.service_catalog`, provide `result_fields` plus `filter_fields` and `task_types`, but omit `source`, `record_id`, and `retrieval`.
- Use the existing TEMP Input test harness only if needed; don't add nodes. Keep its output terminal at Task Generator Agent by temporarily disconnecting the Agent's normal output. Keep the two TEMP nodes disabled except for the controlled test window. Don't change systemMessage, prompt text, model, temperature, or other parameters.
- Before any write, read live state, compare to `backups/bale_crm_2_t195_execution2492_postcleanup_2026-10-14.json`, and save a fresh pretest snapshot. Read back all fixture fields, paths, disabled flags and terminal Agent output before execution.
- Run once only after the read-back passes. Expected model/Agent result: exactly three tasks (asset|required, service|required, policy|optional), valid JSON, `optional_domains=["policy_catalog"]`, and last executed node Task Generator Agent. If Groq returns a TLS/network/service error, record BLOCKED and stop without prompt or architecture changes.
- Always restore original TEMP code, keep both TEMP nodes disabled, restore `TEMP Caller Test Input → Identify Business` and `Task Generator Agent → Enforce Configured Relation Filters`, then read back all 72 nodes / 90 edges and compare functional settings and connections to the clean snapshot. Save a fresh post-cleanup snapshot only after passing the full comparison.
- **No actual user message, customer data read, CRM/Sheets/Qdrant lookup, send, or publication.** Test the Agent in isolation; changing only Edit Fields and executing downstream may walk upstream context nodes and touch integrations unless those inputs are safely simulated/pinned.
- Canvas organization: avoid node clutter and long crossing edges; do not reposition nodes unless needed, and log any layout-only edits separately.

---

## Latest checkpoint — T-195 projection confirmed, model blocked; cleanup verified (Execution 2489; 2026-10-13)

The captured messages for all three Groq subruns prove that service_catalog passed projection via `domain_configs.service_catalog.retrieval`: `available_domains` contained all three domains and selected roles were asset|required, service|required, policy|optional. All three Groq requests then failed TLS before returning task JSON. Record T-195 as **projection confirmed / end-to-end blocked**, not PASS.

Cleanup/read-back PASS at version `b2de8a35-be17-4e66-a974-f616b4d0fd1f`: 72 nodes / 90 edges, inactive/unpublished; all node configs and edges equal the full pretest baseline. TEMP nodes/code/routes restored; prompt/model and Customer State cap 768 unchanged; fail-closed Switch routes intact, Response Guard disconnected.

## Next action — retry T-195 only after Groq TLS is stable
1. Read live state for `5JoiNHqrA5YFLnYS` and compare against `backups/bale_crm_2_t195_retrieval_only_readiness_pretest_2026-10-13.json`.
2. If clean, save a fresh pretest snapshot and reapply the exact same synthetic fixture: required asset_catalog/service_catalog; optional policy_catalog; source_name nonempty; service config retrieval-only (no record_id, result_fields or config.source).
3. Keep Task Generator output terminal and prompt/model unchanged. Read wiring back before execution.
4. After execution, restore TEMP code/disabled flags/permanent edges, verify exact 72-node/90-edge baseline, and save a post-cleanup snapshot.
5. Require a valid three-task JSON output and `optional_domains=["policy_catalog"]` to close T-195. If all three Groq subruns fail TLS again, stop and keep T-195 blocked. Do not start T-196 or alter predicate/prompt to address the network error.


## Latest checkpoint — T-186 required/optional overlap precedence passed (Execution 2478; 2026-10-13)

- **Scope:** only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; the legacy workflow `bale_crm` / `AmF6qbmcUcx46BqE` remains out of scope.
- **T-178 / Execution 2470 — PASS:** when `Name` was the only allowed filter, `Category` was excluded from filters while the category meaning remained in mission.
- **T-184 / Execution 2476 — PASS:** two optional domains appeared in `optional_domains` in matching task order.
- **T-185 / Execution 2477 — PASS:** duplicate optional names in Planner output were normalized to unique tasks/domains.
- **T-186 / Execution 2478 — PASS:** synthetic Planner arrays overlapped: required `["asset_catalog","help_catalog"]`; optional `["help_catalog","policy_catalog"]`. The input projection produced unique `selected_domains` with help_catalog assigned `required` (required wins), and policy_catalog assigned `optional`. The Agent emitted exactly three tasks: asset_catalog|required / Name “دفتر آبی A5”; help_catalog|required / Name “ارسال فوری”; policy_catalog|optional / Name “بازگشت کالا”. Top-level `optional_domains` was exactly `["policy_catalog"]`. Output JSON was valid; no error.
- Execution 2478 ran 2026-10-13T14:26:26.727Z–14:26:30.226Z (3,499 ms), Task Generator Agent runtime 3,499 ms at workflow scope; model call 2,697 ms, 1,049 prompt tokens / 638 completion tokens. Last executed node: Task Generator Agent. Only TEMP Caller Test Input, Task Generator Agent, and Groq Chat Model2 ran.
- **T-186 snapshots:** `backups/bale_crm_2_t186_required_optional_overlap_pretest_2026-10-13.json`; `backups/bale_crm_2_t186_execution2478_overlap_precleanup_2026-10-13.json`; `backups/bale_crm_2_t186_execution2478_overlap_postcleanup_2026-10-13.json`.
- **Current live post-cleanup state:** version `7bdaa2dc-b5ce-4d4e-b734-c2dda809fae0`, updated `2026-10-13T14:27:21.276Z`, 72 nodes, inactive/unpublished, `activeVersionId=null`, zero triggers. All 90 graph edges match the pretest snapshot exactly (no missing/extra). TEMP nodes are disabled; original TEMP Input code and `TEMP Caller Test Input → Identify Business` route are restored; `Merge3 → Task Generator Agent → Enforce Configured Relation Filters` is restored. Task Generator Agent prompt/parameters and model match pretest; systemMessage remains 2,941 characters; model `openai/gpt-oss-120b`, temperature 0.1, no dedicated token cap. Customer State `maxTokensToSample=768` preserved. Switch outputs 3 and 5 remain fail-closed to `Unsupported Domain Lookup`; Response Guard has no sender connection.
- **Transient connection note:** two early T-186 update attempts returned connection errors, and the intervening fresh read verified that no mutation had been committed. A later live read succeeded, the controlled update was applied, its fixture/wiring read-back passed, and only then Execution 2478 was started. Final cleanup and read-back passed. Do not treat the early connection errors as an executed test.
- No real customer data, live lookup, Sheets/CRM/Qdrant I/O, outbound message, publication or activation occurred.
- **Next: T-187 — unconfigured selected-domain omission.** Use a generic synthetic fixture where required domains include `asset_catalog` and an unavailable `ghost_catalog`, and optional domains include `policy_catalog` and `ghost_catalog`. Configure only asset_catalog and policy_catalog. Verify the input projection omits ghost_catalog before the Agent call, retains the two configured domains/roles, emits exactly two tasks, and returns `optional_domains=["policy_catalog"]`. Keep prompt/model/config behavior fixed except for the synthetic fixture; terminal output only.

## Historical checkpoint — T-161 read-only scope and routing audit (2026-10-13)## Historical checkpoint — T-161 read-only scope and routing audit (2026-10-13)## Historical checkpoint — T-161 read-only scope and routing audit (2026-10-13)## Historical checkpoint — T-161 read-only scope and routing audit (2026-10-13)## Historical checkpoint — T-161 read-only scope and routing audit (2026-10-13)

- **Scope correction from user:** `bale_crm` / `AmF6qbmcUcx46BqE` is a legacy workflow and is explicitly out of scope. Do not request MCP access to it, inspect it, activate it or publish it. All remaining work is on `bale_crm 2` / `5JoiNHqrA5YFLnYS`.
- **Current live target read-back:** version `263c2b57-d714-43ec-8785-77b82abf85f0`, updatedAt `2026-10-13T09:03:21.987Z`, 71 nodes, inactive/unpublished, `activeVersionId=null`, `triggerCount=0`. TEMP Caller Test Trigger/Input remain disabled; Response Guard has no outgoing connection, as final sending is deferred. No workflow mutation/execution occurred during T-161.
- **Answer-generation subgraph evidence:** T-158 synthetic regression suite passed mixed-domain response (Execution 2449, 25/25) and missing requested field (Execution 2451, 17/17). Execution 2450 passed the truncated-product assertions (25/25) with the expected `partial` answer and `review_required` Guard for incomplete coverage. This validates key answer-layer behaviors; it does not prove the full upstream runtime path.
- **T-159 validator tests:** Execution 2452 passed the direct-reply decision; Execution 2453 passed the planner decision through Request Validator → Parse Validator Output → Merge2 → If. Both intentionally stopped before Planner Agent/retrieval.
- **T-161 static graph result:** a graph path exists from Request Validator through the answer nodes to Response Guard, and a graph path exists from If via planner/task construction and the Product Lookup branch to Response Guard. This was a topology/read-only check, not an end-to-end execution.
- **Confirmed routing gap:** Switch has a `technical_specs` condition at output index 3, but output 3 has no outgoing main connection. Build Final Tasks can set `execution_route=technical_specs`; Knowledge Builder also declares `technical_specs`, but the route has no lookup target. Do not guess-connect it to Product Lookup. Other configured generic domains also need an explicit routing contract before generic end-to-end claims.
- **T-161 audit record:** `backups/bale_crm_2_t161_readonly_scope_and_routing_audit_2026-10-13.json`.
- **Safety:** no Sheets reads/writes, CRM/Qdrant I/O, external retrieval, outbound messages, publishing, activating, or workflow edits during T-161.
- **Next action:** continue only on `bale_crm 2`. Define and test the lookup contract for `technical_specs` and any intended generic domains before changing routing; then run a synthetic planner-to-Response-Guard validation with lookup outputs mocked. Keep real input-channel and sender wiring deferred.

## Historical checkpoint — T-160 read-only currency and entrypoint audit (2026-10-13)

- **Latest live target workflow:** bale_crm 2 / 5JoiNHqrA5YFLnYS, version 263c2b57-d714-43ec-8785-77b82abf85f0, updatedAt 2026-10-13T09:03:21.987Z, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0.
- **T-159 remains verified:** permanent edge Request Validator output 0 → Parse Validator Output input 0 is present. Executions 2452 and 2453 passed isolated direct_reply and planner decision branches; neither ran Planner Agent, retrieval or external paths. Both TEMP nodes are disabled, original TEMP input code/route restored, and final post-cleanup snapshots are recorded.
- **Currency fallback audit:** historical Execution 2287 output from Load Business Profile did not contain a price_currency_unit key. Build Business Profile added تومان through the A001-only fallback. T-088 report says the fallback was explicitly approved for the pilot and Business_Config_Master was not written. Removing it now would regress the existing A001 pilot path; do not remove it until an authoritative config/schema change establishes the explicit field and value. The live Sheet was not read or changed during T-160.
- **Production entrypoint audit:** workflow search returned another candidate named bale_crm (ID AmF6qbmcUcx46BqE, inactive, triggerCount=1), but get_workflow_details was denied because that workflow is not available in MCP. It is not proven to call bale_crm 2. The target workflow itself has zero triggers, and no normal production entrypoint is verified.
- **T-160 report:** backups/bale_crm_2_t160_readonly_currency_and_entrypoint_audit_2026-10-13.json.
- **Safety:** no T-160 workflow mutation or execution; no live Sheets reads/writes, CRM/Qdrant I/O, external retrieval, outbound messages, publication or activation.
- **Next action (superseded by T-161):** the user clarified that `bale_crm` is a legacy workflow and out of scope. Do not request or enable MCP access to it; continue only on `bale_crm 2`. Keep the A001 currency fallback unchanged pending authoritative configuration evidence.

## Historical checkpoint — T-159 validator/parser edge repair and isolated branch tests (2026-10-13)

- The missing edge Request Validator → Parse Validator Output was added after a successful synthetic test. Execution 2452 passed direct_reply/casual_message; Execution 2453 passed planner/business_request through Parser, Merge2 and If.
- Only the single permanent connection was added. Final read-back found no node parameter changes, both TEMP nodes disabled and restored, permanent edge retained, workflow inactive/unpublished, and no live retrieval/integrations executed.
- Snapshots: backups/bale_crm_2_t159_validator_branch_pretest_2026-10-13.json; backups/bale_crm_2_t159_execution2452_precleanup_2026-10-13.json / backups/bale_crm_2_t159_execution2452_postcleanup_2026-10-13.json; backups/bale_crm_2_t159_validator_edge_postpatch_2026-10-13.json; backups/bale_crm_2_t159_planner_branch_pretest_2026-10-13.json; backups/bale_crm_2_t159_planner_branch_execution2453_precleanup_2026-10-13.json / backups/bale_crm_2_t159_planner_branch_execution2453_postcleanup_2026-10-13.json

## Historical checkpoint — T-157 / requested-field completeness and regressions (Executions 2446–2448, 2026-10-13)

- Execution 2446 passed all 15 missing-field assertions: absent `Instructor_Name` stayed unresolved, no name was invented, exact evidence was retained, Guard passed.
- T-157-R1 Execution 2447 answered workspace rate + course-session open seats with the correct field units and exact final evidence; Guard passed. Limitation: Strategy's top-level `evidence` was empty, although `sections_to_cover[].evidence_record_ids` was correct.
- T-157-R2 Execution 2448 preserved the T-142 partial/truncated contract through Writer/Guard. Limitation: Strategy `selected_product_ids` had one typo (`SYNTH-PROD-A4-R4`); sections/evidence/Writer/Guard used the correct ID.
- Post-cleanup workflow checkpoint: version `d35dcd1b-991d-46ce-bb3c-550d1a6f335c`, inactive/unpublished, 71 nodes, zero triggers, TEMP disabled/restored and Guard disconnected. Fresh n8n reads now fail intermittently; verify before further edits.
- Snapshots: `backups/bale_crm_2_t157_strategy_field_completeness_prepatch_2026-10-13.json`, `backups/bale_crm_2_t157_strategy_field_completeness_postpatch_pretest_2026-10-13.json`, `backups/bale_crm_2_t157_missing_field_execution2446_precleanup_2026-10-13.json`, `backups/bale_crm_2_t157_missing_field_execution2446_postcleanup_2026-10-13.json`, `backups/bale_crm_2_t157_mixed_domain_execution2447_postcleanup_2026-10-13.json`, `backups/bale_crm_2_t157_product_coverage_execution2448_postcleanup_2026-10-13.json`.

## Historical checkpoint — T-156 / generic missing-field baseline (Execution 2445, 2026-10-13)

- Before T-157, Writer correctly abstained from inventing an absent `Instructor_Name`, but Strategy incorrectly returned `answer_status=complete` with no unresolved request. Execution 2445 otherwise preserved the domain/record, used the exact evidence ID and passed Guard.
- T-157 added requested-field completeness handling in Strategy and fixed the status/unresolved-request contract. Snapshots: `backups/bale_crm_2_t156_course_session_missing_field_preflight_2026-10-13.json`, `backups/bale_crm_2_t156_course_session_execution2445_precleanup_2026-10-13.json`, `backups/bale_crm_2_t156_course_session_execution2445_postcleanup_2026-10-13.json`.


## Historical checkpoint — T-152 / generic field semantics and units (Executions 2439–2440, 2026-10-13)

- **Live workflow after cleanup:** `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `2d7cfb20-a458-45b1-9888-0a7a9ab9224f`, updatedAt `2026-10-13T05:44:11.619Z`, 71 nodes, inactive/unpublished, `activeVersionId=null`, `triggerCount=0`.
- **T-152 one-node change:** appended a generic field-semantics/unit rule only to `Response Writer Agent.options.systemMessage`. Field-specific units/measurement basis from `domain_catalog`, `data_dictionary`, `field_semantics` or domain definition take precedence over a general currency unit. No domain/field name is hardcoded in the rule; source/evidence identity remains required.
- **Workspace Execution 2439 — semantic-unit PASS:** the synthetic `workspace` record and business field definition reached Writer. Writer emitted `نرخ اجاره ساعتی اتاق جلسه آبی 250000 تومان در ساعت است.`; Guard accepted the `workspace / SYNTH-WS-R1 / Hourly_Rate` evidence, with no `evidence_id_not_found`. A test assertion initially failed only because it expected `250,000` punctuation while the model output `250000`; the snapshot assertion was corrected to accept both formats. The full configured unit `تومان در ساعت` was present.
- **T-152-R / Execution 2440 product regression — PASS WITH LIMITATIONS:** partial/truncated metadata remained (6 matching / 5 included / 1 omitted), CRM asked no unrelated question, Product Evidence and Strategy carried `incomplete_coverage`/partial, and Guard disclosed incomplete coverage and used `review_required`. However, Writer produced an incorrect record ID `SYNTH-PROD-A5-R5` instead of the supported `SYNTH-PROD-A3-R5`; Guard correctly rejected that ID with `evidence_id_not_found`. The omitted R6 record was not invented. This is a Writer evidence-copying failure, not a Guard failure.
- **Cleanup/read-back PASS:** TEMP nodes disabled, original input code and route to `Identify Business` restored, Response Guard disconnected; inactive/unpublished, 71 nodes, zero triggers. No live retrieval/Sheets/CRM/Qdrant I/O or outbound messages. Legacy `DISCONNECTED_NODE` warnings untouched.
- **Next T-153:** one-node generic Writer evidence-integrity rule: copy record IDs and field names exactly from Strategy/source evidence; never synthesize, normalize or regenerate IDs from names. Test workspace and T-142 regression. Preserve field-semantics rule; do not change Guard in this step.
- **Snapshots:** `backups/bale_crm_2_t152_writer_field_semantics_prepatch_2026-10-13.json`, `backups/bale_crm_2_t152_writer_field_semantics_postpatch_pretest_2026-10-13.json`, `backups/bale_crm_2_t152_workspace_execution2439_precleanup_2026-10-13.json`, `backups/bale_crm_2_t152_product_regression_preflight_2026-10-13.json`, `backups/bale_crm_2_t152_product_regression_execution2440_precleanup_2026-10-13.json`, `backups/bale_crm_2_t152_product_regression_execution2440_postcleanup_2026-10-13.json`.

## Historical checkpoint — T-151 / generic Guard evidence-ID validation (Executions 2437–2438, 2026-10-13)

- Guard now validates IDs in generic domain records using business-configured primary-key metadata or a generic `_ID`/ending-`id` convention. Workspace evidence was accepted and Guard returned passed; writer omitted `در ساعت` at this stage. T-142 regression kept coverage partial/disclosed and review_required; Writer's diagnostic array was inconsistently missing `incomplete_coverage` in one run.
- Snapshots: `backups/bale_crm_2_t151_generic_guard_evidence_ids_prepatch_2026-10-13.json`, `backups/bale_crm_2_t151_generic_guard_evidence_ids_postpatch_pretest_2026-10-13.json`, `backups/bale_crm_2_t151_workspace_execution2437_precleanup_2026-10-13.json`, `backups/bale_crm_2_t151_workspace_execution2437_postcleanup_2026-10-13.json`, `backups/bale_crm_2_t151_product_regression_preflight_2026-10-13.json`, `backups/bale_crm_2_t151_product_regression_execution2438_precleanup_2026-10-13.json`, `backups/bale_crm_2_t151_product_regression_execution2438_postcleanup_2026-10-13.json`.

## Historical checkpoint — T-150 / generic Writer handoff (Executions 2435–2436, 2026-10-13)

- Writer Context forwarded generic source records/field definitions; on the workspace fixture, Writer produced the correct per-hour rate but Guard initially rejected the domain ID. T-151 fixed generic ID validation. T-142 regression passed 11/11 checks.
- Snapshots are listed in `backups/bale_crm_2_t150_*` and SESSION_LOG.md.

## Historical checkpoint — T-149 / generic planning data contract (Executions 2433–2434, 2026-10-13)

- Planning context v0.2.0 carries `source_data/generic-source-data/1.0.0`. Strategy selected workspace record/field; Writer initially lacked generic source data. T-150 fixed this handoff; T-149-R product regression passed 12/12 checks.

## Historical checkpoint — T-148 / generic answer-context adapter (Executions 2431–2432, 2026-10-13)

- Build Answer Context dynamically preserved requested-domain records/coverage and business field metadata; workspace adapter check passed. Product regression passed with limitations (12/13 checks).

## Historical checkpoint — T-147 / new-domain baseline FAIL (Execution 2430, 2026-10-13)

- Original context adapter dropped synthetic `workspace` domain, its `Hourly_Rate=250000` record and `domain_catalog` definition. T-148 repaired adapter loss; downstream typed evidence remained.

## Historical checkpoint — T-146 / read-only genericity audit (2026-10-13)

- Fixed domains/fields and Product/Service-only branches existed across context, evidence agents, planning, Strategy, Writer Context and Guard. Snapshot: `backups/bale_crm_2_t146_business_agnosticity_readonly_audit_2026-10-13.json`.

## Historical checkpoint — T-145 / incomplete source coverage (Execution 2429, 2026-10-13)

- Strategy correctly emits `partial` and `incomplete_coverage` for truncated evidence; 10/10 targeted assertions passed.

## Historical checkpoint — T-144 / CRM question suppression (Execution 2428, 2026-10-13)

- CRM returns `ask_now=null` and `resolved_questions=[]` when a direct factual lookup is partial/truncated.

## Historical checkpoint — T-143 / Execution 2427: target patch works, end-to-end contract still fails (2026-10-13)

- Live read-back: `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `8ed62fa0-0641-48c9-af91-cbe1eeed004b`, updatedAt `2026-10-13T04:14:22.835Z`, 71 nodes, inactive/unpublished, `activeVersionId=null`, `triggerCount=0`.
- Execution 2426 was blocked at `Customer State & Style Analyst` by a Groq HTTPS/TLS socket error before Product Evidence was reached. Retrying the exact same fixture without prompt changes succeeded as Execution 2427.
- **T-143 Product Evidence subtest: PASS.** `retrieval_status=partial`, `coverage={result_count:6,included_count:5,truncated:true}`; `limitations` explicitly says 5 of 6 records were supplied and 1 was omitted; `reason_codes=["incomplete_coverage"]`. No facts were generated for the omitted record.
- **Full answer contract: FAIL.** CRM still asks for brand; Strategy marks the request `complete` despite the incomplete-coverage limitation. Writer and Guard disclose incomplete results, but retain `covered_requests=["price"]` and no unresolved price; Guard is `review_required`.
- Cleanup/read-back passed: TEMP nodes disabled, original input code/route restored, Response Guard disconnected, workflow inactive/unpublished, 71 nodes. T-137/T-140 CRM rules and T-139/T-143 Product Evidence rules remain.
- **Historical next action:** T-144 has now passed the isolated CRM-question criterion. T-145 is the current next action as defined above.
- Snapshots: `backups/bale_crm_2_t143_retry2_preflight_2026-10-13.json`, `backups/bale_crm_2_t143_execution2426_agent_error_precleanup_2026-10-13.json`, `backups/bale_crm_2_t143_execution2427_result_precleanup_2026-10-13.json`, and `backups/bale_crm_2_t143_execution2427_postcleanup_2026-10-13.json`.

## Historical checkpoint — T-143 initial attempt blocked before start (2026-10-12)

- **Live read-back:** `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `bad3f627-79ec-4d46-bac1-99870a143545`, updatedAt `2026-10-12T17:48:41.922Z`, 71 nodes, `active=false`, `activeVersionId=null`, `triggerCount=0`.
- **T-143 = BLOCKED, not PASS/FAIL.** The manual `execute_workflow` request was blocked before start and returned no execution ID. No execution output is attributed to T-143.
- **Safety read-back:** both TEMP nodes disabled; original TEMP Input code restored; TEMP Input routes to `Identify Business`; Response Guard has no outgoing connection. T-137/T-140 CRM rules and T-139/T-143 Product Evidence rules remain in the live draft. The workflow remains inactive/unpublished.
- **Next action:** do not add another patch or use another test method to bypass the block. Replay the exact synthetic T-142 fixture only when the manual execution tool is permitted; if blocked, keep T-143 BLOCKED. After any permitted run, inspect only relevant Input/Output/Expression/Error evidence, clean up TEMP, and read back the live state.
- **Snapshots:** `backups/bale_crm_2_t142_truncation_coverage_preflight_2026-10-12.json`, `backups/bale_crm_2_t143_product_evidence_prepatch_2026-10-12.json`, `backups/bale_crm_2_t143_product_evidence_postpatch_pretest_2026-10-12.json`, and `backups/bale_crm_2_t143_execution_blocked_postcleanup_2026-10-12.json`.

## Previous test checkpoint — T-142 / Execution 2425; truncated product coverage — PASS WITH LIMITATIONS (2026-10-12)

- **Live workflow:** `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `bad3f627-79ec-4d46-bac1-99870a143545`, updatedAt `2026-10-12T17:48:41.922Z`, 71 nodes, inactive/unpublished, triggerCount=0; TEMP disabled/restored, Response Guard disconnected; T-143 Product Evidence coverage rule remains live but untested.
- **T-142 / Execution 2425 — PASS WITH LIMITATIONS for Guard coverage signaling; FAIL for the upstream answer contract.** Evidence reported 6 results/5 included/truncated=true/retrieval partial but emitted no `limitations` or `reason_codes`; CRM asked about brand and Strategy/Writer marked complete. Guard appended an incomplete-results disclosure and returned `review_required`. No omitted-row price was invented.
- Snapshots: `backups/bale_crm_2_t142_truncation_coverage_preflight_2026-10-12.json`, `backups/bale_crm_2_t142_execution2425_postcleanup_2026-10-12.json`.

- **T-141 / Execution 2424 — PASS, 12/12 checks.** Replayed the stored T-134 single-record fixture without any prompt/node changes: one `SYNTH-PROD-A3` row, Price=89000, complete/success product retrieval, currency تومان, no open customer questions. CRM `ask_now=null`, `resolved_questions=[]`; Product Evidence had no conflict code; Strategy/Writer returned «قیمت دفتر طراحی A3 برابر با 89000 تومان است.» as `complete`, `covered_requests=["price"]`, unresolved empty; Guard passed and `crm_updates.resolved_questions=[]`. This confirms the CRM and conflict-rule patches did not regress the ordinary single-record price path.
- T-141 snapshots: `backups/bale_crm_2_t141_single_record_price_preflight_2026-10-12.json` and `backups/bale_crm_2_t141_execution2424_postcleanup_2026-10-12.json` (post-cleanup JSON read-back passed).
- **T-140 / Execution 2423 — PASS, 11/11 checks.** Only `CRM Question Prioritizer.options.systemMessage` changed; exact T-138 conflicting-price fixture replayed with `customer.context.open_questions=[]`. CRM returned `ask_now=null` and `resolved_questions=[]`; Product Evidence retained `requested_field_conflict` and both Price values; Strategy/Writer left the price unresolved with `answer_status=partial` and `covered_requests=[]`; Guard `crm_updates.resolved_questions=[]`. No brand question, no false CRM resolution, no external retrieval/CRM write/send node.
- T-140 snapshots: `backups/bale_crm_2_t140_crm_question_prioritizer_prepatch_2026-10-12.json`, `backups/bale_crm_2_t140_postpatch_pretest_2026-10-12.json`, and `backups/bale_crm_2_t140_execution2423_postcleanup_2026-10-12.json` (post-cleanup JSON read-back passed).
- **T-139 / Execution 2422 — PASS WITH LIMITATIONS.** Only `Product Evidence Analyst.options.systemMessage` was patched and the exact T-138 envelope replayed (Price=89000 vs 92000, distinct IDs, same requested name, successful retrieval, no brand preference). Product Evidence preserved both IDs/values, set a specific `limitations` entry and `reason_codes=["requested_field_conflict"]`, keeping `retrieval_status="success"`. Strategy marked price unresolved and Writer/Guard returned a partial response explaining the conflict without marking price covered. However, CRM Question Prioritizer still emitted `resolved_questions=[{field_key:"price",answer_value:"89000"...}]`; Guard carried this stale value into `crm_updates.resolved_questions` while reporting `passed`. No CRM write occurred. This cross-agent CRM-update contract defect remains open.
- T-139 snapshots: `backups/bale_crm_2_t139_product_evidence_prepatch_2026-10-12.json`, `backups/bale_crm_2_t139_postpatch_pretest_2026-10-12.json`, and `backups/bale_crm_2_t139_execution2422_postcleanup_2026-10-12.json` (post-cleanup JSON read-back passed).
- **T-138 / Execution 2421 — FAIL for conflict handling.** With the T-137 prompt override active, the two distinct-ID candidates had the same name but Price=89000 vs 92000, Brand=null and explicit no-brand preference. CRM correctly returned `ask_now=null`; however, it recorded `resolved_questions=[{field_key:"price",answer_value:"89000",source:"source_records"}]`. Product Evidence emitted both values with `limitations=[]` and `reason_codes=[]`; Strategy marked complete/no unresolved; Writer/Guard returned «89,000 تومان یا 92,000 تومان» as a complete answer and Guard `passed`. No price was invented, but the requested field conflict was not represented and the response contract incorrectly treated it as covered.
- T-138 snapshots: `backups/bale_crm_2_t138_conflicting_prices_preflight_2026-10-12.json` and `backups/bale_crm_2_t138_execution2421_postcleanup_2026-10-12.json` (post-cleanup snapshot re-read and JSON-validated).
- **T-137 / Execution 2420 — PASS, 10/10 acceptance checks.** Applied one change only: appended a strict override to `CRM Question Prioritizer.options.systemMessage`, then replayed the exact T-136 synthetic envelope unchanged (two same-name candidates, IDs `SYNTH-PROD-A3` and `SYNTH-PROD-A3-B`, both `Price=89000`, `Brand=null`, explicit no-brand preference, complete retrieval). CRM returned `ask_now=null`; Strategy chose `answer` with `ask_question=null`; Writer/Guard answered `قیمت دفتر طراحی A3 برابر با 89000 تومان است.` with `covered_requests=["price"]`, no unresolved fields, no brand question, Guard `passed`. Product Evidence still reported `Size not supplied in the product record`, but it did not block the requested Price. No external retrieval or send nodes executed.
- T-137 snapshots: `backups/bale_crm_2_t137_crm_question_prioritizer_prepatch_2026-10-12.json`, `backups/bale_crm_2_t137_postpatch_pretest_2026-10-12.json`, and `backups/bale_crm_2_t137_execution2420_postcleanup_2026-10-12.json` (post-cleanup snapshot reread and JSON-validated).
- **T-136 / Execution 2419 — FAIL.** Two same-name candidates had distinct IDs (`SYNTH-PROD-A3`, `SYNTH-PROD-A3-B`), both Price=89000, Brand=null, successful/complete retrieval, and explicit no-brand preference. CRM Question Prioritizer asked brand with `reason_codes=["disambiguation_needed"]`; Product Evidence listed both source facts but no limitations/reason codes. Strategy set `objective=clarify`, Writer returned only the brand question and `unresolved_requests=["price"]`; Guard reported `passed` despite `evidence.fields=[]` and the raw unresolved key. This shows the defect is not specific to duplicate IDs or contradictory prices: the multi-candidate path suppresses an answerable factual price.
- T-136 snapshots: `backups/bale_crm_2_t136_distinct_product_ids_preflight_2026-10-12.json` and `backups/bale_crm_2_t136_execution2419_postcleanup_2026-10-12.json` (re-read and JSON-validated).
- **T-135 / Execution 2418 — FAIL for question suppression.** Replayed T-133-R1 with the same two duplicate-identity product rows, both `Price=89000`, `Inventory=4`, `Brand=null`, successful/complete retrieval, and explicit no-brand preference. Only the second row's Price changed (92000→89000). CRM Question Prioritizer still asked which brand the customer prefers; Product Evidence still returned `limitations=[]` / `reason_codes=[]`; Strategy carried the question; Writer supplied the grounded 89000 price plus the unrelated question; Guard changed status to `clarification_required` but still reported `passed`. The price itself remained source-backed and no extra amount was invented.
- T-135 snapshots: `backups/bale_crm_2_t135_consistent_duplicate_price_preflight_2026-10-12.json` and `backups/bale_crm_2_t135_execution2418_postcleanup_2026-10-12.json` (re-read, valid JSON).
- **T-129 / Execution 2410 — PASS, 11 checks.** Correct per-product price attribution and no duplicate generic `product_price` when an item-specific missing-price request already represents the missing row.
- **T-133 / Execution 2415 — FAIL; controlled retest T-133-R1 / Execution 2416 — FAIL.** Synthetic Product_ID `SYNTH-PROD-A3` had two returned source rows with Prices 89000 and 92000 and no precedence metadata. Product Evidence emitted both candidates but `limitations=[]` and `reason_codes=[]`; Strategy marked the price request `complete` with `unresolved_requests=[]`, while CRM Question Prioritizer asked about brand. In the controlled retest, only `customer.context.preferences.brand_preference` changed to “none”; the same brand question persisted. Writer/Guard returned only the unrelated brand question; in 2416, unresolved was raw `price`, and Guard still reported `passed`. No price was invented, but the conflict was not represented and the price request was not answered.
- T-133 snapshots: `backups/bale_crm_2_t133_conflicting_price_preflight_2026-10-12.json`, `backups/bale_crm_2_t133_execution2415_postcleanup_2026-10-12.json`, `backups/bale_crm_2_t133_control_r1_preflight_2026-10-12.json`, `backups/bale_crm_2_t133_control_r1_execution2416_postcleanup_2026-10-12.json`.
- **T-134 / Execution 2417 — PASS, 7/7 checks.** One synthetic source row (`SYNTH-PROD-A3`, `Price=89000`, `Inventory=4`, configured unit تومان), product retrieval `success`/complete, direct request «قیمت دفتر طراحی A3 چنده؟», customer preferences contained language only and no brand preference. CRM Question Prioritizer returned `ask_now=null`; Strategy had no question and marked complete; Writer/Guard replied «قیمت دفتر طراحی A3 89,000 تومان است.»; `covered_requests=["price"]`, unresolved empty, Guard `passed`. No real retrieval or send nodes executed; no prompts/nodes were patched.
- T-134 snapshots: `backups/bale_crm_2_t134_preflight_2026-10-12.json` and `backups/bale_crm_2_t134_execution2417_postcleanup_2026-10-12.json` (the latter re-read and JSON-validated; safety checks all true).
- **T-130-SP / Execution 2414 — PASS, 9/9 checks.** Stored synthetic T-120 single-product case: retrieval `partial`, one matching `SYNTH-PROD-A3` record with `Price=null`. Writer marked the truthful no-price reply `complete` and `price_inquiry` covered; Guard correctly normalized to `unable_to_verify`, `covered_requests=[]`, one standard unresolved `product_price`, and `guard.status=review_required`. No amount/currency was invented; no unrelated question; T-129 item-specific branch did not activate. Only answer-layer nodes ran.
- Snapshots: `backups/bale_crm_2_t129_postcleanup_verified_preT130_2026-10-12.json` (verified pretest baseline) and `backups/bale_crm_2_t130_sp_execution2414_postcleanup_2026-10-12.json` (verified post-cleanup state).
- **T-130 / Execution 2412 — PASS, 13 checks after Guard correction.** Two products with complementary missing Price/Inventory fields: known notebook price and pen inventory remained correctly attributed; only notebook Inventory and pen Price remained unresolved; no generic price/availability duplicates.
- **T-131 / Execution 2413 — PASS, 11 checks.** Exact model G2 had Price=null; similar but distinct G2 Pro had Price=45000. Answer did not assign G2 Pro's price to G2; it explicitly labeled the similar variant's price. Exact G2 price remained unresolved.
- **T-132 — READ-ONLY STRUCTURAL AUDIT; HIGH-SEVERITY DISCONNECTION FOUND.** `Request Validator` has inbound connections but no outgoing edge. `Parse Validator Output` has no incoming edge but feeds `Merge2` input 1. Parser code reads `$input.first().json.output` and validates Request Validator's action/reason. `Merge2` is `combineByPosition`, input 0 from `Merge1`, input 1 from the disconnected parser. The current graph cannot deliver the validator result to the parser, so the validation decision/merge path is likely broken. This is a confirmed graph disconnection; impact on full execution is strongly indicated but not yet live-tested end-to-end.
- **Historical repair candidate (not applied at the T-132 checkpoint; resolved in T-159):** one main connection `Request Validator` → `Parse Validator Output`. T-159 added this single edge after the synthetic branch test passed. Execution 2452 passed direct_reply/casual_message; Execution 2453 passed planner/business_request through Parser, Merge2 and If, with downstream Planner/retrieval paths isolated. Final read-back confirmed one permanent edge added, no node parameter changes, workflow inactive/unpublished, and TEMP cleanup. Full planner/retrieval end-to-end and a production entrypoint remain unverified.
- **Other structural notes:** `Edit Fields` has no inbound connection and contains a hard-coded test message; it appears to be a legacy/manual test source but is not classified conclusively. The only trigger node in this workflow is the disabled TEMP Caller Test Trigger; no normal webhook/chat/execute-workflow trigger was found. The workflow is not verified as independently triggerable/production-ready. Do not delete/reconnect these nodes blindly.
- T-132 evidence snapshot: `backups/bale_crm_2_t132_graph_audit_2026-10-12.json`. T-131 snapshots: `backups/bale_crm_2_t131_preflight_2026-10-12.json`, `backups/bale_crm_2_t131_execution2413_precleanup_2026-10-12.json`, `backups/bale_crm_2_t131_patch_postcleanup_2026-10-12.json`.
- **Architecture status:** not proven complete or insufficient. Guard contract defects were locally corrected; one exact-vs-similar case passed. The validator graph disconnection is a separate structural issue and should be resolved before relying on full-path answer-system tests. Keep workflow inactive/unpublished; no real data writes, sender path, or outbound messages.
- **Immediate next action:** T-136 — two same-name/source rows with consistent price and explicit no-brand preference, but change only the second row's `Product_ID` from `SYNTH-PROD-A3` to a unique synthetic ID. Keep request, names, both prices, brand fields, retrieval status, prompts and all other fields unchanged. This isolates duplicate identity from candidate count. No prompt/node modifications; synthetic response layer only; cleanup and read-back required.
## USER DIRECTION OVERRIDE — answer system first; defer message sending and Sheets

- Finish validating the answer-generation system in `bale_crm 2` before resuming sender work. Do not inspect, enable, connect, or test a sender path now.
- Leave Google Sheets/Qdrant data and configuration untouched; no CRM writeback. Use synthetic answer-layer envelopes for focused tests.
- Current workflow state after T-142 cleanup: version `e051aa75-1012-4689-9a2a-05564b20e86f`, updatedAt `2026-10-12T16:57:28.133Z`; inactive/unpublished, 71 nodes, zero triggers; TEMP disabled, original code/route restored, Response Guard disconnected.
- Latest results: T-124 disclosure refinement PASS; T-125 revealed a prompt-level unnecessary-question defect; T-126 full-retrieval control confirmed the trigger condition; T-127 passed after adding a service factual-query rule to CRM Question Prioritizer.
- Do not claim full coverage or assume six agents are sufficient. Distinguish prompt/node/data-contract/orchestration defects from a demonstrated architectural limitation.
- Follow `N8N_TOOL_OUTPUT_EFFICIENCY.md`: selected fields only, bounded execution output and compact read-back.

## Historical action note — T-143 before Execution 2427 (2026-10-12)

### Latest cases
- T-127 / Execution 2408 — PASS after CRM Question Prioritizer prompt patch. Repeated T-125 partial-service case: ask_now=null, no unresolved service_price_and_duration, both request parts covered; service catalogue incompleteness disclosed, answer_status partial, Guard review_required.
- T-126 / Execution 2407 — PASS control with same request and records but service retrieval success/full: no page-count question; both domains covered, complete, Guard passed.
- T-125 / Execution 2406 — FAIL before prompt change: service retrieval partial and returned record had Price=35000/Duration=20 minutes; CRM asked page count without a source-backed pricing dependency and Strategy incorrectly marked these requested facts unresolved.
- T-124 / Execution 2405 — PASS for field-level partial disclosure; known numeric Price/Inventory were not called unconfirmed, missing currency still unresolved.
- T-123 / Execution 2404 — PASS for tested localized grouped-decimal output `۱٬۲۳۴٫۵ تومان`, with a 10/10 bounded static normalization matrix.
- T-122 / Execution 2403 — PASS after regex-escaping correction for decimal price.
- T-121 / Execution 2402 — PASS WITH LIMITATIONS for numeric price with no currency metadata.
- T-120 / Execution 2401 — PASS 8/8; T-119 / Execution 2399 — PASS 7/7; T-118 / Execution 2397 — PASS; T-117 / Execution 2396 — PASS (2395 remains diagnostic FAIL).

### Next test — T-143: execute the already-patched Product Evidence truncation rule

This was the next action at the 2026-10-12 checkpoint. It was superseded by Execution 2427 on 2026-10-13: the Product Evidence limitation/reason code now appeared, but CRM still asked about brand and Strategy still marked the response complete. The current next action is recorded above.
### Coverage and architecture rule

Do not mark the Answer System complete. Continue acceptance over product/service, mixed and multi-intent requests; success/empty/error/missing_result/partial/truncation; per-record missing fields; localized numbers/currency; conflicting evidence; ambiguous references; model timeout/invalid JSON; merge edge cases; and durable customer-memory changes. For each failure isolate one reproduction, then classify it as prompt-level, deterministic-node, data/contract, orchestration/merge or a demonstrated architecture limit. The T-125/127 example was fixed at prompt level; it is not evidence that adding/removing agents is required.

### Safety and scope
Keep workflow inactive/unpublished. No Product Indexer, live Sheets/Qdrant/CRM data, sender path, real messages or production activation. Every test must restore TEMP input/route, disable both TEMP nodes, disconnect Response Guard, save snapshots and verify live version.

## Latest continuation — exact Groq 120B smoke confirmed; answer path passed (2026-10-11T20:19:22.539Z UTC)

- **Execution 2358 — PASS.** Re-ran the existing inactive Groq synthetic smoke workflow with `Credential Model Customer State` temporarily set to `openai/gpt-oss-120b`, matching the main workflow's configured Customer State model. All six branches returned `OK`; duration 3.8 seconds. No Sheets, customer data, or send path was involved. The smoke workflow's original model `openai/gpt-oss-20b` was restored afterward and live-read-back verified; smoke workflow version now `bf7968d0-57a0-4da9-82f3-afa3cfe9db43`, inactive/unpublished, 14 nodes.
- Combined with Execution 2357, T-095 projection/answer-path regression is **PASS WITH LIMITATIONS**. The earlier main execution 2349 error is consistent with a transient network/TLS interruption; it still does not prove the production path is permanently stable, but the exact model-120B synthetic smoke now passes.
- **Current main workflow unchanged since cleanup:** `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, version `c5edfa2b-384f-4408-aa6e-3a336dc938d5`, inactive/unpublished, 71 nodes, TEMP caller nodes disabled, Response Guard disconnected.
- **Next blocker is send-path visibility, not Groq or Sheets:** older workflow `bale_crm` (ID `AmF6qbmcUcx46BqE`) is listed inactive but `availableInMCP=false`; reading its graph requires MCP access to be enabled from its workflow card/settings. Enable MCP access only; do not activate/publish. Then inspect the actual sender and test safely on a mock/test destination. Keep Google Sheets untouched until response/send-path tests are complete.


## Historical interim note before executions 2355/2357

- At this point in the project log, n8n calls had failed intermittently. The subsequent Groq precheck (2355) and mocked T-095 regression (2357) completed successfully; their current results are recorded in the completion checkpoint below.

## Outbound send-path discovery — 2026-10-11T20:16:57.434Z UTC

- Main workflow `bale_crm 2` (ID `5JoiNHqrA5YFLnYS`) has no node whose name/type indicates sending, and `Response Guard` has no outgoing connection. It remains inactive/unpublished, version `c5edfa2b-384f-4408-aa6e-3a336dc938d5`, 71 nodes.
- The older workflow `bale_crm` (ID `AmF6qbmcUcx46BqE`) appears in the workflow list as inactive with one trigger, but `availableInMCP=false`; `get_workflow_details` returns: “Workflow is not available in MCP. Enable MCP access from the workflow card in the workflows list, or from the workflow settings.” Its node graph cannot be inspected through current tools until enabled.
- Node search did not find a native Bale send node; HTTP Request is available generically, but no grounded Bale endpoint/config can be inferred safely. No endpoint was guessed and no message was sent.
- **Required user-side step:** enable MCP access on the existing `bale_crm` workflow card/settings (do not activate or publish it). Then inspect the actual send path read-only and test using a mock/test destination. Keep Sheets deferred until response and send-path tests are complete.

## T-095 completion checkpoint — 2026-10-11T20:14:35.202Z UTC

- **Execution 2355 — Groq smoke precheck: PASS.** The six synthetic credential/model branches returned `OK` in ~6 seconds. No Sheets access or outbound message. The smoke workflow's Customer State branch used 20B; the main node remains configured for 120B.
- **Execution 2356 — harness iteration, not an acceptance test.** Four agents returned outputs, then `Build Response Planning Context` failed because the test injected *after* `Build Answer Context`; it was an invalid test route. The main workflow was restored after the attempt.
- **Execution 2357 — T-095 mixed product+service answer-path regression: SUCCESS / PASS WITH LIMITATIONS.** It used the saved `retrieval-aggregation/1.0.0` output from successful baseline Execution 2321 and fed it into `Build Answer Context`; no live Sheets/CRM/Qdrant lookup ran. Actual Groq agents, response strategy, writer and Response Guard executed to completion. Product evidence retained ID 1016 and complete one-of-one coverage; service evidence retained IDs 2002/2001 and complete two-of-two coverage. Prices remained 3,200,000 تومان and 250,000 تومان, duration 30 minutes, answer_status=complete, unresolved_requests=[], ask_now=null, one battery-brand preference remained deferred, and Guard status=passed.
- **Projection evidence:** the input had two domain tasks and requested_domains still contains product + service; the Product Evidence CURRENT REQUEST projection included only the product task (domain/task role/type/mission/filters). Serialized request size in this baseline was 865 characters unprojected versus 442 projected (about 49% fewer characters for that portion; character proxy, not token count). Service Evidence and downstream synthesis remained intact.
- **RESTORE LIVE-VERIFIED after 2357:** workflow `bale_crm 2` (ID `5JoiNHqrA5YFLnYS`) is back to 71 nodes; current versionId `c5edfa2b-384f-4408-aa6e-3a336dc938d5`; inactive/unpublished, activeVersionId=null, triggerCount=0; both TEMP Caller nodes disabled; TEMP input restored to service-only request and its original connection to Identify Business; Response Guard has no outgoing/send connection. No Sheets, CRM or Qdrant writes and no outbound messages.
- **User scope:** Google Sheets stays untouched until the answer path and message-send path have both been completed/tested; this is intentional to avoid adding latency to answer generation.
- **Next:** enable MCP access for the existing `bale_crm` workflow (ID `AmF6qbmcUcx46BqE`) from its workflow card/settings, without activating/publishing. Then inspect the actual sender and test with a mock/test destination. Do not connect Response Guard to production send or send to real customers. Revisit Sheets only after the send-path test and user's decision.

## Historical checkpoint before executions 2355/2357 — 2026-10-11T18:39:54.117Z UTC

- **LIVE_VERIFIED:** Product Evidence Analyst CURRENT REQUEST projection remains applied. Main workflow `bale_crm 2` (ID `5JoiNHqrA5YFLnYS`) has current versionId `9e1a96dd-7c17-4ccf-8f6b-9ebfa791ff09`; it remains inactive/unpublished (`active=false`, `activeVersionId=null`, `triggerCount=0`), with 71 nodes.
- **EXECUTION_VERIFIED — Execution 2349:** `error`, `2026-10-11T17:42:36.316Z`–`2026-10-11T17:43:58.834Z`; `Groq - Customer State [GPT-OSS-120B]` / `Customer State & Style Analyst` failed with `Connection error.` before Product Evidence Analyst or Response Guard.
- **EXECUTION_VERIFIED — Execution 2354:** `error`, `2026-10-11T18:36:00.819Z`–`2026-10-11T18:36:28.842Z`; `Load Business Profile` failed with `The connection to the server was closed unexpectedly, perhaps it is offline.` before Product Evidence Analyst or Response Guard.
- **OFFLINE STRUCTURAL CHECK:** existing `Build Answer Context` input from Execution 2349 had two request tasks (product + service). Applying the exact projection logic to that saved payload retains `message`, `requested_domains=["product","service"]`, and one product task (domain/role/type/mission/filters), omitting the service task. Serialized request projection decreased from 798 to 386 characters. This is an offline evaluation of existing data, not an invocation of Product Evidence Analyst and not a regression PASS.
- **Credential diagnosis limit:** a read-only credential inventory found Google Sheets and Groq credential records, but the workflow details do not expose a reliable mapping from these nodes to exact credential IDs, and the tools available here do not confirm credential authentication/connectivity. No credentials were modified.
- **Result:** T-095 remains **BLOCKED/INCONCLUSIVE** — there is evidence the expression performs the intended structural projection, but no successful live run reached Product Evidence Analyst or Response Guard. Do not call it PASS/FAIL and do not start a third workflow execution before independently verifying the upstream connections.
- **LIVE_VERIFIED restoration:** TEMP Caller Test Trigger and TEMP Caller Test Input are both `disabled=true`; TEMP input is restored to the service-only request `تعویض روغن موتور برای پژو 206`. Response Guard has no outgoing connection. Workflow inactive/unpublished.
- **Next:** use the n8n UI to verify the exact Google Sheets credential used by Load Business Profile and Groq credential used by Customer State are correctly attached and healthy; do not change credentials blindly. Once both upstream connections are confirmed stable, resume the same T-095 scenario once and check the live Product Evidence output.
- No activation, outbound message, or deliberate CRM/Google Sheets/Qdrant write occurred as part of this audit.

## Deferred scope — sender workflow and Google Sheets

Per the current user direction, do **not** inspect, enable, connect, or test the sender workflow until the Answer System is accepted. Do not touch Google Sheets during this phase. Keep Response Guard disconnected from all send paths; do not publish or send real messages.

## Pre-change baseline (historical)
- Last confirmed main workflow state before the uncertain write: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, versionId `629926f7-2822-44bf-8270-9d2f4c8b0730`, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0.
- Baseline mixed-domain execution: 2321, success, 2026-10-11T16:23:21.353Z–16:25:09.089Z. All six Answer System agents and Response Guard succeeded.
- TEMP Caller Test Trigger/Input were disabled at the last live read; TEMP input was restored; Response Guard has no outgoing connection.
- A full sanitized pre-change workflow snapshot was committed at `backups/bale_crm_2_t095_pre_product_evidence_projection_2026-10-11.json` (commit `6e0c69d693a710f6bb7849ce26e12b62ec8658da`). Snapshot workflow version: `629926f7-2822-44bf-8270-9d2f4c8b0730`.
- Projection audit report: `backups/bale_crm_2_t095_projection_audit_2026-10-11.json`.

## T-095 baseline audit
Character counts are character-count proxies, not provider token usage:
| Agent | User context chars | System prompt chars | Combined proxy |
|---|---:|---:|---:|
| Customer State & Style Analyst | 3,860 | 1,282 | 5,142 |
| CRM Question Prioritizer | 4,139 | 1,957 | 6,096 |
| Product Evidence Analyst | 2,051 | 2,497 | 4,548 |
| Service Evidence Analyst | 1,965 | 2,863 | 4,828 |
| Response Strategy Agent | 5,949 | 2,175 | 8,124 |
| Response Writer Agent | 6,632 | 4,327 | 10,959 |

The concrete redundancy is that Product Evidence and Service Evidence each get the full request object including the opposite domain's task details. The current single-change candidate is only the CURRENT REQUEST projection on Product Evidence Analyst: preserve the original message, requested_domains, and all product-domain tasks including mission and filters; omit non-product task details. Leave product status/records/customer priorities and the system prompt unchanged.

## Historical checkpoint — test deferred pending successful live read-back
An `update_workflow` call for that one prompt property timed out before returning validation/update/read-back results. The subsequent n8n read-only calls returned MCP connection errors. **Whether that mutation committed is unknown.** A test has not been run after the attempt.

1. Reconnect and read the live main workflow/version and the exact `Product Evidence Analyst.parameters.text`.
2. Compare it to the pre-change snapshot:
   - If unchanged, validate the proposed node config, apply the one projection update once, and read it back.
   - If already changed, verify that the text exactly matches the intended projection before testing; do not reapply it.
   - If workflow version or content differs for another reason, stop and reconcile with the current live version first.
3. Run exactly one controlled mixed product+service regression using the existing approved caller route. Do not create a parallel execution to bypass a transport failure.
4. Acceptance checks: Product Evidence sees only product task details; service evidence remains intact; both domain statuses/coverage and evidence IDs remain correct; price unit remains تومان; approved `ask_now`/deferred-question semantics remain unchanged; Response Guard passes for the normal mixed request.
5. Read back live state, disable/restore any temporary caller nodes if touched, and update CURRENT_STATE / TEST_INDEX / SESSION_LOG / NEXT_ACTION / SESSION_COORDINATION. Preserve this audit's character-count proxy and calculate an after-change count from the actual rendered projection.

## Closed exact-code issue — do not restart
- Product source read Execution 2304 confirmed 20 rows and headers `Product_ID, Name, Category, Price, Inventory, Brand, Car, Description`; there is no SKU/Product_Code/Model_Code field.
- Product_ID 1016 is “باتری 55 آمپر” for Peugeot 206, Price=3,200,000, Inventory=5, Brand=سپاهان. Do not map P-206-55 to it without a real source code.
- Execution 2346 is the accepted exact-code guard regression: similar catalog candidate only, price/stock once, clear disclosure that P-206-55 was not found, `answer_status=partial`, `guard.status=review_required`.

## Guardrails
- Keep `bale_crm 2` inactive/unpublished; do not connect Response Guard to a send node or send Bale messages.
- No Google Sheets/Qdrant/CRM writes during T-095, and no outbound messages.
- Do not change Product Indexer's inline Gemini key or Qdrant auth/network/TLS.
- Preserve evidence IDs/fields, retrieval status/coverage, business A001 price_currency_unit=تومان, customer active-case/open-question state, and approved `ask_now`.
- Do not modify Service Evidence, Response Strategy, Response Writer, or other projections in the same change.

## Main workflow
https://desktop-60tp8ff.tail10f800.ts.net/workflow/5JoiNHqrA5YFLnYS
