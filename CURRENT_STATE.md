# CURRENT STATE — n8n CRM

- Last update: 2026-10-11T05:35:35.745Z (2026-10-11T08:35:35+03:00 Europe/Helsinki)
- Repo: https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory
- Phase: retrieval baseline + context/token optimization. Answer Multi-Agent System not started.
- Workflow: bale_crm 2 / ID=5JoiNHqrA5YFLnYS / versionId=67cec9fb-b7e2-4621-8112-9c5cae026e24 / 50 nodes / active=false / activeVersionId=null.
- Current task_id: product-query-reference-resolution-2026-10-11; status=IN_PROGRESS.
- Evidence: Execution 2206 after context projection change output query=price, filter car=Peugeot 206, results count=8; still failed to resolve the actual referent.
- Change now applied: Product Query Builder SystemMessage explicitly tells it to use recent turns first for short follow-ups; use last_purchase_candidate as fallback only when recent turns don't identify an item; don't invent filters or IDs. The node's context projection includes recent turns + candidate on recognized follow-ups.
- Execution ID: 2209; startedAt=2026-10-11T05:35:27.820Z; latest status=running. Follow this exact execution, then inspect Agent 1: Product Query Builder and Product Lookup outputs; don't launch a duplicate.
- Node backups: [projection pre-change](backups/product_query_builder_before_followup_context_2026-10-11.json), [system prompt pre-change](backups/product_query_builder_before_reference_resolution_prompt_2026-10-11.json).
- TEMP Caller Test Trigger/Input are currently disabled; input code is the fixed «تعویض روغن موتور برای پژو 206». Enable only for test, then restore and disable/read-back. No publish or external send.

## Confirmed stable test evidence
- Relation enforcer: 2188, 2194, 2203 passed three configured relation scenarios (oil change, oil filter, battery installation).
- Context gates: 2191 direct-service, 2197 short follow-up planning, 2200 direct route all passed, though 2197 exposed this Product Query Builder bug.
- Product semantic 2168–2171 and Service semantic 2172/2174/2175 target ranks passed; unfiltered specificity remains partial.
- Service parity 2101/2102 PASS; no drift evidence. Do not repeat.
