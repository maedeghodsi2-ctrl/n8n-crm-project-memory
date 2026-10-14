# NEXT ACTION — T-237: tied candidates with only partially shared constraints

## Latest state — T-236 PASS; Enforcer fails closed when there is no relation signal; cleanup verified (Execution 2547; 2026-10-14)

- Generic synthetic service task had empty filters and no relation values in current message or mission despite a configured relation rule. Enforcer left the task unchanged; PASS 16/16.
- Cleanup PASS at `394faf87-55dd-4a33-b5db-17d47dc3dc94`: inactive/unpublished, 72 nodes / 90 edges, exact parity with T-235 baseline, TEMP disabled and original paths restored.
- Evidence: `backups/bale_crm_2_t236_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t236_preexecution_no_relation_signal_2026-10-14.json`; `backups/bale_crm_2_t236_execution2547_precleanup_2026-10-14.json`; `backups/bale_crm_2_t236_execution2547_postcleanup_2026-10-14.json`.

## T-237 hypothesis

T-233/T-234 tested two tied candidates with both shared and conflicting values; T-235 tested a unique higher-scoring winner; T-236 tested no applicable relation. T-237 tests partial intersection: two equal-score relation candidates both provide the same car, but only one provides a usable category. The Enforcer should add only the car common to every best candidate and omit the category rather than applying a one-sided constraint.

## T-237 plan

1. Re-read live workflow, T-236 post-cleanup snapshot and execution history. Require version `394faf87-55dd-4a33-b5db-17d47dc3dc94`, 72 nodes / 90 edges, inactive/unpublished, TEMP disabled and latest Execution 2547. Check no T-237 execution and save a full pretest snapshot.
2. Reuse the direct TEMP → Merge3 inputs 0/1 → Enforcer-only harness with one synthetic required service task containing explicit `related_product="قطعه مرتبط D2"`.
3. Provide two equal-score target rules: both have a configured related_* value and the same car `مدل X7`; one has category `سرویس عمومی A`, the other leaves category empty/absent. Do not change Enforcer JS, prompts, models, or mapping.
4. Assert the shared car is added, category remains absent, explicit related_product is preserved, valid task contract remains unchanged and only the four synthetic nodes execute.
5. Save pre-cleanup evidence; restore exact T-236 baseline code/routes, disable TEMP nodes and verify 72 nodes / 90 connections, full node/connection parity, inactive/unpublished, fail-closed Switch and Response Guard unchanged. Save post-cleanup snapshot.
