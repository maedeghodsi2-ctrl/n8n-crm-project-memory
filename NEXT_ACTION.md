# NEXT ACTION — T-226: relation-only constraint must not select its related asset domain

## Latest state — T-225 PASS; unsupported request fails closed; cleanup verified (Execution 2536; 2026-10-14)

- A generic request contained a supported asset, a supported policy and a separate unsupported record. Planner returned `owner_domain=null`, `assignment_status="unresolved"` for the unsupported record; Task Generator emitted only supported asset/policy tasks. All 16 assertions passed.
- Cleanup PASS at `0cabe13f-cc3b-4bb6-8cd1-fc9c45922da1`, inactive/unpublished, 72 nodes / 90 edges, exact node/connection parity with T-224 baseline, TEMP disabled and original code/routes restored.
- Evidence: `backups/bale_crm_2_t225_execution2536_precleanup_2026-10-14.json`; `backups/bale_crm_2_t225_execution2536_cleanup_recovery_precleanup_2026-10-14.json`; `backups/bale_crm_2_t225_execution2536_postcleanup_2026-10-14.json`.

## T-226 hypothesis

The Planner ownership-assignment and fail-closed behaviors now pass. Test the relation-only edge case: if the user requests only a service and mentions a product solely as the service's explicit `related_product` constraint, the Planner must not invent an independent asset request or select `asset_catalog` solely because that product appears in the relationship.

Use a generic synthetic service-only message, with `related_product` explicitly conflicting with the relation-rule default. Expected Planner output: `required_domains=["service_catalog"]`, `optional_domains=[]`, one assigned `service_request`, no independent asset request assignment. Expected Task Generator output: exactly one `service_catalog|required` task; `related_product` equals the explicit value; category/car keep configured rule values; `optional_domains=[]`.

## Execution rules

1. Read live state and execution history; verify the clean T-225 baseline and confirm no T-226 execution exists.
2. Save a full pretest snapshot. Use only the existing TEMP harness. Do not change Planner/Task Generator prompts or models for this fixture.
3. Route TEMP input to Planner and Merge3 input 0; keep Planner → Merge3 input 1 and Merge3 → Task Generator intact. Keep Task Generator output terminal; do not connect retrieval/integration nodes.
4. Assert Planner ownership/roles and Task Generator tasks independently. Creating an asset task from a relation-only mention is FAIL, even if the service filter is correct.
5. Restore original TEMP code/routes, disable both TEMP nodes, and verify 72 nodes / 90 edges, full node/config parity, inactive/unpublished state and fail-closed guards.

No real CRM/Sheets/Qdrant I/O, external messages, new nodes, activation or publication.
