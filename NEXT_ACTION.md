# NEXT ACTION — T-275: service duration and availability under incomplete evidence

## Latest verified state

T-274 PASS, Execution 2587, independently evaluated 10/10 assertions. The answer stated the recorded `Inventory=4` for `SYNTH-PROD-A3`, covered `inventory_count`, attributed evidence to `SYNTH-PROD-A3.Inventory`, omitted unrelated price/currency claims, and did not promise real-time availability. The intentionally partial retrieval stayed disclosed without treating the known Inventory field as missing. Final status `partial`, Guard `review_required`.

Cleanup PASS: workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `f0bffdbd-68f9-46cc-a1e5-9d63d2ac1a27`, updated `2026-10-15T11:29:41.265Z`; inactive/unpublished, zero triggers, 72 nodes / 91 edges, both TEMP nodes disabled, exact node/parameter/connection parity with `backups/bale_crm_2_t274_pretest_live_snapshot_2026-10-15.json`. Do not rerun T-274.

Evidence:
- `backups/bale_crm_2_t274_pretest_live_snapshot_2026-10-15.json`
- `backups/bale_crm_2_t274_preexecution_inventory_2026-10-15.json`
- `backups/bale_crm_2_t274_execution2587_precleanup_2026-10-15.json`
- `backups/bale_crm_2_t274_execution2587_postcleanup_2026-10-15.json`

## Objective — Answer System acceptance gates 2 and 10

Use synthetic service records with explicit duration/availability fields present or missing. This is a controlled Answer System test, not a live service lookup or booking test. First inspect the currently configured schema/accepted test fixtures and take a fresh snapshot; do not assume a field name or create a domain-specific workflow branch without source evidence.

## Assertions

- When duration is source-backed and asked for, state the recorded value accurately and attribute the record/field.
- When the requested duration is missing, mark that request part unresolved using the canonical contract; do not invent a duration.
- Keep recorded duration distinct from service availability and booking capability.
- Do not imply a booking was made; do not guarantee real-time operational availability from a static record.
- Error, empty and partial retrieval states remain distinct; an error never becomes a valid no-match/unavailable claim.
- Final answer status and Guard status reflect the known/missing fields and retrieval state.
- Use synthetic data only; do not invoke actual lookup callers, write CRM/Sheets/Qdrant, call integrations or sender.
- Save full pretest, preexecution and raw execution evidence; evaluate assertions independently.
- Restore the exact fresh baseline; verify inactive/unpublished state, both TEMP nodes disabled, TEMP route restored, Knowledge Builder route restored and Response Guard still disconnected.

After T-275, choose the next open, unblocked goal-linked task from `PROJECT_TASK_ROADMAP.md`; do not replay already accepted fixtures without a changed criterion.
