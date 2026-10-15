# NEXT ACTION — read-only live-state refresh, then choose only a demonstrably safe next step

## Latest verified project checkpoint

T-283 evidence closeout is recorded in `BASE_PHASE_ACCEPTANCE_CLOSEOUT.md`. The 18 goal groups are reconciled: 13 have scoped positive PASS evidence (72.2%); five remain PARTIAL. The ten roadmap tasks are six PASS, three PARTIAL and one BLOCKED. This is not a release-readiness percentage.

Relevant retained work:
- T-279 Candidate D / Execution 2595: provider promptTokens 4,382→3,830 (−12.60%), 9/9 assertions, quality preserved on the fixed four-part synthetic request, cleanup checks all pass.
- T-280 / historical Execution 2102: 50 Service source rows vs 50 Qdrant points, IDs 2001–2050, 550 field comparisons and zero mismatches; snapshot date is 2026-10-10, not a current-freshness guarantee.
- T-281: broader live top-k ranking remains PARTIAL because no safe read-only Qdrant route is available.
- T-282: 52/52 assertions over eight pinned Product Indexer executions (2606–2613); all HTTP requests were pinned, zero network requests/writes. This proves filter builder/parser behavior only, not live Qdrant semantics.
- T-278: BLOCKED because there is no existing non-Product/Service adapter. Do not create one in this phase.

## First action

Call `get_workflow_details` read-only for main workflow `5JoiNHqrA5YFLnYS` and verify its identity, version, active/unpublished status, node/edge counts, TEMP disabled flags, original routes, and disconnected Response Guard against `backups/bale_crm_2_t282_filter_matrix_summary_2026-10-15.json` and the most recent recorded main snapshot. A fresh read failed internally during T-283; do not represent the last stored version as a new live observation.

## Test-selection rule

Do not create an execution merely to keep moving. Once the read-only state refresh succeeds, continue only if a remaining acceptance gap has a supported safe route:
- R-276 parent-call error tests only with a safe mock/pin mechanism that demonstrably prevents child HTTP calls;
- R-281/R-282 live ranking/matching only with a supported read-only Qdrant query;
- R-278 only if an already-existing authorized adapter is discovered—do not design a new one.

If none is available, preserve those residuals as PARTIAL/BLOCKED and do not unpin HTTP, call live gateways, write Sheets/CRM/Qdrant, activate/publish, or send messages. CRM-history resolution remains DEFERRED; `technical_specs` remains OUT_OF_SCOPE.
