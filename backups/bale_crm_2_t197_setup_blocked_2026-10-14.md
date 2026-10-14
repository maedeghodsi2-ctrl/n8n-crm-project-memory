# T-197 setup attempt — blocked before execution

Date: 2026-10-14  
Workflow: `bale_crm 2` / `5JoiNHqrA5YFLnYS`

## Baseline
- T-196 PASS / Execution 2504 cleanup was verified at version `ad46d033-4acb-4164-b514-9ede9bc62064`, inactive/unpublished, 72 nodes / 90 edges, TEMP nodes disabled, original code/routes restored.
- Fresh full pretest snapshot saved before any T-197 mutation: `backups/bale_crm_2_t197_empty_source_name_valid_source_pretest_2026-10-14.json`.

## Proposed hypothesis
An empty `data_sources.service_catalog.source_name` should not block the domain if `data_sources.service_catalog.source="synthetic_service_catalog"` is truthy; `domain_configs.service_catalog.source` would be absent. All fields are synthetic.

## Blocker
- The workflow update request returned `UNAVAILABLE: Connection failed`.
- Follow-up live reads and workflow search also failed with connection errors.
- No execution call was made for T-197.
- Because a fresh read after the failed write was unavailable, the mutation outcome is unknown. Do not assume the fixture was or was not applied, and do not repeat the write blindly.

## Required recovery
1. Read `get_workflow_details` for this exact workflow when the n8n connection returns.
2. Inspect TEMP Input code/disabled state and the two relevant edges.
3. If T-197 fixture was applied, restore original TEMP code and both baseline connections, disable both TEMP nodes, then read back 72 nodes / 90 edges against the clean snapshot.
4. If the baseline is still clean, capture a new full pretest snapshot before applying the fixture once.
5. Execute only after exact fixture, terminal Agent output, unchanged prompt/model, and all fail-closed guards pass read-back.

Never publish/activate or access real customer data, CRM, Google Sheets, Qdrant, or send messages.


## Subsequent read-back — baseline is clean; mutation did not apply

After the first update error, a fresh live read confirmed the original baseline was still present. One controlled retry was attempted only after that read-back, but it also returned `UNAVAILABLE: Connection failed`. A further live read then confirmed:
- live version remains `ad46d033-4acb-4164-b514-9ede9bc62064`
- inactive / unpublished, 72 nodes / 90 edges
- TEMP nodes still disabled
- original TEMP Input code restored
- `TEMP Caller Test Input → Identify Business` and `Task Generator Agent → Enforce Configured Relation Filters` both present
- no T-197 execution was started

Thus the T-197 fixture **was not applied**. Stop further writes until the n8n connection stabilizes; then start with a fresh read and compare to the stored pretest snapshot. T-197 remains blocked before execution.
