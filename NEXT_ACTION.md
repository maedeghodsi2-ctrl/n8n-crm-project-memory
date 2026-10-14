# NEXT ACTION — T-238: full-path partial relation intersection regression

## Latest state — T-237 PASS; one-sided relation constraints omitted; cleanup verified (Execution 2548; 2026-10-14)

- Two tied synthetic rules shared car `مدل X7`, but only one supplied category. Enforcer preserved explicit `related_product="قطعه مرتبط D2"`, added the shared car and omitted category. PASS 17/17.
- Cleanup PASS at `2c160f01-7b3d-4e57-9b0e-64099705ba64`, inactive/unpublished, 72 nodes / 90 edges, exact baseline parity, TEMP disabled and original routes restored.
- Evidence: `backups/bale_crm_2_t237_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t237_preexecution_partial_relation_intersection_2026-10-14.json`; `backups/bale_crm_2_t237_execution2548_precleanup_2026-10-14.json`; `backups/bale_crm_2_t237_execution2548_postcleanup_2026-10-14.json`.

## Hypothesis

T-237 proved the Enforcer intersection logic in isolation. T-238 reuses the same partial-intersection relation setup through the full Planner → Merge3 → Task Generator → Enforcer path to verify the handoff and ensure upstream agents do not invent a one-sided category.

## Plan

1. Re-read live workflow, T-237 post-cleanup snapshot and execution history. Require version `2c160f01-7b3d-4e57-9b0e-64099705ba64`, 72 nodes / 90 edges, inactive/unpublished, TEMP disabled and latest Execution 2548. Check for an existing T-238 run and save a full pretest snapshot.
2. Reuse an existing generic service-only fixture. Keep the message focused on explicit `related_product="قطعه مرتبط D2"`. Configure two rules targeting `service_catalog`, both with car `مدل X7` and non-empty related_* signals, but only one with a category.
3. Do not change prompts, models, Enforcer JS or field mappings. TEMP Caller Test Input branches to Planner and Merge3 input 0; Planner output goes to Merge3 input 1; Merge3 → Task Generator → Enforcer; Enforcer output terminal.
4. Assert Planner outputs `service_catalog|required` with one service request assignment; Task Generator preserves D2 and does not promote the one-sided category; Enforcer yields D2 + shared car only. Only TEMP, Planner/model, Merge3, Task Generator/model and Enforcer may execute; no retrieval/integration.
5. Save pre-cleanup evidence, restore exact T-237 baseline routes and TEMP code/state, verify 72 nodes / 90 connections, full parity, inactive/unpublished and guards unchanged; save post-cleanup snapshot. No production code change unless a new defect is reproduced.
