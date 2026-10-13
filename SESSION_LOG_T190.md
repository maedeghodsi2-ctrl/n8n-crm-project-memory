# Session Log — T-190

## Objective
Verify all source-availability fallbacks, starting with `domain_configs[domain].source`.

## Fixture
- Required: `["asset_catalog","service_catalog"]`; optional: `["policy_catalog"]`.
- asset_catalog and policy_catalog were fully configured and present in data_sources.
- service_catalog was absent from data_sources, but `domain_configs.service_catalog.source="synthetic_service_catalog"` with record_id/retrieval/filter_fields/result_fields/task_types configured.
- TEMP input connected directly to Task Generator; Agent output terminal; prompt/model unchanged.

## Attempt 1 — Execution 2482 (blocked)
- Groq TLS socket disconnection on all three model subruns; execution status error, no output tasks. Model input projection nevertheless included service_catalog in available/selected domains. Recorded as a blocked attempt, not PASS.

## Retry — Execution 2483 (PASS)
- Execution status success; started 2026-10-13T15:25:13.303Z, stopped 2026-10-13T15:25:36.625Z, 23,322 ms total.
- Recorded model input: `available_domains=["asset_catalog","service_catalog","policy_catalog"]`; selected domains asset_catalog|required, service_catalog|required, policy_catalog|optional. service_catalog was absent from data_sources but present in domain_configs with its source fallback.
- Output JSON had exactly three tasks:
  1. asset_catalog|required, task_type search, Name `دفتر بنفش A4`.
  2. service_catalog|required, task_type search, Name `خدمت تنظیم موتور`.
  3. policy_catalog|optional, task_type search, Name `سیاست گارانتی طلایی`.
- Top-level `optional_domains=["policy_catalog"]`; valid JSON, no duplicate/missing task.
- Groq first two attempts failed TLS; third succeeded (4,571 ms; 1,018 prompt / 746 completion tokens). Task Generator runtime was 22,518 ms including retry attempts; last node Task Generator Agent.
- Only TEMP Caller Test Input, Task Generator Agent and Groq Chat Model2 ran. No relation enforcement/retrieval/downstream agent, Sheets/CRM/Qdrant read/write, external message, publish or activation.

## Snapshots
- Original attempt: `backups/bale_crm_2_t190_config_source_fallback_pretest_2026-10-13.json`, `backups/bale_crm_2_t190_execution2482_config_source_fallback_precleanup_2026-10-13.json`, `backups/bale_crm_2_t190_execution2482_config_source_fallback_postcleanup_2026-10-13.json`.
- Retry: `backups/bale_crm_2_t190_retry_execution2483_config_source_fallback_precleanup_2026-10-13.json`, `backups/bale_crm_2_t190_retry_execution2483_config_source_fallback_postcleanup_2026-10-13.json`.

## Cleanup/read-back — PASS
- Final live version `b2508c58-bcbb-4da2-b093-d8d95cb757f0`, updatedAt `2026-10-13T15:26:16.530Z`, 72 nodes, 90 edges, inactive/unpublished, no triggers.
- Full graph and every node config match the T-190 pretest snapshot exactly. TEMP nodes disabled; original TEMP input code and route to Identify Business restored; temporary direct-to-Agent route removed; permanent Merge3 → Task Generator → Enforce Configured Relation Filters restored.
- Prompt/model unchanged; Customer State cap 768; Switch outputs 3/5 still fail-closed; Response Guard disconnected.

## Next action — T-191
Test source_name fallback: service_catalog is in data_sources with `source_name="synthetic_service_catalog"` only. Omit `data_sources.service_catalog.source` and `domain_configs.service_catalog.source`; keep complete retrieval readiness. Expected three tasks and `optional_domains=["policy_catalog"]`. Pre/post snapshots and exact graph/node cleanup comparison required.
