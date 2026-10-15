# NEXT ACTION — T-276: error-versus-empty matrix across in-scope lookup callers

## Latest verified state

T-280 PASS (11/11 recomputed assertions) using the paired raw source/index outputs in historical Execution 2102. On the same read window (2026-10-10 19:19:02–19:19:06 UTC), the Services sheet had 50 rows and 50 unique `Service_ID` values 2001–2050; the Qdrant `services` scroll had 50 points, no next page, exact same ID set, and zero mismatch across 11 fields / 550 comparisons. Full paired data and metrics are stored in `backups/bale_crm_2_t280_service_source_index_audit_execution2102_2026-10-15.json`.

This is an exact, historical snapshot proof—not a fresh 2026-10-15 check. No indexing/upsert was executed, and no current source/index write was performed. Product IDs 1001–1020 remain a previously accepted pass; do not repeat them.

## Objective — Answer System gate 5 and Retrieval Baseline areas B/C

Test how each in-scope Product/Service lookup caller represents success, valid empty, and error, so error cannot be misrepresented as a true no-match or unavailability. Reuse T-257/T-259 and existing product/service results as controls rather than repeating accepted cases unchanged. Keep CRM-history and technical-spec paths outside this phase.

## First action

Read the live `bale_crm 2` graph, the configured Product/Service/CRM lookup caller nodes and their connected subworkflows, the existing T-257/T-259 raw evidence, and the prior caller-coverage matrix. Identify the six configured caller paths and mark each tested/not-tested by caller × status before staging anything. Select only the remaining in-scope Product/Service cases; use synthetic/pinned responses wherever supported.

## Definition of Done

- A caller-by-case matrix records the exact input, execution status, actual node output and valid-empty/error distinction.
- For each tested error, assert no fabricated record/price, no false no-match or out-of-stock/unavailable claim, and canonical unresolved intent/review-required status where warranted.
- A valid empty result remains distinct from an HTTP/credential/transport error.
- No CRM history or technical_specs scope expansion; mark those explicitly DEFERRED/OUT_OF_SCOPE.
- Save raw inputs/outputs and snapshots, restore temporary wiring, verify clean graph parity, and keep `bale_crm 2` inactive/unpublished with Response Guard disconnected.
- Do not execute any real send, live lookup side effect, external write, publish, or index/upsert action.
