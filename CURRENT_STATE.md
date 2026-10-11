# CURRENT STATE — n8n CRM

- Last update: 2026-10-11T05:33:43.739Z (2026-10-11T08:33:43+03:00 Europe/Helsinki)
- Repo: https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory
- Phase: retrieval baseline + context/token optimization; Answer Multi-Agent System not started.
- Workflow: bale_crm 2 / ID=5JoiNHqrA5YFLnYS / versionId=fdb2069a-983f-4119-a9e0-9f58cd7869ac / 50 nodes / active=false / activeVersionId=null.
- Current task_id: product-query-followup-context-2026-10-11; status=IN_PROGRESS.
- Product Query Builder projection was changed to include up to three recent turns for short referential/follow-up requests such as «قیمتش؟», plus a last-purchase candidate. SystemMessage has not been changed.
- Expected test: same input «قیمتش؟» should now give Product Query Builder enough reference context to build a specific, useful product query (candidate from prior turns/last purchase), rather than generic «price of the product». Compare with Execution 2197.
- Current draft backup before this query-builder change: [bale_crm_2_retrieval_baseline_verified_2026-10-11.json](backups/bale_crm_2_retrieval_baseline_verified_2026-10-11.json). Node backup: [product_query_builder_before_followup_context_2026-10-11.json](backups/product_query_builder_before_followup_context_2026-10-11.json).
- Before test, keep TEMP Caller Test Trigger/Input disabled while updating test input; enable both only for execution. Immediately after the same execution resolves, disable both and restore the fixed «تعویض روغن موتور برای پژو 206» input; read-back verify. Do not publish or send any external message.

## Recent passing evidence
- 2188: deterministic relation enforcer backfilled category + related_product for oil-change task.
- 2191: Planner context gate passed direct service.
- 2194: oil-filter relation test passed.
- 2197: Planner handled «قیمتش؟», but Product Query Builder produced generic query and Qdrant returned broad irrelevant products (current issue).
- 2200: CRM Dependency Check context gate passed direct routing.
- 2203: battery-installation task preserved distinct configured category «نصب و تعویض» and related_product «باتری».

## Stable baselines
- Product semantic tests 2168–2171 target rankings passed but no-filter specificity remains partial.
- Service semantic tests 2172/2174/2175 target rankings passed but no-filter specificity remains partial.
- Service source/index parity 2101/2102 PASS, no drift evidence.
- Direct-request context projection reduced character-count proxy for four variable JSON sections from 4596 to 2613; this is not a model token count.
