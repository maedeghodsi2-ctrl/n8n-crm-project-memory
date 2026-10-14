# Runtime State — T-195 cleanup resolved (2026-10-14)

The earlier incomplete-cleanup warning for Execution 2492 is resolved. The user manually restored the two original graph edges in n8n, then a fresh live read and baseline comparison verified the graph.

## Confirmed live state
- Workflow: `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy `bale_crm` / `AmF6qbmcUcx46BqE` excluded.
- Version: `8fb96d51-eb3c-4629-8861-4cd71c01cf66`, updatedAt `2026-10-14T05:29:28.788Z`.
- Inactive, `activeVersionId=null`, zero triggers, 72 nodes / 90 edges.
- Exact graph connections match `backups/bale_crm_2_t195_execution2489_retrieval_only_postcleanup_2026-10-13.json`.
- Functional node configurations match the baseline after normalizing default code-node settings. Three canvas positions differ and are retained as user layout adjustments: Groq Chat Model2 `[1616,336]`, Task Generator Agent `[1616,112]`, Enforce Configured Relation Filters `[1888,-16]`.
- TEMP nodes disabled; original TEMP Input code restored; `TEMP Caller Test Input → Identify Business` restored; `Merge3 → Task Generator Agent → Enforce Configured Relation Filters` restored.
- Customer State model cap 768; Switch outputs 3 and 5 remain fail-closed to Unsupported Domain Lookup; Response Guard disconnected.
- Full live snapshot: `backups/bale_crm_2_t195_execution2492_postcleanup_2026-10-14.json`.

## Test results
- T-190 PASS / Execution 2483 reverified: source fallback via `domain_configs.service_catalog.source`.
- T-195 first attempt / Execution 2489 was TLS-blocked.
- T-195 retry / Execution 2492 PASS: exactly three tasks with asset|required, service|required, policy|optional; `optional_domains=["policy_catalog"]`; valid JSON. No downstream lookup or real integration ran.

## Next action
T-196 is the result_fields-only readiness marker test per `NEXT_ACTION.md`. Capture a new full pretest snapshot, use synthetic data and keep Task Generator output terminal, then restore original code/routes, keep TEMP nodes disabled, and require 72 nodes / 90 edges plus full read-back before calling cleanup PASS. Do not publish, send, or access real customer/CRM/Sheets/Qdrant data.

## Workflow layout / test method
The user manually arranged the affected nodes to restore the two edges. Preserve this layout unless a specific overlap/crossing edge justifies a deliberate, separately logged position adjustment. Avoid unnecessary node additions. For isolated readiness tests, use deterministic synthetic input; using Edit Fields and executing downstream nodes can traverse unmocked business/customer context integrations, so only do that for full-path tests with side effects controlled.
