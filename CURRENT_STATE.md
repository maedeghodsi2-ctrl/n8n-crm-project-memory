# CURRENT STATE — n8n CRM

> خلاصهٔ checkpoint؛ از این فایل و NEXT_ACTION.md ادامه بده. کل SESSION_LOG یا PROJECT_MASTER را در هر نشست نخوان.

- Last update: 2026-10-11T05:23:17.994Z (2026-10-11T08:23:17+03:00 Europe/Helsinki)
- Canonical repo: https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory
- Phase: retrieval baseline + task-context optimization; Multi-Agent Answer System has NOT started.
- Workflow: bale_crm 2 / ID=5JoiNHqrA5YFLnYS / draft versionId=354afaf9-aa68-4587-8015-eb8a64d4a859 / updatedAt=2026-10-11T05:22:33.235Z / 50 nodes / active=false / activeVersionId=null.
- Current operation task_id=`planner-context-gate-2026-10-11`; status=IN_PROGRESS; executionId=2191 (started 2026-10-11T05:22:37.333Z).
- Test input: fixed «تعویض روغن موتور برای پژو 206». Expected Planner should select required_domains=[service], optional_domains=[] and the workflow should reach Knowledge Builder. No real Bale send.
- TEMP Caller Test Trigger/Input are currently enabled only to run execution 2191. Immediate next action: poll/read the same execution 2191 (no new execution); when resolved, disable both TEMP nodes and verify.
- Enforcer PASS: execution 2188; Task Generator generated car only, Code node added configured category + related_product; Query Builder preserved all three filters; reached Knowledge Builder. Other rule types still need tests.
- Planner text projection was just changed to conditionally include compact customer context; execution 2191 result is pending.

## Stable retrieval evidence
- Product semantic smoke tests 2168–2171 found targets at top ranks; no-filter specific precision remains partial.
- Service semantic smoke tests 2172, 2174, 2175 ranked target at top (2001/2002, 2006, 2030). No-filter queries still include adjacent services / other cars.
- Service source/index parity Execution 2101/2102 is PASS for snapshot (50 rows and 50 Qdrant points for IDs 2001–2050, zero missing/extra/duplicates/key-field mismatches). Do not repeat without drift evidence.
- Task Generator relation filter enforcement node connects Task Generator Agent → Enforce Configured Relation Filters → Merge4 input 1.
- Context payload JSON for fixed direct service message: 2591 to 2286 chars; compact Task Generator systemMessage 2376 chars; combined character proxy 5403 to 4662 (13.7% lower; not actual token count).

## Safety/phase boundaries
- TEMP test nodes must be disabled after each test. Workflow stays inactive/unpublished.
- No answer agent, answer aggregation, or Bale send path in this phase.
- CRM real-history final test and technical_specs remain future scope.
- Backup before relation enforcer: [bale_crm_2_before_relation_filter_enforcer_2026-10-11.json](backups/bale_crm_2_before_relation_filter_enforcer_2026-10-11.json)
- Post-enforcer sanitized draft snapshot: [bale_crm_2_retrieval_baseline_after_relation_enforcer_2026-10-11.json](backups/bale_crm_2_retrieval_baseline_after_relation_enforcer_2026-10-11.json)
