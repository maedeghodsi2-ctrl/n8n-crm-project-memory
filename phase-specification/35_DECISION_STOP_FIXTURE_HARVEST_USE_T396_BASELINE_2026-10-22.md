# Decision: Stop Sequential Collection of Remaining Gemini Adapter Fixtures — 2026-10-22

**Decision:** Stop requesting FX-009 through FX-018 one pair at a time. The first eight fully received fixtures already expose systemic contract issues; collecting ten more before resolving them adds time without making an executable test possible.

## Latest evidence

- n8n static fixture audit Execution **3125**, workflow `Qa8xMXYYBfOLI4cD`.
- **18/20 structural assertions passed**, 2 failed because FX-005 and FX-006 lack history inputs needed to test their advertised scenarios.
- 21 findings were recorded, 11 classified as blockers.
- Evidence: [Execution 3125 JSON](../backups/fx_adapter_fixture_audit_execution3125_2026-10-22.json).
- Scope: eight user-provided expected-fixture rows, no external I/O, no Sheet reads/writes, no real delivery. This is not an adapter runtime pass.

## Systemic issues already demonstrated

1. The Gemini expected schema differs from the existing T-396 adapter output shape.
2. Rejected cases FX-002/004 still contain populated expected contexts rather than fail-closed null/non-consumable output.
3. FX-003, FX-005, FX-006, FX-007 and FX-008 expect `Response_Status=sent` without source response evidence.
4. FX-005/006 expected history records needed for their tests are missing from their input payloads.
5. The canonical `Customer_ID` is not explicitly linked to legacy `User_ID` in the supplied scope-binding object.
6. FX-003 does not include the second-tenant decoy row needed to prove isolation.
7. FX-007 correctly keeps qualitative insights separate from Facts, but derives Needs from current inbound text; the boundary between deterministic mapping and later semantic extraction must be explicit.
8. FX-008 uses `evidence_type=unknown`, which is directionally correct, but the canonical representation for missing preference provenance must be specified.

## More efficient next step

Use the **existing T-396 contract/harness** as the starting point instead of continuing the full Gemini pack read-back. Define the canonical output shape once, then add only a compact corrected no-I/O regression set for the genuinely uncovered areas:

- explicit `User_ID → Customer_ID` binding and tenant isolation,
- rejected adapter output is non-consumable,
- current inbound excluded from history,
- complete/incomplete history records actually present in fixture input,
- `sent` and delivery claims require source evidence,
- insight/fact/preference provenance stays distinct.

Only after this corrected suite is implemented should actual-vs-expected comparisons be run. Do not change `bale_crm 2`, the original Sheets tabs, existing TEST_ tabs, Qdrant, the Product Indexer, caller or sender paths during this work.

## Safety/status

The audit harness remains inactive/unpublished, two nodes, no credentials and no external I/O. The main workflow remains untouched and inactive/unpublished.
