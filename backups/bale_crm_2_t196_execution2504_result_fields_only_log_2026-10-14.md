# T-196 — result_fields-only readiness marker

Date: 2026-10-14  
Workflow: `bale_crm 2` / `5JoiNHqrA5YFLnYS`

## Hypothesis
The deterministic availability predicate admits service_catalog when the source is configured via data_sources.source_name and the domain readiness marker is result_fields alone.

## Synthetic input
- Planner required: `["asset_catalog","service_catalog"]`
- Planner optional: `["policy_catalog"]`
- service_catalog data source: `{source_name:"synthetic_service_catalog"}`
- service_catalog domain config: `result_fields:["Service_ID","Name"]`, `filter_fields:["Name"]`, `optional_filter_fields:[]`, `task_types:["search"]`
- Intentionally absent from service_catalog domain config: `source`, `record_id`, `retrieval`
- Synthetic customer/context only; no integrations enabled in the fixture.

## Pretest controls
- Full live baseline snapshot captured before mutation: `backups/bale_crm_2_t196_result_fields_only_pretest_2026-10-14.json`.
- Pretest read-back verified 72 nodes / 90 edges, inactive/unpublished, both TEMP nodes disabled, original routes and code restored, Customer State cap 768, fail-closed Switch outputs 3/5, Response Guard disconnected.
- The existing TEMP harness was used; no new nodes were added. Task Generator output was disconnected from downstream processing during the execution.

## Execution 2504 — PASS
- Started `2026-10-14T05:36:50.268Z`; stopped `2026-10-14T05:36:53.541Z`; status success.
- Groq Chat Model2 success in 3,129 ms; Task Generator Agent success in 3,222 ms.
- Exactly three valid task objects:
  1. asset_catalog|required — Name `دفتر سفید A4`
  2. service_catalog|required — Name `خدمت تعویض تسمه`
  3. policy_catalog|optional — Name `سیاست تعویض کالا`
- `optional_domains=["policy_catalog"]`
- Last executed nodes: TEMP Caller Test Input, Task Generator Agent, Groq Chat Model2.
- No downstream lookup, real customer data, CRM/Sheets/Qdrant access, outbound message or publication occurred.

## Cleanup/read-back — PASS
- Post-cleanup version `ad46d033-4acb-4164-b514-9ede9bc62064`; updatedAt `2026-10-14T05:37:16.174Z`.
- Workflow inactive, unpublished, zero triggers, 72 nodes / 90 edges.
- Exact node objects and connection graph match the pretest snapshot after cleanup.
- Both TEMP nodes disabled, original code and original edges restored, all protected settings preserved.
- Full post-cleanup snapshot: `backups/bale_crm_2_t196_execution2504_result_fields_only_postcleanup_2026-10-14.json`.

## Next
T-197: empty `data_sources.service_catalog.source_name` with valid `data_sources.service_catalog.source`, while `domain_configs.service_catalog.source` is absent; see `NEXT_ACTION.md`.
