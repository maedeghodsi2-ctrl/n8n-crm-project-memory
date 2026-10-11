# CURRENT STATE — n8n CRM

- Last update: 2026-10-11T05:38:32.336Z (2026-10-11T08:38:32+03:00 Europe/Helsinki)
- Repo: https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory
- Phase: retrieval baseline and input/context optimization; Answer Multi-Agent System not started.
- Workflow: bale_crm 2 / ID=5JoiNHqrA5YFLnYS / last backup versionId=38388187-219e-4528-b1ce-7855e27d15ce / 50 nodes / inactive/unpublished.
- Current task_id: direct-product-querybuilder-regression-2026-10-11; status=READY_TO_TEST.
- Latest follow-up PASS: execution 2212, «قیمتش؟» -> Product Query Builder query «قیمت روغن 10W40 کاسترول برای پژو 206»; Product_ID=1004 ranked #1. SystemMessage compacted to 1445 chars and retained this result.
- Execution ID: 2215; startedAt=2026-10-11T05:38:24.036Z; latest status=running. Follow this same execution and inspect Product Query Builder/Product Lookup; don't launch a duplicate. Input «روغن موتور کاسترول 10W40 برای پژو 206 می‌خوام». After result, disable temp nodes, restore fixed engine-oil input and verify.
- Latest sanitized draft backup: [bale_crm_2_retrieval_baseline_followup_verified_2026-10-11.json](backups/bale_crm_2_retrieval_baseline_followup_verified_2026-10-11.json).
- Product Query Builder node-only backups: [pre-context](backups/product_query_builder_before_followup_context_2026-10-11.json), [post-follow-up-pass / pre-compaction](backups/product_query_builder_after_followup_pass_before_prompt_compaction_2026-10-11.json).

## Stable PASS / known limitations
- Relation filter enforcer executions 2188/2194/2203 cover oil change, oil filter, battery installation; 2 cases backfilled missing relation constraints, battery case preserved a distinct configured category.
- Context gates executions 2191/2200 retained direct routing and filters. Execution 2197 exposed product follow-up context gap; fixed and tested in 2209/2212.
- Product semantic 2168–2171 and Service semantic 2172/2174/2175 hit top target ranks, but semantic-only noise remains.
- Service parity 2101/2102 PASS for 50 IDs; don't repeat absent drift evidence.
- Character counts are proxies, not actual model token usage; the provider execution metadata did not expose token counts.
- CRM-assisted real-history e2e tests deferred until the actual CRM history data is ready; no answerer, send path, or publish.
