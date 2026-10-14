# NEXT ACTION — T-228: isolate Task Generator relation-filter completeness

## Latest state — T-227 partial pass; request_kind fixed, relation-derived category/car omitted; cleanup verified (Execution 2538; 2026-10-14)

- Planner now labels the service-only assignment `request_kind="service_request"`, selects only `service_catalog|required`, and returns empty optional_domains. One service task is created with the explicit related_product; no asset/policy task is created.
- **17/19 assertions passed.** Task Generator omitted relation-derived `category="سرویس عمومی"` and `car="مدل X7"` even though both values and their mappings were present in the actual model input. The explicit related_product passed.
- Cleanup PASS at version `eed063ef-9cff-44de-ad37-f5fef2dbe02a`, inactive/unpublished, 72 nodes / 90 edges, full graph/config parity with T-226 clean baseline except the approved Planner systemMessage change, TEMP disabled and original routes/code restored.
- Evidence: `backups/bale_crm_2_t227_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t227_preexecution_planner_request_kind_2026-10-14.json`; `backups/bale_crm_2_t227_execution2538_precleanup_2026-10-14.json`; `backups/bale_crm_2_t227_execution2538_postcleanup_2026-10-14.json`.

## T-228 diagnostic hypothesis

The Task Generator's existing relation-filter rule should have emitted category and car, but they were omitted in T-227. T-226 with the same user message, config, relation rule and Task Generator prompt emitted both. The key structured-input difference is that T-226's Planner assignment had `request_kind="record_request"`, while T-227's corrected assignment has `request_kind="service_request"`. It is not yet known whether this changed interpretation or the LLM output varied.

Test the Task Generator in isolation with the same service-only payload and `request_kind="service_request"`, without invoking Planner. Keep the current Planner/Task Generator prompts and models unchanged. If category/car are again omitted despite being present in the model input, the Task Generator relation rule needs a distinct, generic per-target-field enforcement instruction; if they appear, inspect the precise merged input difference rather than changing prompts prematurely.

## T-228 execution rules

1. Read the live workflow and history; verify clean version `eed063ef-9cff-44de-ad37-f5fef2dbe02a`, 72 nodes / 90 edges, inactive/unpublished and no T-228 execution. Save a full pretest snapshot.
2. Reuse the existing TEMP input; supply a synthetic item containing only selected domain `service_catalog|required`, one assigned `service_request`, the T-226/T-227 message, same service config/mappings/relation rule, and `request_assignments` owner `service_catalog`. Keep all other values identical to the recorded T-227 model input.
3. Temporarily route TEMP input directly to Task Generator Agent as its terminal input. Do not run Planner, Merge3, Enforce Configured Relation Filters or any retrieval/integration node. Do not change either prompt or model in this diagnostic.
4. Assert the actual model input includes category `سرویس عمومی`, car `مدل X7`, explicit related_product `قطعه مرتبط D2`, exact selected domain/role, and request_kind service_request; evaluate each output filter independently.
5. Save pre-cleanup evidence, then restore the original TEMP code and original graph routes, disable both TEMP nodes, and verify 72 nodes / 90 connections and full parity except the approved Planner prompt change.

No real CRM/Sheets/Qdrant I/O, external messages, new nodes, activation or publication.
