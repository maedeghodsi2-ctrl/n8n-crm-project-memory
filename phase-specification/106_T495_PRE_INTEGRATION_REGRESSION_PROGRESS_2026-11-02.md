# T-495 — Pre-integration deterministic regression progress (2026-11-02)

## Status

**IN PROGRESS — not yet accepted as a regression bundle.** The previously accepted suite remains **44 groups / 542 assertions PASS_SCOPED** through T-494. T-495 reruns previously accepted coverage and does not add a new accepted test group or assertion total. All runs described below are candidate-only synthetic executions with mocked Agent outputs, no live provider and no external I/O.

## Confirmed regression cases

| Case | Execution | Verifier result | Notes |
|---|---:|---:|---|
| 1 — positive mixed Product + Service + purchase history | 3747 | **21/21 PASS** | Current Product and Service fields, customer purchase history and provenance stayed distinct; positive Guard passed. |
| 2 — required Service partial / omitted selected row | 3758 | **18/18 PASS** | Product price survives; unretained Service availability and duration are removed from answer/coverage and remain unresolved. |
| 3 — required Product retrieval error vs no-match | 3761 | **17/17 PASS** | QDRANT_TIMEOUT metadata survives all contexts; no false no-match/out-of-stock claim; historical purchase quantity is never treated as current stock. |
| 4A — selected same-row comparison positive control | 3762 | **13/13 PASS** | Exact selected Product row and cited non-empty comparison field authorize the comparative statement. |
| 5A — approved CRM Product-selection ask-now | 3772 | **16/16 PASS** | Only the exact CRM-approved clarification remains; both candidate prices/stock and evidence are suppressed; deferred budget is not asked. |
| 5B — unapproved deferred question negative control | 3774 | **16/16 PASS** | CRM ask_now=null; Strategy/Writer try to promote budget; Guard removes the question and budget unresolved item, preserves product_selection unresolved, and keeps review_required. |

## Defects discovered and corrections confirmed

1. **Partial required Service:** Execution 3754 exposed that the Guard removed unsupported availability but could leave a duration claim and keep Service parts covered without a retained selected row. The Guard now removes unsupported Service duration and reconciles availability/duration into unresolved when the selected Service source row was omitted. Final run 3758 passed 18/18.

2. **Retrieval error and historical quantity:** Execution 3760 exposed a phrase that reframed an old purchase quantity as current Inventory. The Guard now preserves the historical purchase as history only and emits `historical_quantity_not_used_as_current_inventory`. Final run 3761 passed 17/17.

3. **Approved ambiguous Product clarification:** Execution 3771 showed that a CRM-approved `product_selection` ask_now plus multiple current Product candidates must suppress all candidate price/Inventory facts, coverage and evidence until the customer chooses. Guard now returns only the exact approved clarification. Final run 3772 passed 16/16.

4. **Deferred question promotion:** Execution 3773 showed that an unapproved deferred budget item could be removed from the answer but still remain incorrectly in `unresolved_requests`. Guard now removes deferred CRM keys from current covered/unresolved ledgers when CRM has no ask_now, while retaining unrelated unresolved Product selection. Final run 3774 passed 16/16.

5. **Unselected-row comparison negative control:** Execution 3765 reached the Guard, which correctly removed the unsupported comparison, unselected evidence ID and coverage. The run then failed in the verifier with `Invalid regular expression flags` caused by an unescaped slash in the verifier regex. The verifier text was corrected, but the final rerun has **not** been confirmed. Do not count 3765 as a pass. A pre-restage backup exists at `backups/bale_crm_2_t495_case4b_before_restage_2026-11-02.json`.

## CRM ask-now contract clarification

In Case 5A, Strategy may retain `deferred_question_field_keys=["budget"]` as a planning signal. This does not grant Writer permission to ask it. The authorized source remains `Build Response Writer Context.crm_question_decision.ask_now`. The corrected verifier distinguishes Strategy's deferred signal from CRM-approved ask_now. This is intentional and does not add a current unresolved budget request.

## Last confirmed safety state and blocker

- Last confirmed candidate immediately after Case 5B Execution 3774: version **ef64bba0-8c11-40d2-a242-e3d5cf15ae49**, inactive, unpublished, 10 Code/Manual Trigger nodes.
- An attempt to restage Case 4B was initiated afterward with a pre-restage snapshot, but the MCP tool did not return a confirmed update result. Subsequent n8n reads and execution-history calls returned `The tool failed internally`. Therefore the current live candidate fixture/version after that attempt is **not verified**.
- The main workflow was not targeted by any T-495 mutation or execution. Last recorded main version remains **324105a6-55fb-40f4-a1ae-913474dedbbb**, inactive/unpublished, 70 nodes, but no fresh main read-back was possible during the tool outage.
- Do not execute, activate or publish main. Do not count T-495 complete until Case 4B is rerun and the complete critical regression bundle has passed. After n8n access returns: read candidate and execution history first; determine whether Case 4B is already staged/executed; inspect 3765 and any later run; rerun only if needed; then complete remaining critical bundle and cleanup fixture/mock nodes.

## Relevant T-495 snapshots

- `backups/bale_crm_2_t495_pre_deterministic_regression_bundle_2026-11-02.json`
- `backups/bale_crm_2_t495_case1_pre_positive_mixed_2026-11-02.json`
- `backups/bale_crm_2_t495_case2_pre_partial_required_service_2026-11-02.json`
- `backups/bale_crm_2_t495_case2_fail_3754_pre_service_duration_guard_fix_2026-11-02.json`
- `backups/bale_crm_2_t495_case3_pre_retrieval_error_vs_no_match_2026-11-02.json`
- `backups/bale_crm_2_t495_case3_fail_3760_pre_history_inventory_reframe_2026-11-02.json`
- `backups/bale_crm_2_t495_case4a_pre_selected_same_row_comparison_2026-11-02.json`
- `backups/bale_crm_2_t495_case4b_failed_3765_pre_verifier_fix_2026-11-02.json`
- `backups/bale_crm_2_t495_case4b_before_restage_2026-11-02.json`
- `backups/bale_crm_2_t495_case5a_pre_guard_fix_2026-11-02.json`
- `backups/bale_crm_2_t495_case5a_pass_guard_3771_pre_verifier_alignment_2026-11-02.json`
- `backups/bale_crm_2_t495_case5b_fail_3773_pre_deferred_unresolved_guard_fix_2026-11-02.json`
- `backups/bale_crm_2_t495_case5b_pre_unapproved_deferred_question_2026-11-02.json`

