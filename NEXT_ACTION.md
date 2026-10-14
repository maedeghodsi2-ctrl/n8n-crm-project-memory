# NEXT ACTION — T-233: relation-rule ambiguity/tie regression after Enforcer fix

## Latest state — T-232 PASS; full-path Enforcer fix confirmed; cleanup verified (Execution 2543; 2026-10-14)

- Planner correctly returned service_catalog|required, no optional domains, and one assigned service_request. Task Generator preserved explicit `related_product="قطعه مرتبط D2"` but omitted category/car; patched Enforcer added `category="سرویس عمومی"` and `car="مدل X7"`.
- **PASS 15/15 assertions.** Only TEMP Trigger/Input, both model/agent pairs, Merge3 and Enforcer ran. No retrieval/integration nodes ran.
- Cleanup PASS at `260f1654-e0d5-409b-af9c-0e773f595a96`, inactive/unpublished, 72 nodes / 90 connections, exact node and graph parity with T-232 pretest except the approved Enforcer change. TEMP disabled and original routes/code restored.
- Evidence: `backups/bale_crm_2_t232_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t232_preexecution_full_path_enforcer_fix_2026-10-14.json`; `backups/bale_crm_2_t232_execution2543_precleanup_2026-10-14.json`; `backups/bale_crm_2_t232_execution2543_postcleanup_2026-10-14.json`.

## T-233 hypothesis

The T-231 change treats any existing non-empty configured `related_*` target filter as a signal for relation rules that target that domain. With multiple configured rules targeting the same domain, this may admit multiple candidates. The existing tie logic should apply only constraints identical across all highest-scoring candidates and fail closed on conflicting category/car values. Test that behavior before considering the Enforcer fix complete.

## T-233 plan

1. Re-read live workflow, T-232 clean snapshot and execution history; confirm 72 nodes / 90 connections, inactive/unpublished, TEMP disabled and latest execution 2543. Save the full pretest snapshot.
2. Use a new synthetic fixture that has two relation rules targeting `service_catalog` with different category/car values, and a partial service task containing only explicit related_product D2. Add no nodes and do not change Enforcer code, prompts or model.
3. Run direct TEMP → Merge3 inputs 0/1 → Enforcer with Enforcer output terminal. No Planner/Task Generator model or downstream integrations should run.
4. Assert explicit related_product is preserved, no arbitrary conflicting category/car is chosen, and only constraints identical across top candidates are emitted. Record the actual candidate tie behavior.
5. Restore the exact T-232 baseline routes/code, disable TEMP nodes, and verify 72 nodes / 90 connections; all node/config/connection parity except the approved Enforcer change. Save pre-cleanup and post-cleanup evidence.

No code change is authorized in T-233 unless the ambiguity test proves a separate specific defect.
