# CURRENT STATE — n8n CRM

> Checkpoint کوتاه برای resume؛ ابتدا CURRENT_STATE.md و NEXT_ACTION.md را بخوان.

- Last update: 2026-10-11T05:30:33.582Z (2026-10-11T08:30:33+03:00 Europe/Helsinki)
- Repo: https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory
- Phase: retrieval baseline + prompt/context optimization; Answer Multi-Agent System not started.
- Workflow: bale_crm 2 / ID=5JoiNHqrA5YFLnYS / last backed-up versionId=50dffb34-c8ec-42db-8b0b-7a7bee68cb14 / 50 nodes / inactive / unpublished.
- Current task_id: `relation-rule-battery-install-test-2026-10-11`; status=IN_PROGRESS.
- Planned test input: «نصب باتری برای پژو 206».
- Expected: Planner selects service; configured battery relation maps to category=نصب و تعویض, related_product=باتری, car=پژو 206; filters preserved through Query Builder; execution reaches Knowledge Builder.
- Starting state: TEMP Caller Test Trigger/Input disabled; input baseline fixed. Before executing, temporarily set the message and enable nodes; after same execution resolves, disable both, restore baseline input and read back state.
- Execution ID: 2203; started at 2026-10-11T05:30:15.000Z (tool start response returned ID; fetch exact event timestamp from execution metadata).
- Current full sanitized draft backup: [bale_crm_2_retrieval_baseline_context_gated_2026-10-11.json](backups/bale_crm_2_retrieval_baseline_context_gated_2026-10-11.json).

## Previous passing executions
- 2188: config-driven relation enforcer added missing category + related_product; all filters reached Knowledge Builder.
- 2191: direct-service route passed with Planner context gate.
- 2194: oil-filter relation rule added related_product=فیلتر روغن.
- 2197: short follow-up «قیمتش؟» retained context, Planner selected product and workflow reached Knowledge Builder.
- 2200: direct service route passed after CRM Dependency Check context gate; execution_route=direct, filters preserved to Knowledge Builder.
- For fixed direct-service request, character-count proxy of four dynamic JSON sections fell from 4596 to 2613 chars; not an actual model token count.
- TEMP nodes were disabled and test input restored after all previous executions.

## Stable retrieval evidence
- Product semantic smoke tests 2168–2171: targets ranked high; unfiltered semantic noise remains.
- Service semantic smoke tests 2172/2174/2175: targets first/top-two; not comprehensive proof.
- Service index parity 2101/2102 PASS, 50 IDs 2001–2050, zero mismatches; don't repeat absent evidence of drift.
- No real CRM history test, Answer Agent, send path, or publish in this phase.
