# NEXT ACTION — T-277: expand mixed-domain partial/error permutations

## Latest verified state

T-276 direct Product/Service lookup subworkflow probes: 13/13 assertions passed across six pinned runs (Product success/empty/error-shaped payload; Service success/empty/error-shaped payload). Valid empty results remained successful with count=0; error-shaped responses lacking `products[]` or `services[]` failed closed rather than converting to empty. Evidence: `backups/bale_crm_2_t276_execution2596_2601_precleanup_2026-10-15.json`.

R-276 overall remains PARTIAL because the parent-level four Product/Service `Execute Workflow` caller nodes were not invoked. The supported parent `test_workflow` pin-data inventory lists those caller nodes as normally executed, so a parent test would call the child subworkflow and can reach the configured HTTP gateway. Do not call live lookup endpoints or change subworkflow architecture to bypass this limitation. T-257/T-259 remain Answer System regression controls, not caller tests.

T-280 also PASS (11/11) for a paired historical source/index snapshot: 50 source rows and 50 Qdrant points, IDs 2001–2050, 550 field comparisons and zero mismatches. Snapshot date is 2026-10-10; no claim of current freshness after that date.

## Objective — Answer System gates 3 and 6

Cover the complementary mixed-domain condition not already demonstrated by T-269: one required domain errors or returns valid empty/partial while the other returns successful source-backed facts. Preserve all supported facts and field attribution; keep each failed/missing request unresolved; no error-to-empty collapse, fabricated value or unavailable claim.

## First action

Reuse the exact four-part T-267 fixture as the base. Inspect T-269 Execution 2582 and T-267 Execution 2580 raw envelopes and the latest post-cleanup main workflow. Build one synthetic variant where `workspace` fails but `course_session` remains successful, changing only the affected domain's retrieval status and records. Run through the existing isolated TEMP → Answer System → Response Guard path; no lookup caller should run.

## Definition of Done

- Successful domain facts remain present exactly once and attributed to the correct source ID/fields.
- Failed/empty/partial domain request parts remain unresolved; no invented numeric values or no-match/unavailability inference.
- The error case remains distinct from a valid empty result.
- Answer is `partial` and Guard `review_required` when required retrieval failed or remains unresolved.
- No live lookup, source write, Qdrant/Sheet/CRM I/O, integration, sender or activation.
- Save raw executions and snapshots; restore TEMP code/routing and confirm inactive/unpublished, 72 nodes / 91 edges, TEMP nodes disabled, Knowledge Builder route restored and Response Guard disconnected.
