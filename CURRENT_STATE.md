# CURRENT STATE — n8n CRM

> Checkpoint کوتاه برای resume. CURRENT_STATE + NEXT_ACTION را بخوان و فقط همان کار را ادامه بده.

- Last update: 2026-10-11T05:29:35.946Z (2026-10-11T08:29:35+03:00 Europe/Helsinki)
- Repo: https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory
- Workflow: bale_crm 2 / ID=5JoiNHqrA5YFLnYS / last backed-up versionId=50dffb34-c8ec-42db-8b0b-7a7bee68cb14 / 50 nodes / active=false / activeVersionId=null.
- TEMP Caller Test Trigger/Input are disabled; test input code restored to fixed direct-service request.
- Phase: Retrieval baseline + token/context optimization; no answer Multi-Agent work and no publish.

## Confirmed in this session
- 2188 PASS: deterministic enforcer added config-mapped category and related_product to a direct oil-change service task.
- 2191 PASS: Planner context gate retained service routing and all filters.
- 2194 PASS: second relation rule (oil filter) added related_product=فیلتر روغن; query builder preserved filters.
- 2197 PASS: short follow-up «قیمتش؟» was classified as a business request; Planner selected product; six recent turns were available; reached Knowledge Builder.
- 2200 PASS: CRM Dependency Check context gate did not redirect the fixed direct-service request to CRM-assisted; all three filters remained through Query Builder and it reached Knowledge Builder.
- Current full sanitized draft backup: [bale_crm_2_retrieval_baseline_context_gated_2026-10-11.json](backups/bale_crm_2_retrieval_baseline_context_gated_2026-10-11.json).

## Measured proxy (not real token counts)
For the fixed direct-service request, recomputed variable JSON inputs for Request Validator/Planner/CRM Dependency Check changed from 2005 to 327 chars (−1678 / 83.7% for these three sections). With Task Generator's JSON (2591 -> 2286 chars), the four dynamic payload sections changed from 4596 to 2613 chars (−1983 / 43.1%). Task Generator systemMessage additionally shortened from 2812 to 2376 chars. Model token usage was not exposed.

## Stable tests
- Product semantic: 2168–2171; target results ranked high, but unfiltered semantic precision remains partial.
- Service semantic: 2172/2174/2175; target ranked first/top two; no-filter result specificity remains partial.
- Service Sheet/Qdrant parity: 2101/2102 PASS for 50 IDs 2001–2050, zero mismatch; don't repeat absent drift evidence.

## Next operation
Run one more relation-rule test with a different target category: «نصب باتری برای پژو 206». Expected configured mapping: service category «نصب و تعویض», related_product «باتری», car «پژو 206». This verifies the enforcer is not implicitly fixing the service category to «تعویض و سرویس». Keep test nodes enabled only for the execution and disabled afterwards; no CRM history query, no send, no publish.
