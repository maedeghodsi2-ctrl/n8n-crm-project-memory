# CURRENT STATE — n8n CRM

> خلاصهٔ عملیاتی برای resume بین چت‌ها. ابتدا CURRENT_STATE و NEXT_ACTION را بخوان؛ کل session log را در هر نشست وارد context نکن.

- Last update: 2026-10-11T05:42:01.198Z (2026-10-11T08:42:01+03:00 Europe/Helsinki)
- Canonical repo: https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory
- Phase: retrieval baseline has reached a useful acceptance checkpoint; next step is to plan output integration / Multi-Agent Answer System with the user. No answerer has been built.
- Workflow: bale_crm 2 / ID=5JoiNHqrA5YFLnYS / versionId=efec4d69-f164-47b9-a9f1-b6f878bbd367 / updatedAt=2026-10-11T05:38:51.559Z / 50 nodes / active=false / activeVersionId=null.
- Final cleanup verified: TEMP Caller Test Trigger and TEMP Caller Test Input disabled; TEMP input restored to «تعویض روغن موتور برای پژو 206».
- Final sanitized full-workflow backup: [bale_crm_2_retrieval_baseline_final_2026-10-11.json](backups/bale_crm_2_retrieval_baseline_final_2026-10-11.json).

## Latest PASS results
- 2188: deterministic relation enforcer backfilled missing category/related_product for oil change; all three service filters survived to Query Builder and Knowledge Builder.
- 2191 + 2200: context-gated Planner/CRM Dependency Check kept direct-service routing and category/car/related_product intact.
- 2194: oil-filter relation rule added related_product=فیلتر روغن from config.
- 2203: battery installation kept configured category=نصب و تعویض, car=پژو 206, related_product=باتری.
- 2212: short follow-up «قیمتش؟» → Product Query Builder query «قیمت روغن 10W40 کاسترول برای پژو 206»; Product_ID=1004 rank #1. Prompt SystemMessage now compact at 1445 chars.
- 2215: direct product request for Castrol 10W40 / Peugeot 206 kept category/brand/car filters; Product_ID=1004 rank #1; Query Builder/Knowledge Builder succeeded.

## Baseline status (summary)
- Product data coverage: PASS for previously read-back IDs 1001–1020; do not repeat without drift evidence.
- Service source/index parity: PASS for 50 Service_IDs 2001–2050 in execution 2101/2102; 0 missing/extra/duplicate IDs and 0 key-field mismatch in that snapshot.
- Product/service semantic smoke tests: PASS for target rank on tested query set; PARTIAL for general specificity because no-filter top-10 contains adjacent products/services and other vehicles.
- Structured exact-filter preservation: PASS for exercised product/service scenarios.
- Generic relation rules: PASS on tested oil-change, oil-filter and battery-installation cases. Universal support for arbitrary future domains/adapters is not proven.
- Token optimization: meaningful context/prompt character reductions verified as character proxies; provider token counts were unavailable.
- CRM-assisted real-history resolution: DEFERRED until real CRM history data is built. technical_specs is future scope.

## Backup / phase boundaries
- Final snapshot: backups/bale_crm_2_retrieval_baseline_final_2026-10-11.json
- No publish, no real customer send, no Sheet/Qdrant writes. Existing non-blocking warning: disconnected Edit Fields node remains; it was not altered.
- Do not implement Answer Multi-Agent System until planning with the user.
