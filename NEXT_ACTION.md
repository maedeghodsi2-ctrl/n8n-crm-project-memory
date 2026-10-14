# NEXT ACTION — T-241: full-path explicit-filter precedence over conflicting relation defaults

## Latest state — T-240 PASS; configured relation rules did not inject defaults without a current signal (Execution 2551; 2026-10-14)

- Generic user request had no relation/entity signal, while one relation rule remained in Business Config. Planner selected service|required; Task Generator produced a generic service task with `filters={}`; Enforcer preserved empty filters. PASS 19/19.
- Cleanup PASS at `7b18855c-30ac-49a5-bb6e-1ec93b544d39`: inactive/unpublished, 72 nodes / 90 edges, exact parity with T-239 post-cleanup baseline, TEMP disabled and original routes restored.
- Evidence: `backups/bale_crm_2_t240_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t240_preexecution_full_path_no_relation_signal_2026-10-14.json`; `backups/bale_crm_2_t240_execution2551_precleanup_2026-10-14.json`; `backups/bale_crm_2_t240_execution2551_postcleanup_2026-10-14.json`.

## Hypothesis

Test the complementary case where the user explicitly supplies all three allowed service filter values and both configured relation rules offer conflicting defaults for them. The full path must preserve `related_product="قطعه مرتبط D2"`, `category="سرویس صریح U4"`, and `car="مدل صریح V8"`; Enforcer must not overwrite any explicit filter while matching relation candidates.

## Plan

1. Read live workflow and T-240 post-cleanup snapshot. Require version `7b18855c-30ac-49a5-bb6e-1ec93b544d39`, 72 nodes / 90 edges, inactive/unpublished, TEMP disabled and latest Execution 2551. Check for existing T-241 execution and save a full pretest snapshot.
2. Reuse the same generic service-only setup with a synthetic message explicitly specifying related_product D2, category `سرویس صریح U4`, and car `مدل صریح V8`. Configure two service-targeting relation rules whose category/car defaults conflict with those explicit values; keep all prompts, models, Enforcer JS and field mappings unchanged.
3. Route existing TEMP input to Planner and Merge3 input 0; Planner → Merge3 input 1; Merge3 → Task Generator → Enforcer. Keep Enforcer output terminal.
4. Assert Planner selects one service_request; Task Generator uses exact explicit values for all three allowed filters; Enforcer preserves every explicit value and does not replace it with any relation default. Only expected synthetic path nodes may run.
5. Save pre-cleanup evidence and restore exact T-240 baseline code/state/routes. Verify 72 nodes / 90 edges, exact node/settings/connection parity including If.main order, inactive/unpublished and guards unchanged; save post-cleanup snapshot. No production logic edits unless a defect is reproduced.
