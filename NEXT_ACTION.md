# NEXT ACTION — T-238: full-path partial relation intersection regression

## Latest state — T-237 PASS; one-sided relation constraints omitted; cleanup verified (Execution 2548; 2026-10-14)

- Two tied synthetic rules shared car `مدل X7`, but only one supplied category. Enforcer preserved explicit `related_product="قطعه مرتبط D2"`, added the shared car and omitted category. PASS 17/17.
- Cleanup PASS at `2c160f01-7b3d-4e57-9b0e-64099705ba64`, inactive/unpublished, 72 nodes / 90 edges, exact baseline parity, TEMP disabled and original routes restored.
- Evidence: `backups/bale_crm_2_t237_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t237_preexecution_partial_relation_intersection_2026-10-14.json`; `backups/bale_crm_2_t237_execution2548_precleanup_2026-10-14.json`; `backups/bale_crm_2_t237_execution2548_postcleanup_2026-10-14.json`.

## T-238 hypothesis

T-237 proved the Enforcer intersection logic in isolation. T-238 reuses the same partial-intersection relation setup through the complete existing Planner → Merge3 → Task Generator → Enforcer path to verify the actual handoff and that upstream agents do not invent the one-sided category.

## T-238 plan

1. Read live workflow, T-237 post-cleanup snapshot and execution history. Require version `2c160f01-7b3d-4e57-9b0e-64099705ba64`, 72 nodes / 90 edges, inactive/unpublished, TEMP disabled and latest Execution 2548. Save a full pretest snapshot.
2. Reuse an existing generic service-only fixture from the T-229/T-232 full-path test. Keep the message focused on explicit `related_product="قطعه مرتبط D2"`. Configure two `service_catalog`-targeting rules with the same car `مدل X7`, one category present and the other category absent; both relation targets have a non-empty related_* field.
3. Keep all production prompts, Enforcer JS, models and field mappings unchanged. TEMP Caller Test Input should branch to Planner and Merge3 input 0; Planner output uses Merge3 input 1; Merge3 → Task Generator → Enforcer. Enforcer output is terminal.
4. Assert Planner emits service_catalog|required with one service_request assignment, Task Generator keeps explicit D2 and does not promote the one-sided category, and Enforcer yields D2 + shared car only. Assert only TEMP Trigger/Input, Planner model/Agent, Merge3, Task Generator model/Agent and Enforcer execute; no retrieval/integration runs.
5. Save pre-cleanup evidence. Restore exact T-237 baseline routes and TEMP code/state, compare every node/connection, require 72 nodes / 90 edges, inactive/unpublished and guards intact, then save post-cleanup snapshot. No production code change unless a clear new defect is reproduced.
