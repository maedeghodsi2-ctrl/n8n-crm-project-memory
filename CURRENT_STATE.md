# CURRENT STATE — n8n CRM

> خلاصهٔ resume. اول این فایل و NEXT_ACTION.md را بخوان؛ تاریخچهٔ کامل را هر بار وارد context نکن.

- Last update: 2026-10-11T05:26:25.388Z (2026-10-11T08:26:25+03:00 Europe/Helsinki)
- Canonical repo: https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory
- Phase: retrieval baseline + token/context optimization; Multi-Agent Answer System not started.
- Workflow: bale_crm 2 / ID=5JoiNHqrA5YFLnYS / last verified versionId=4bc877a7-e282-4349-a26b-f7a08a7c6462 / 50 nodes / active=false / activeVersionId=null. Last test node restore verified; temp test nodes are disabled and input restored.
- Current operation task_id=`crm-dependency-context-gate-2026-10-11`; status=READY_FOR_TARGETED_CHANGE.
- Backup: [crm_dependency_check_before_context_gate_2026-10-11.json](backups/crm_dependency_check_before_context_gate_2026-10-11.json).

## Last verified results
- Execution 2188 PASS: deterministic relation enforcer added missing category + related_product; all three filters reached Query Builder and Knowledge Builder.
- Execution 2191 PASS: Planner context gate preserved direct service selection and three filters.
- Execution 2194 PASS: second relation rule (oil filter) added related_product=فیلتر روغن from config, no hard-coded automotive value, and preserved all filters.
- Execution 2197 PASS: short follow-up «قیمتش؟» retained context and Planner selected product; reached Knowledge Builder.
- TEMP Caller Test Trigger/Input are disabled; TEMP input code restored to «تعویض روغن موتور برای پژو 206».
- No production publish, no real Bale message, no Sheets/Qdrant write.

## Stable retrieval state
- Product semantic tests 2168–2171: target records at top ranks; broad semantic-only results still have adjacent/noisy items.
- Service semantic tests 2172/2174/2175: target service ranked #1/#1 and engine-oil targets #1–2. These are smoke tests, not comprehensive semantic coverage.
- Service index parity Execution 2101/2102 PASS for 50 IDs 2001–2050; don't repeat unless drift evidence appears.
- Enforcer node connects Task Generator Agent → Enforce Configured Relation Filters → Merge4 input 1; nodeCount=50.

## Next
Conditionally compact the customer-history projection in CRM Dependency Check Agent: history fields only on an explicit historical entity reference; allow recent-turn context on short/ambiguous follow-ups; keep routing capability/config input intact. Test the fixed direct service case after the change, and don't run real CRM history tests in this phase.
