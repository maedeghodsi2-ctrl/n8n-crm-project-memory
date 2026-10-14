# NEXT ACTION — T-243: full-path relation constraint alias allowlist regression

## Latest state — T-242 PASS; uniquely highest-scoring relation candidate selected in full path; cleanup complete (Execution 2553; 2026-10-14)

- One relation candidate with a unique source-name match plus related_* signal outscored two candidates with only related_* signals. Planner returned one service_request; Task Generator preserved explicit D2; Enforcer added winning category `سرویس برنده W1` and car `خودروی برنده C1`, without losing-candidate values.
- PASS 22/22. Cleanup PASS at `191121d1-8e01-4e81-8a0b-fb1d74f53d4d`: inactive/unpublished, 72 nodes / 90 edges, exact node/connection parity with T-241 baseline, TEMP disabled and original routes/code restored.
- Evidence: `backups/bale_crm_2_t242_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t242_preexecution_highest_score_relation_candidate_2026-10-14.json`; `backups/bale_crm_2_t242_execution2553_precleanup_2026-10-14.json`; `backups/bale_crm_2_t242_execution2553_postcleanup_2026-10-14.json`.

## Hypothesis

The Enforcer maps relation constraints only through aliases declared in the target domain's `filter_fields` / `optional_filter_fields`. T-243 will verify this in the full path: a highest-scoring relation candidate supplies two supported service fields (category and car) plus one target-prefixed field that has no allowed alias. Only supported values should appear in final filters; the unsupported relation field must not be copied into filters or alter Task Generator/Enforcer schemas.

## Plan

1. Re-read live workflow and T-242 post-cleanup baseline. Require version `191121d1-8e01-4e81-8a0b-fb1d74f53d4d`, 72 nodes / 90 edges, inactive/unpublished, TEMP disabled and latest Execution 2553. Check for existing T-243 execution and save a full pretest snapshot.
2. Reuse the generic service-only highest-score fixture structure. Keep explicit `related_product="قطعه مرتبط D2"`; configure the winning source-name candidate with category `سرویس مجاز U3`, car `مدل مجاز V5`, and an extra target-prefixed relation field `service_catalog_unmapped="غیرمجاز Q8"` that has no configured alias. Keep lower candidates generic/low score.
3. Do not change prompts, models, Enforcer JS or field mappings. Use existing TEMP input → Planner and Merge3 input 0; Planner → Merge3 input 1; Merge3 → Task Generator → Enforcer; keep Enforcer output terminal.
4. Assert winner category/car and explicit D2 appear; `service_catalog_unmapped` / `unmapped` is absent from filters and not emitted as an unknown key. Planner returns one service_request. Only expected synthetic path nodes run.
5. Save pre-cleanup evidence, restore exact T-242 baseline code/state/routes, verify 72 nodes / 90 edges, exact node/connection parity and If.main order, inactive/unpublished and guards unchanged; save post-cleanup snapshot. No production Enforcer edit unless a genuine defect is reproduced.
