# Session Log — T-191

## 8.62 T-191 — data_sources.source_name fallback (Execution 2484; 2026-10-13)

- Synthetic fixture: required `["asset_catalog","service_catalog"]`; optional `["policy_catalog"]`. service_catalog was present in data_sources with `source_name="synthetic_service_catalog"` only. Neither `data_sources.service_catalog.source` nor `domain_configs.service_catalog.source` existed; domain config had record_id, retrieval, filter_fields, result_fields and task_types.
- **Projection confirmed:** captured input in all three Groq subruns contained available_domains asset_catalog/service_catalog/policy_catalog and selected roles asset_catalog|required, service_catalog|required, policy_catalog|optional.
- **Status: BLOCKED, not full PASS.** Execution 2484 started 2026-10-13T15:31:25.175Z and ended 15:31:47.209Z with error. All three model subruns failed at TLS before output tasks were returned.
- Snapshots: `backups/bale_crm_2_t191_source_name_fallback_pretest_2026-10-13.json`; `backups/bale_crm_2_t191_execution2484_source_name_fallback_precleanup_2026-10-13.json`; `backups/bale_crm_2_t191_execution2484_source_name_fallback_postcleanup_2026-10-13.json`.
- **Cleanup/read-back PASS:** final version `7605d8eb-e2bf-4dd7-ad41-6326509325bd`, updatedAt `2026-10-13T15:32:15.628Z`, 72 nodes / 90 edges, inactive/unpublished; nodes and edges match pretest exactly. TEMP nodes disabled, original code/routes restored, prompt/model unchanged, Customer State cap 768, fail-closed routes and disconnected Response Guard preserved.
- A controlled retry setup was blocked by the workflow tool's safety checks before changes were applied; subsequent live read confirmed the clean state remained unchanged. Do not bypass the safety block.
- Next: retry T-191 only through the permitted workflow update path after Groq connectivity stabilizes; expected three tasks and `optional_domains=["policy_catalog"]`. Do not advance to T-192 before successful output.
