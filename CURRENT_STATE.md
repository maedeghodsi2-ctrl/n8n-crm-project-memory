# CURRENT STATE — n8n CRM

> Checkpoint کوتاه برای resume؛ اول این فایل و NEXT_ACTION.md را بخوان و از همان execution ادامه بده.

- Last update: 2026-10-11T05:27:55.126Z (2026-10-11T08:27:55+03:00 Europe/Helsinki)
- Canonical repo: https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory
- Phase: retrieval baseline + context/token optimization; Multi-Agent Answer System not started.
- Workflow: bale_crm 2 / ID=5JoiNHqrA5YFLnYS / draft versionId=c5b6ac65-2374-4728-b752-7cca32d066b3 / 50 nodes / active=false / activeVersionId=null.
- Current operation task_id=crm-dependency-context-gate-2026-10-11; status=IN_PROGRESS; executionId=2200 (startedAt 2026-10-11T05:27:23.165Z).
- Execution input is fixed: «تعویض روغن موتور برای پژو 206». Latest status read=running; no node output yet. Next action: continue reading execution 2200; do not launch another run.
- TEMP Caller Test Trigger/Input are currently enabled only for this execution. After it ends, disable both and read-back verify. The temp input code is the fixed oil-change input.
- Before-change node snapshot: [crm_dependency_check_before_context_gate_2026-10-11.json](backups/crm_dependency_check_before_context_gate_2026-10-11.json).

## Confirmed
- Execution 2188 deterministic relation enforcement PASS: added missing category and related_product via business config.
- Execution 2191 Planner context gate PASS: direct service selection and all three filters retained.
- Execution 2194 relation rule #2 PASS: related_product=فیلتر روغن added from config; reached Knowledge Builder.
- Execution 2197 short follow-up «قیمتش؟» PASS: Planner selected product and workflow reached Knowledge Builder with six recent turns available.
- TEMP node state was verified after execution 2197 as disabled, with fixed input restored. Workflow never published.

## Retrieval status
- Product semantic smoke set 2168–2171: target records ranked high; semantic-only precision remains partial.
- Service semantic smoke set 2172/2174/2175: target IDs ranked first/first/top two; not comprehensive proof.
- Service parity 2101/2102 is PASS for 50 IDs, no drift evidence; do not repeat.

## Phase boundary
No final Answer Agent, answer aggregation, Bale send path or publish. CRM Lookup against real conversational history and technical_specs remain later scope.
