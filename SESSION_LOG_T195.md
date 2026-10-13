# Session Log — T-195

## T-195 — Retrieval-only readiness marker (Execution 2489; 2026-10-13)

- Synthetic plan: required `["asset_catalog","service_catalog"]`; optional `["policy_catalog"]`. service_catalog had source_name `synthetic_service_catalog`, and domain_config retrieval/filter_fields/task_types, but no record_id, result_fields or config.source.
- **Projection confirmed:** the messages sent to all three Groq subruns include available_domains asset_catalog/service_catalog/policy_catalog and selected roles asset|required, service|required, policy|optional.
- **Status: BLOCKED end-to-end, not PASS.** Execution 2489 started 2026-10-13T16:17:33.231Z, stopped 16:17:53.457Z (20,226 ms); all three Groq calls failed before TLS establishment at 3,373 ms, 3,401 ms and 3,361 ms. No task JSON was produced; last node Task Generator Agent.
- Snapshots: `backups/bale_crm_2_t195_retrieval_only_readiness_pretest_2026-10-13.json`; `backups/bale_crm_2_t195_execution2489_retrieval_only_precleanup_2026-10-13.json`; `backups/bale_crm_2_t195_execution2489_retrieval_only_postrun_precleanup_2026-10-13.json`; `backups/bale_crm_2_t195_execution2489_retrieval_only_postcleanup_2026-10-13.json`.
- **Cleanup/read-back PASS:** final version `b2de8a35-be17-4e66-a974-f616b4d0fd1f`, updatedAt `2026-10-13T16:21:00.012Z`, 72 nodes / 90 edges, inactive/unpublished. Every edge and node config matched pretest exactly; TEMP nodes disabled, original code/routes restored, prompt/model unchanged, Customer State cap 768, fail-closed routes and disconnected Response Guard preserved.
- Next: retry T-195 only once Groq TLS is stable. Do not proceed to T-196 or modify prompt/predicate for a transport failure.
