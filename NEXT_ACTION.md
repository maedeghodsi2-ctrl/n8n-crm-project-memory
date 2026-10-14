# NEXT ACTION — T-223: clarify required vs optional domain roles

## Latest state — T-222 ownership assignment worked, but Planner marked every selected domain required; cleanup verified (Execution 2533; 2026-10-14)

- Real Planner emitted four correct `request_assignments`; Merge3 passed them to Task Generator. Asset mission covered oil + design office A4; policy mission was warranty-only with `Name="سیاست ضمانت"`; service filters were correct.
- T-222 failed role expectations: Planner returned `required_domains=["asset_catalog","service_catalog","policy_catalog"]` and `optional_domains=[]`; the final tasks therefore made service and policy required. Assignment is now solved on this fixture; role classification is the remaining observed issue.
- Planner's input projection supplied the current message and available domain names, not `domain_configs` or `field_mappings`. Task Generator prompt/model remained unchanged.
- Cleanup PASS at version `a87a5111-9433-4bac-a7aa-4ffb7d4e90b5`, inactive/unpublished, 72 nodes / 90 edges, complete node/connection parity with T-221 baseline, TEMP disabled, original routes/code restored, Planner prompt reset to pre-T-222 value.
- Evidence: `backups/bale_crm_2_t222_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t222_preexecution_planner_assignments_2026-10-14.json`; `backups/bale_crm_2_t222_preexecution_planner_task_handoff_2026-10-14.json`; `backups/bale_crm_2_t222_execution2533_precleanup_2026-10-14.json`; `backups/bale_crm_2_t222_execution2533_postcleanup_2026-10-14.json`.

## T-223 hypothesis

The Planner can assign owners correctly, but its required/optional semantics are too strict for independently requested extras. Add one Planner systemMessage-only rule: `required_domains` contains domains necessary for the primary/main action; separately requested ancillary items/services go in `optional_domains` unless required to complete the main action. A domain owning the main request and an additional item appears only once as required. Preserve `request_assignments` and do not change ownership logic.

Use the same synthetic message, related_product default `فیلتر هوا`, model, Task Generator prompt, mappings and graph. Pass requires `required_domains=["asset_catalog"]`, `optional_domains=["service_catalog","policy_catalog"]`, four correct request assignments and final tasks with the expected roles. Save a fresh pretest snapshot and check executions; use the existing TEMP → Planner + Merge3 handoff, keep Task Generator output terminal. Restore the original Planner prompt, TEMP code and routes, disable TEMP nodes, then verify 72 nodes / 90 edges and exact config/connection parity. No live CRM/Sheets/Qdrant access, external messages, new nodes, activation or publication.
