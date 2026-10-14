# NEXT ACTION — T-242: full-path highest-score relation-candidate precedence

## Latest state — T-241 PASS; explicit filters preserved over conflicting defaults; cleanup complete (Execution 2552; 2026-10-14)

- User explicitly specified `related_product="قطعه مرتبط D2"`, `category="سرویس صریح U4"` and `car="مدل صریح V8"`; both service-targeting relation rules had conflicting defaults.
- PASS 22/22. Planner selected one assigned service_request; Task Generator emitted the explicit values; Enforcer preserved all three unchanged.
- Cleanup PASS at `63584417-0ab7-470e-a6ee-83fceab36303`, inactive/unpublished, 72 nodes / 90 edges, exact node/connection parity with T-240 baseline, TEMP disabled and original paths restored.
- Evidence: `backups/bale_crm_2_t241_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t241_preexecution_explicit_filter_precedence_2026-10-14.json`; `backups/bale_crm_2_t241_execution2552_precleanup_2026-10-14.json`; `backups/bale_crm_2_t241_execution2552_postcleanup_2026-10-14.json`.

## Hypothesis

T-235 verified that Enforcer chooses a uniquely highest-scoring relation rule over lower candidates in isolation. T-242 will exercise the same logic through the full Planner → Task Generator → Enforcer path. A uniquely named source relation must outscore two related_*-only candidates. The explicit related_product supplied by the user remains the target filter; only the winning rule's supported category/car constraints should be considered, and lower candidate-only constraints must not bleed into output.

## Plan

1. Read live workflow and T-241 post-cleanup baseline. Require version `63584417-0ab7-470e-a6ee-83fceab36303`, 72 nodes / 90 edges, inactive/unpublished, TEMP disabled and latest Execution 2552. Check for an existing T-242 execution and save a full pretest snapshot.
2. Build a generic synthetic service-only fixture with explicit `related_product="قطعه مرتبط D2"` and three relation candidates targeting service_catalog: one unique source-name match that should score above two unrelated source-name candidates with only a related_* relevance signal. Keep prompts/models/Enforcer code/field mappings unchanged.
3. Route TEMP input to Planner and Merge3 input 0; Planner → Merge3 input 1; Merge3 → Task Generator → Enforcer; keep Enforcer output terminal.
4. Assert Planner selects only service|required, Task Generator preserves explicit D2, and Enforcer output reflects only the highest-scoring winner's mapped constraints. No lower candidate's category/car may be injected. Only intended full-path synthetic nodes may run.
5. Save pre-cleanup evidence, restore exact T-241 baseline code/state/routes, verify 72 nodes / 90 edges and node/connection parity including If.main order, inactive/unpublished and guards unchanged; save post-cleanup snapshot. Do not modify production Enforcer or prompts unless a new failure is reproduced.
