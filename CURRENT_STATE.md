# CURRENT STATE — n8n CRM

> Resume from this compact checkpoint; don't read the whole session log unless needed.

- Last update: 2026-10-11T05:32:56.130Z (2026-10-11T08:32:56+03:00 Europe/Helsinki)
- Repo: https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory
- Workflow: bale_crm 2 / ID=5JoiNHqrA5YFLnYS / verified draft versionId=31243eff-6256-4901-bdf7-b1911506893b / 50 nodes / active=false / activeVersionId=null.
- TEMP caller trigger/input disabled; input baseline restored to «تعویض روغن موتور برای پژو 206».
- Current task_id: product-query-followup-context-2026-10-11, status=READY_FOR_TARGETED_CHANGE.
- Evidence motivating this task: Execution 2197 «قیمتش؟» had six recent turns and last_purchase «روغن 206 10W40 کاسترول», but Agent 1: Product Query Builder emitted generic query «price of the product» and no filters; product search returned generic unrelated candidates.
- Backup current verified draft: [bale_crm_2_retrieval_baseline_verified_2026-10-11.json](backups/bale_crm_2_retrieval_baseline_verified_2026-10-11.json).
- Prior node-specific current context snapshot for CRM Dependency: [crm_dependency_check_before_context_gate_2026-10-11.json](backups/crm_dependency_check_before_context_gate_2026-10-11.json).

## Confirmed test evidence
- 2188: relation enforcer added missing oil-change category and related_product.
- 2191: Planner context gate preserved service routing and all filters.
- 2194: relation rule for oil filter added related_product=فیلتر روغن.
- 2197: Validator/Planner retained short follow-up context; Product Query Builder did NOT, producing a generic query. This is the current issue to fix.
- 2200: CRM Dependency context gate preserved direct routing and all filters.
- 2203: battery installation request with category=نصب و تعویض reached Knowledge Builder; this category was already provided by Task Generator, then preserved.

## Stable baseline
- Product semantic tests 2168–2171: target ranking passed; unfiltered precision/noise remains partial.
- Service semantic tests 2172/2174/2175: targets ranked top; unfiltered noise remains partial.
- Service parity 2101/2102 PASS for 50 source/Qdrant IDs; don't repeat absent drift evidence.
- Context savings are character-count proxies, not measured token count: four variable JSON snippets changed 4596→2613 chars for a direct service request (−43.1%); no tokenizer usage exposed.

## Guardrails
No publish, real Bale send, business-data writes, Answer Agent, or CRM history end-to-end test (reserved for actual CRM data later).
