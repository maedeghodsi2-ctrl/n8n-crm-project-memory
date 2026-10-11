# CURRENT STATE — n8n CRM

- Last update: 2026-10-11T05:36:58.801Z (2026-10-11T08:36:58+03:00 Europe/Helsinki)
- Repo: https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory
- Phase: retrieval baseline + context/token optimization; Answer Multi-Agent System not started.
- Workflow: bale_crm 2 / ID=5JoiNHqrA5YFLnYS / versionId=28a76001-d9f5-47db-bee1-8ac56b8dc315 / 50 nodes / active=false / activeVersionId=null.
- Current task_id: product-query-reference-resolution-prompt-compact-test-2026-10-11; status=READY_TO_TEST.
- Product Query Builder now uses conditional reference context (recent turns + last_purchase_candidate for short follow-ups) and compact SystemMessage 1445 chars (previous long prompt was 2233 chars).
- Execution 2209 proved the context + long prompt could turn «قیمتش؟» into query «قیمت روغن 206 10W40 کاسترول» and rank Product_ID=1004 #1. Execution 2206 after projection-only change gave query «price», proving projection alone wasn't enough.
- Execution ID: 2212; startedAt=2026-10-11T05:36:52.052Z; latest status=running. Follow this exact execution, then inspect Product Query Builder and Product Lookup; don't launch a duplicate.
- Before test, TEMP caller nodes are disabled and input base is «تعویض روغن موتور برای پژو 206». Enable only for execution then restore input and disable/read-back. No publish or external send.
- Backup before prompt compaction: [product_query_builder_after_followup_pass_before_prompt_compaction_2026-10-11.json](backups/product_query_builder_after_followup_pass_before_prompt_compaction_2026-10-11.json).

## Stable evidence
- Relation enforcer tests 2188, 2194, 2203: oil-change and oil-filter fields were backfilled from config; battery installation passed with configured category «نصب و تعویض».
- Context gates 2191/2200 retained direct route and filters; 2197 confirms planner can route short follow-up but revealed Product Query Builder reference-context bug.
- Product semantic 2168–2171 and Service semantic 2172/2174/2175 targets ranked top; unfiltered noise remains partial.
- Service source/index parity 2101/2102 PASS; no drift evidence.
- Context payload savings are character-count proxies, not actual token measurements.
