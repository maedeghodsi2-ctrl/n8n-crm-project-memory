# NEXT ACTION — T-225: fail-closed assignment for an unsupported request type

## Latest state — T-224 PASS: generic Planner ownership/role regression; cleanup verified (Execution 2535; 2026-10-14)

- A generic fixture with a new primary asset, separately requested service and separate policy passed all 18 assertions. Explicit `related_product="قطعه مرتبط D2"` overrode the default `کالای نمونه C1`; service category/car, asset Name filter, policy Name filter, required/optional roles and optional_domains were correct.
- Actual Planner → Merge3 → unchanged Task Generator ran; no retrieval or integration executed.
- Cleanup PASS at live version `b129aaf1-4acc-454a-9b34-2c06e8838a33`, inactive/unpublished, 72 nodes / 90 edges, exact graph/config parity with T-223 baseline, TEMP disabled and original code/routes restored.
- Evidence: `backups/bale_crm_2_t224_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t224_preexecution_generic_regression_2026-10-14.json`; `backups/bale_crm_2_t224_execution2535_precleanup_2026-10-14.json`; `backups/bale_crm_2_t224_execution2535_postcleanup_2026-10-14.json`.

## T-225 hypothesis

The validated Planner rules now work for supported domains. Next test fail-closed behavior for an independently requested record type that none of the selected/available domains clearly owns. The Planner contract says such a request must be assigned `owner_domain=null` and `assignment_status="unresolved"`; Task Generator must not attach it to a related but unrelated domain.

Use a new generic synthetic fixture with a supported primary asset record plus a separate unsupported record type; optionally include a supported policy or service request. Keep prompts, models, projection, domain configs, mappings, and graph unchanged. Do not invent a domain or create a task for the unsupported record. Assertions: valid owner assignments for supported records, explicit unresolved/null for the unsupported request, no task mission/filter includes the unsupported record, expected roles/optional_domains, exactly one task per selected available domain, terminal output.

Before executing: read live state and existing executions, save a full pretest snapshot, use the existing TEMP harness only. After the run, save raw Planner/Task Generator inputs and outputs; restore TEMP code/routes and disable both nodes; verify 72 nodes / 90 connections and exact baseline parity except the approved Planner systemMessage. No real CRM/Sheets/Qdrant I/O, external messages, new nodes, activation or publication.
