# NEXT ACTION — T-232: full-path regression after Enforcer fix

## Latest state — T-231 PASS; Enforcer code fix retained; cleanup verified (Execution 2542; 2026-10-14)

- Direct isolated T-230 failure was fixed by one generic change to the existing Enforcer code: a present mapped `related_*` target filter can identify the relation despite an explicit-value/default conflict, and target-prefixed constraints score against targetDomain.
- T-231 reused the exact incomplete synthetic task and passed 10/10 assertions: explicit related_product was preserved; relation-derived category/car were added. Only TEMP Trigger/Input, Merge3 and Enforcer executed.
- Cleanup PASS at `41e1c07f-a216-4329-ac61-36f2f5b8400e`, inactive/unpublished, 72 nodes / 90 edges, full node/connection parity with T-230 clean baseline except approved Enforcer JS change, TEMP disabled and original code/routes restored.
- Evidence: `backups/bale_crm_2_t231_pretest_enforcer_candidate_selection_2026-10-14.json`; `backups/bale_crm_2_t231_postpatch_preexecution_snapshot_2026-10-14.json`; `backups/bale_crm_2_t231_preexecution_enforcer_fix_verification_2026-10-14.json`; `backups/bale_crm_2_t231_execution2542_precleanup_2026-10-14.json`; `backups/bale_crm_2_t231_execution2542_postcleanup_2026-10-14.json`.

## T-232 plan — verify fix in the existing Planner → Task Generator → Enforcer path

1. Re-read the live workflow, T-231 cleanup snapshot and execution history. Confirm no T-232 Execution exists; save a full clean snapshot.
2. Reuse the existing synthetic T-229 service-only request with explicit `related_product="قطعه مرتبط D2"` versus relation default `کالای نمونه C1`, category `سرویس عمومی`, car `مدل X7`. Do not modify prompts/models/configs in this test.
3. Wire TEMP input to Planner and Merge3 input 0; Planner → Merge3 input 1; Merge3 → Task Generator → Enforcer. Disconnect only Enforcer → Merge4 so Enforcer output is terminal. No retrieval/integration node may execute.
4. Assert Planner assignment correctness, Task Generator valid JSON and role, Enforcer final filters (explicit related_product preserved, category/car present), and that no other nodes ran. Save pre-cleanup execution evidence.
5. Cleanup must restore TEMP code/nodes/routes; verify exactly 72 nodes / 90 connections, inactive/unpublished, every node/config and connection equal T-231 clean baseline except the approved Enforcer code change. Save the post-cleanup snapshot.

If T-232 fails despite T-231's direct pass, compare exact Task Generator output against Enforcer input and form one new hypothesis; do not make a second change in the same test.
