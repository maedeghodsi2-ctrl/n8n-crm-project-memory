# Session Log — T-187

## Objective
Verify that Planner-selected domains absent from business configuration are filtered before the Task Generator model call.

## Fixture and execution
- Required: `["asset_catalog","ghost_catalog"]`; optional: `["policy_catalog","ghost_catalog"]`. Only asset_catalog and policy_catalog were configured.
- Execution 2479: manual, success; 2026-10-13T14:40:19.173Z–14:40:22.373Z; total 3,200 ms.
- Captured model input contained selected_domains only asset_catalog|required and policy_catalog|optional, and available_domains only asset_catalog/policy_catalog. ghost_catalog did not reach the model.
- Output JSON contained exactly two tasks: asset_catalog|required with Name `دفتر سبز A4`; policy_catalog|optional with Name `ضمانت سه‌ماهه`; `optional_domains=["policy_catalog"]`.
- Task Generator runtime 3,000 ms; model 2,979 ms; 949 prompt / 604 completion tokens. Last node: Task Generator Agent. No downstream node or real-data I/O ran.

## Snapshots
- Pretest: `backups/bale_crm_2_t187_unconfigured_domain_omission_pretest_2026-10-13.json`.
- Pre-cleanup: `backups/bale_crm_2_t187_unconfigured_domain_omission_precleanup_2026-10-13.json`.
- Post-cleanup: `backups/bale_crm_2_t187_execution2479_unconfigured_domain_omission_postcleanup_2026-10-13.json`.

## Cleanup/read-back — PASS
- Final live version: `1add1c7e-6086-447b-83c2-6640c02f8969`; updatedAt `2026-10-13T14:43:52.607Z`; 72 nodes, 90 edges; inactive/unpublished, activeVersionId=null, triggerCount=0.
- All 90 connections matched the pretest snapshot exactly; all nodes and node parameters matched exactly. Both TEMP nodes disabled; original TEMP Input code restored; `TEMP Caller Test Input → Identify Business` restored; temporary input → Task Generator removed; `Merge3 → Task Generator Agent → Enforce Configured Relation Filters` restored.
- Prompt/model settings unchanged; Customer State cap 768; Switch outputs 3/5 fail-closed; Response Guard has no outgoing connection.
- A prior cleanup attempt returned a connection error, but a successful fresh read proved it had not committed. A subsequent cleanup after that read applied six operations and passed full read-back. No write was repeated blindly.

## Next action — T-188
Test an incomplete but present domain config: required `["asset_catalog","service_catalog"]`; optional `["policy_catalog"]`. Configure asset_catalog/policy_catalog fully; include service_catalog in both data_sources and domain_configs but omit `retrieval`, `record_id`, and `result_fields` from service_catalog. Expected: service_catalog excluded before the model, exactly two tasks, optional_domains=`["policy_catalog"]`. Snapshot before changes; direct TEMP input to Task Generator with output terminal; preserve prompt/model; cleanup and compare all graph/node configuration against baseline.
