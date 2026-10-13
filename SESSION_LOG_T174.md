# SESSION LOG — T-174 Persian-script Name filter preservation

Date: 2026-10-13
Workflow: bale_crm 2 / 5JoiNHqrA5YFLnYS
Execution: 2466
Verdict: PASS (narrow synthetic test)

## Fixture and variable
- Pretest live state: version 1c0f2fe7-4377-4c2f-af39-b4c9a9723ddb, 72 nodes, inactive/unpublished, zero triggers. TEMP nodes disabled and original graph restored.
- Pretest snapshot: backups/bale_crm_2_t174_task_generator_persian_value_pretest_2026-10-13.json, commit 7458c72a28d499833aff74b67b7ed7a69186eff4.
- Synthetic domain: inventory_catalog. Only filter alias Name was configured; record ID Record_ID; result fields Record_ID, Name, Category; task type search; no relation rules.
- Only User_Message changed from prior single-field tests. Message: “لطفاً مداد آبی ۲۴ عددی ویژه رو پیدا کن.” Task Generator prompt, model, temperature and business configuration were unchanged.
- No live retrieval path was reachable: TEMP input routed directly to Task Generator Agent, its output was terminal.

## Execution evidence
- Execution 2466 success, 2026-10-13T13:00:10.076Z–13:00:12.966Z, total 2,890 ms.
- Task Generator Agent 2,758 ms; Groq Chat Model2 2,731 ms.
- Output: one required search task for inventory_catalog; mission “Find inventory items with the given name”; filters.Name exactly “مداد آبی ۲۴ عددی ویژه”.
- This passes exact Name value preservation for this Persian-script name and numeric wording. It does not validate multiple simultaneous constraints or the whole Task Generator/answer system.

## Snapshot and cleanup
- Pre-cleanup snapshot: backups/bale_crm_2_t174_execution2466_persian_value_precleanup_2026-10-13.json, commit 731ee5ba556335610ff2e8e2c8c73ab12f986500.
- Post-cleanup snapshot: backups/bale_crm_2_t174_execution2466_persian_value_postcleanup_2026-10-13.json, commit 471fe672cb94294dce7893f44da2f7d24f1cc6e1.
- Cleanup restored TEMP Caller Test Input → Identify Business, Merge3 → Task Generator Agent and Task Generator Agent → Enforce Configured Relation Filters; original TEMP input code restored and both TEMP nodes disabled.
- Live read-back: version 31b6312a-2630-4629-96c3-7762accacace; 72 nodes; inactive/unpublished; zero triggers; exact 90-edge match against the clean pretest baseline, zero missing/extra; Customer State cap 768 retained; Task Generator has no explicit token cap; fail-closed Switch outputs 3/5 retained; Response Guard has no outgoing connection.
- No live Lookup, Sheets/CRM/Qdrant I/O, outgoing messages, publish or activation.
- Next T-175: add only a synthetic second configured filter alias (Category alongside Name) and test a natural Persian request requiring both the Persian-script item name and category. Snapshot first. Keep the prompt/model unchanged; route the test directly to Task Generator and keep its output terminal.
