# NEXT ACTION — T-236: no-relation-signal fail-closed regression

## Latest state — T-235 PASS; highest-score candidate correctly outranks lower ties; cleanup verified (Execution 2546; 2026-10-14)

- Three synthetic rules shared the same target domain. The uniquely higher-scoring rule matched its source name in User_Message (+5) plus the explicit related_* target-filter signal (+3), scoring 8; two lower candidates scored 3.
- PASS 17/17: Enforcer applied only the winner's `category="سرویس ویژه A"` and `car="مدل منتخب M1"`, preserved explicit `related_product="قطعه مرتبط D2"`, and ignored both lower rules. Only TEMP Trigger/Input, Merge3 and Enforcer ran.
- Cleanup PASS at `67aa3151-6047-4a7b-85cf-5055b57030a4`, inactive/unpublished, 72 nodes / 90 edges, exact node and connection parity with T-234 post-cleanup, If.main order restored, TEMP disabled and original code/routes restored.
- Evidence: `backups/bale_crm_2_t235_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t235_preexecution_candidate_score_precedence_2026-10-14.json`; `backups/bale_crm_2_t235_execution2546_precleanup_2026-10-14.json`; `backups/bale_crm_2_t235_execution2546_postcleanup_2026-10-14.json`.

## T-236 hypothesis

The Enforcer should not infer a configured relation merely because a service task exists and relation rules are available. Without an explicit non-empty mapped related_* target filter and without any relation/source/target value in the user message or task mission, no relation candidate should score. The Enforcer must leave the task unchanged; it must not inject defaults just because the domain has relation rules configured.

## T-236 plan

1. Read live workflow, T-235 post-cleanup snapshot and executions; verify version `67aa3151-6047-4a7b-85cf-5055b57030a4`, 72 nodes / 90 edges, inactive/unpublished, TEMP disabled and latest Execution 2546. Check for any existing T-236 execution and save a full pretest snapshot.
2. Use the existing synthetic TEMP harness, Merge3 inputs 0/1 and Enforcer only. Give it one required `service_catalog` task with empty filters and generic User_Message/mission that mention none of the configured source names, relation defaults, category, car or related_product values.
3. Keep current relation rules/config/mappings and Enforcer JS unchanged. Do not run Planner, Task Generator, retrieval or integrations.
4. Assert valid JSON and task contract remain unchanged, no filters are added, and only the expected four synthetic nodes execute.
5. Save pre-cleanup evidence, restore exact T-235 baseline routes/code and disable TEMP nodes. Verify 72 nodes / 90 edges, full node/connection parity, inactive/unpublished, fail-closed routes and Response Guard unchanged; save post-cleanup snapshot. No code change is authorized unless a distinct failure is observed.
