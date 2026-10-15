# NEXT ACTION — T-257: service-only empty/no-match response

## Latest verified state

T-256 PASS (Execution 2568), 8/8. The Enforcer mapped `POLICY_CATALOG_NAME="Policy Z1"` to the configured `policy_catalog.Name` alias, emitted no service-specific filters, and stopped at the Enforcer. Cleanup PASS: workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `60ca6f72-2906-40b1-b54c-9a7946fc1fd7`, 72 nodes / 90 total edges, inactive/unpublished, zero triggers, both TEMP nodes disabled, exact graph parity. See the T-256 snapshot/evidence files.

T-253 found an unsupported incoming filter leak (7/9); T-254 fixed it (9/9). T-255 passed (9/9) the case-insensitive supported alias + unknown filter regression. Both fixes remain in Enforcer and T-256 proves config-driven mapping works on another domain.

## Project goals that govern next tests

Do not invent a project goal or use an arbitrary test count. The repository already defines:
- 9 base success criteria in `ANSWER_SYSTEM_DESIGN.md` §1;
- 13 Answer System acceptance scenarios in `ANSWER_SYSTEM_DESIGN.md` §8;
- 5 retrieval acceptance areas A–E in `RETRIEVAL_BASELINE.md`.

Their current evidence and gaps are tracked in `ACCEPTANCE_MATRIX_STATUS.md`. One execution does not equal one acceptance criterion; variants may be needed. CRM resolution using real history stays DEFERRED until the real CRM data is available. `technical_specs` remains out of active scope. Keep the workflow inactive/unpublished and do not send real Bale messages or write to Sheets/CRM/Qdrant.

## T-257 hypothesis and harness

Acceptance matrix item 4 is only partially covered: product empty/no-match is documented at T-116, but the corresponding service-only empty/no-match response is not closed by that evidence. Use the existing Answer System path with a synthetic static `retrieval-aggregation/1.0.0` envelope where service is requested and status is `empty` with `result_count=0`. No live retrieval is allowed. Assert the answer does not claim service is unavailable/out of stock, the requested part stays unresolved or otherwise explicitly disclosed per the contract, and Guard/diagnostics preserve the empty status. Inspect live nodes/connections and the T-116 fixture/output shape first; do not redesign the workflow or repeat previously passing product-empty tests. Save full pretest snapshot, input/output evidence, then cleanup and live parity check.
