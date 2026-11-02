## Final reconciliation after T-500 (2026-11-02)

- T-495 bundle remains COMPLETE: 7/7, 119/119. Final 4B negative execution is 3775, 18/18.
- T-496/T-497/T-498/T-499 integration and read-back are complete. The T-498 mirror suite recorded in the authoritative checkpoint comprises eight unique scenarios, 149/149; all three Context nodes use fixed-point telemetry convergence. T-499 brought the tested candidate Guard into main.
- **Post-Guard parity verification:** T-500 final mixed Product/Service/history execution 3802 passed 39/39. Additional final Guard tests 3805 partial Service passed 18/18 and 3806 retrieval error vs no-match passed 17/17. Exact telemetry equaled actual JSON size in all three Contexts; no external I/O/live provider.
- Candidate cleanup and static parity passed. Main remains inactive/unpublished, 70 nodes; candidate remains inactive/unpublished, 10 nodes. No main execution.

# T-495 through T-500 — deterministic regression, integration and closure report (2026-11-02)

## Final status

**T-495 PASS_SCOPED (119/119); T-496/T-497 PASS_SCOPED; T-498 PASS_SCOPED (187/187 across ten unique mirror scenarios); T-499 reconciliation complete; T-500 final synthetic check 3801 PASS (21/21). Full Response Builder closure remains BLOCKED by the main Guard source/routing gap and independent release gates.**

Accepted project baseline remains **44 groups / 542 assertions PASS_SCOPED through T-494**. T-495 and T-498 are regression/mirror reruns and do not add unique accepted groups/assertions.

## T-495 — pre-integration regression bundle

| Case | Execution | Assertions | Result |
|---|---:|---:|---|
| Positive mixed Product + Service + purchase history | 3747 | 21/21 | PASS |
| Required Service partial / omitted selected row | 3758 | 18/18 | PASS |
| Required Product retrieval error vs no-match | 3761 | 17/17 | PASS |
| Selected same-row comparison positive | 3762 | 13/13 | PASS |
| CRM-approved ambiguous Product ask-now | 3772 | 16/16 | PASS |
| Unapproved deferred budget question | 3774 | 16/16 | PASS |
| Unselected-row comparison negative | 3775 | 18/18 | PASS |
| **Total** |  | **119/119** | **PASS** |

## T-496/T-497 — main draft integration and static audit

- Integrated only Build Answer Context, Build Response Planning Context and Build Response Writer Context into main.
- Main version: **089514b7-43e2-47aa-b733-9556ce3d9303**, 70 nodes, inactive, unpublished.
- Only those three nodes differ from the pre-integration snapshot; node count, node names, all connections and the remaining 67 nodes are unchanged. All three Context nodes match the isolated candidate exactly.
- Current code lengths: Answer 21,019; Planning 17,079; Writer 23,119 characters. Each uses iterative serialized-telemetry convergence.

## T-498 — post-integration mirror matrix

| Scenario | Execution | Assertions | Result |
|---|---:|---:|---|
| T-488 retained-source / booking-question gate | 3781 | 20/20 | PASS |
| T-486 D6 compaction/provenance/recent-five positive | 3782 | 21/21 | PASS |
| T-487 requested-domain Planning gate | 3783 | 16/16 | PASS |
| T-493 greeting/open-complaint safety | 3784 | 24/24 | PASS |
| T-495 mixed Product/Service/history positive | 3785 | 21/21 | PASS |
| T-495 partial required Service | 3787 | 18/18 | PASS |
| T-495 unselected-row comparison negative | 3791 | 18/18 | PASS |
| T-495 retrieval error vs no-match | 3789 | 17/17 | PASS |
| T-495 approved CRM ask-now | 3793 | 16/16 | PASS |
| T-495 unapproved deferred CRM question | 3795 | 16/16 | PASS |
| **Total unique mirror assertions** |  | **187/187** | **PASS** |

Duplicate confirmations 3786, 3794, 3796, 3798, 3799 and 3801 are reruns and not included in the 187 unique assertions. Execution 3779 (old telemetry mismatch) and 3800 (stale T-494 verifier against different fixture) are diagnostic and excluded.

## T-499/T-500 — reconciliation and remaining blockers

- T-499 reconciled totals: **44 groups / 542 accepted assertions** through T-494; T-495/T-498 do not change that count.
- T-500 final fixed synthetic execution **3801**, 21/21, and static T-497 main read-back passed for the narrow integrated D6 Context scope.
- Full Response Builder closure remains **BLOCKED**: main Guard is 91,638 characters and lacks the four T-493/T-495 fixes present in the isolated candidate Guard (103,600 chars): open-complaint greeting/sales suppression; partial required-Service no-source reconciliation; CRM-approved ambiguous Product selection; and unapproved deferred CRM question suppression. Main Guard receives input from Response Writer Agent but has no outgoing connection. Guard/routing was explicitly excluded from T-496.
- Independent release gates: live Groq token/latency/native retry (D1/D2/D7/D8 partial); real semantic relevance (D3–D5 partial); native caller/transport, tenant/customer isolation and successful-delivery persistence (F6/R-276 partial); R-278 blocked. Booking/action remains unauthorized.
- Main stays inactive/unpublished; no main execution, live provider, external I/O, sender, CRM/Customer_State write or activation/publication. No Phase 2, extraction/data collection or Product Indexer work.

## Snapshots

- `backups/bale_crm_2_t495_pass_3775_pre_cleanup_2026-11-02.json`
- `backups/bale_crm_2_t495_final_clean_candidate_2026-11-02.json`
- `backups/bale_crm_2_t496_pre_integration_main_2026-11-02.json`
- `backups/bale_crm_2_t496_post_integration_main_T497_readback_2026-11-02.json`
- `backups/bale_crm_2_t498_final_clean_candidate_2026-11-02.json`
- `backups/bale_crm_2_t498_pass_3799_pre_cleanup_2026-11-02.json`
- `backups/bale_crm_2_t498_debug_pre_3779_repro_2026-11-02.json`
