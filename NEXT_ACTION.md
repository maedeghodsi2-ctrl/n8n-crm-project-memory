# NEXT ACTION — T-239: full-path inverse partial-intersection regression

## Latest state — T-238 PASS; full Planner → Task Generator → Enforcer path verified; cleanup complete (Execution 2549; 2026-10-14)

- Planner returned `service_catalog|required` with one service_request assignment. Task Generator preserved explicit `related_product="قطعه مرتبط D2"` and did not generate a category. Enforcer added the one shared field `car="مدل X7"` and omitted the category present in only one tied rule.
- PASS 20/20 assertions. Only TEMP Trigger/Input, Planner/model, Merge3, Task Generator/model and Enforcer ran; Enforcer output terminal, no retrieval/integration.
- Cleanup PASS at `02435a71-68ac-4b42-9856-a41a6a2ac4b5`, inactive/unpublished, 72 nodes / 90 edges, full node/config/connection parity with T-237 post-cleanup baseline, exact If.main order, TEMP disabled and original code/routes restored.
- Evidence: `backups/bale_crm_2_t238_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t238_preexecution_full_path_partial_relation_intersection_2026-10-14.json`; `backups/bale_crm_2_t238_execution2549_precleanup_2026-10-14.json`; `backups/bale_crm_2_t238_execution2549_postcleanup_2026-10-14.json`.

## Hypothesis

T-238 verified a tied-candidate intersection where the rules shared a car but only one had a category. T-239 will test the inverse in the same full path: two tied rules share the same category but have conflicting car values. The expected Enforcer result is the explicit related_product plus the shared category, with no car selected.

## Plan

1. Re-read live workflow and T-238 post-cleanup snapshot. Require version `02435a71-68ac-4b42-9856-a41a6a2ac4b5`, 72 nodes / 90 edges, inactive/unpublished, TEMP disabled and latest Execution 2549. Check for existing T-239 execution and save a full pretest snapshot.
2. Reuse a generic service-only fixture and the exact user message `فقط خدمت مرتبط با «قطعه مرتبط D2» را پیدا کن.`. Configure two tied relation rules that both target `service_catalog`, both have non-empty related_* signals and the same category `سرویس عمومی مشترک`, but different cars `مدل X7` / `مدل Y9`. Do not change prompts, models, Enforcer code or field mappings.
3. Route TEMP input to Planner and Merge3 input 0; Planner to Merge3 input 1; Merge3 → Task Generator → Enforcer. Keep Enforcer output terminal.
4. Assert Planner selects only service|required with one service_request assignment; Task Generator preserves D2 and does not arbitrarily choose one conflicting car; Enforcer emits D2 + the shared category and no car. Only intended TEMP/model/Planner/Merge/TaskGen/Enforcer nodes may run.
5. Save pre-cleanup execution evidence; restore exact T-238 baseline input code, disabled TEMP nodes and original routes. Verify 72 nodes / 90 edges, exact node/settings/connections parity including If.main order, inactive/unpublished and guards unchanged; save post-cleanup snapshot. No production Enforcer/prompt edits unless a new defect is reproduced.
