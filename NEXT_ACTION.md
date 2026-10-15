# NEXT ACTION — T-258: service-only retrieval error remains distinct from empty

## Latest verified state

T-257 PASS (Execution 2569), 13/13, closed the service-only branch of Answer System acceptance matrix item 4. Static retrieval envelope had only service requested, status `empty`, result_count 0, no service records. Final answer truthfully reported no matching record in current data and explicitly avoided claiming the service is unavailable. `answer_status=unable_to_verify`, covered empty, unresolved service record existence, no invented price/duration. The answer path ended at Response Guard without live retrieval or external writes.

Cleanup PASS: workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `d6078828-415e-46a2-8c35-0919459ce86a`; inactive/unpublished, zero triggers, 72 nodes / 90 edges, both TEMP nodes disabled, exact node/connection parity with the T-256 baseline. Evidence lives in the four T-257 snapshot/evidence files.

## Goal and test hypothesis

Continue against the defined goals rather than an arbitrary execution count. T-258 covers Answer System acceptance matrix item 5, whose existing proof is product-scoped: a service-only `retrieval.domains.service.status="error"`, zero records, explicit synthetic lookup error must remain distinguishable from `empty`, be honestly disclosed as a retrieval failure, not be converted to “no matching record” as if the query completed, and must not imply the service is unavailable. Require `answer_status=unable_to_verify` (or another explicitly correct incomplete state), empty coverage, a service-related unresolved request, and no invented price/duration. Use the Answer System synthetic harness only; do not invoke any lookup, write, sender or production path. First inspect T-084/T-117 evidence and exact service error contract, create fresh pretest snapshot, run once, capture raw outputs, cleanup, and verify exact graph parity.

## Project-goal map

Reference: `ACCEPTANCE_MATRIX_STATUS.md` (13 Answer System gates and Retrieval Baseline A–E). Real CRM-history resolution remains deferred until real CRM history is available; `technical_specs` remains future scope. Keep workflow inactive/unpublished and external sender disconnected.
