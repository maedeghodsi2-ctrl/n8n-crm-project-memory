# NEXT ACTION — T-240: full-path no-relation-signal fail-closed regression

## Latest state — T-239 PASS; full-path inverse tie verified; cleanup complete (Execution 2550; 2026-10-14)

- Two tied rules shared category `سرویس عمومی مشترک` but conflicted on car (`مدل X7` / `مدل Y9`). Task Generator preserved explicit D2 with no category/car; Enforcer added only the shared category. PASS 23/23.
- Cleanup PASS at `026b7e68-1ac5-4bed-b4bd-18a0f6e3f568`, inactive/unpublished, 72 nodes / 90 edges, exact node/connection parity with T-238 baseline, TEMP disabled and original routes restored.
- Evidence: `backups/bale_crm_2_t239_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t239_preexecution_inverse_partial_relation_intersection_2026-10-14.json`; `backups/bale_crm_2_t239_execution2550_precleanup_2026-10-14.json`; `backups/bale_crm_2_t239_execution2550_postcleanup_2026-10-14.json`.

## Hypothesis

T-236 showed in an isolated Enforcer test that no relation signal should yield no default filters. T-240 tests the full Planner → Task Generator → Enforcer path with a generic service request that contains no relation/entity signal, while relation rules still exist in Business Config. This verifies that upstream models also refrain from hallucinating a relation signal or injecting rule defaults.

## Plan

1. Read T-239 post-cleanup and live workflow. Require version `026b7e68-1ac5-4bed-b4bd-18a0f6e3f568`, 72 nodes / 90 edges, inactive/unpublished, TEMP disabled and latest Execution 2550. Check for existing T-240 execution and save a full pretest snapshot.
2. Reuse T-236's generic request: `یک خدمت عمومی را پیدا کن؛ هیچ محصول مرتبط، دارایی یا مشخصهٔ رابطه‌ای تعیین نشده است.` Keep all configured relation rules, mappings and prompts unchanged; do not seed a task output so Planner and Task Generator execute normally.
3. Use the existing TEMP input → Planner and TEMP input → Merge3 input 0; Planner → Merge3 input 1; Merge3 → Task Generator → Enforcer. Enforcer output terminal.
4. Assert Planner selects service|required with one service_request assignment; Task Generator produces one generic service task with `filters={}`; Enforcer leaves `filters={}` and mission unchanged despite configured relation rules. Only intended synthetic path nodes may execute.
5. Save pre-cleanup evidence, restore exact T-239 baseline TEMP code/state and routes, verify 72 nodes / 90 edges and exact node/settings/connection parity including If.main order, inactive/unpublished and guards intact. Save post-cleanup snapshot. No production code edits unless the test reproduces a defect.
