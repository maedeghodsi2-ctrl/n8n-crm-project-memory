# SESSION LOG — T-175 multi-constraint extraction

Date: 2026-10-13
Workflow: bale_crm 2 / 5JoiNHqrA5YFLnYS
Execution: 2467
Verdict: PASS (narrow synthetic test)

Fixture: synthetic inventory_catalog, configured fields Name and Category, both permitted by domain configuration and declared field mappings. One required selected domain, task type search, no relation rules. Request: “لطفاً مداد آبی ۲۴ عددی ویژه از دسته نوشت‌افزار رو پیدا کن.” TEMP input was routed directly to Task Generator Agent and its output was terminal, so no lookup or downstream agent ran.

Task Generator prompt, model (openai/gpt-oss-120b), and temperature (0.1) were unchanged. Execution 2467 ran 2026-10-13T13:04:03.945Z–13:04:06.264Z (2,319 ms); Agent 2,221 ms; Groq model 2,163 ms. Output returned one required search task with both values exactly preserved:
- filters.Name = “مداد آبی ۲۴ عددی ویژه”
- filters.Category = “نوشت‌افزار”

Pretest snapshot: backups/bale_crm_2_t175_task_generator_multi_filter_pretest_2026-10-13.json (commit c8438922c2964cffc0aae29d177df51aafdc3e25).
Precleanup snapshot: backups/bale_crm_2_t175_execution2467_multi_filter_precleanup_2026-10-13.json (commit f82b16684709e0d852868789de16ae2f1b4399cd).
Postcleanup snapshot: backups/bale_crm_2_t175_execution2467_multi_filter_postcleanup_2026-10-13.json (commit c04f6959bd3195a9f675a2fac7ab982f440b6596).

Cleanup was initially reported as a connection error, but subsequent live read proved it committed. Final workflow version 4bc1cfdd-1840-4dcf-9776-b5cd4071962c, updatedAt 2026-10-13T13:07:05.395Z, 72 nodes, inactive/unpublished, zero triggers. Both TEMP nodes disabled; original input code and route restored; all 90 graph edges match baseline with zero missing/extra; Customer State 768-token cap retained; Task Generator has no explicit token cap; Switch outputs 3/5 remain fail-closed; Response Guard has no outgoing sender connection. No real lookup, Sheets/CRM/Qdrant I/O, sending, activation or publication.

Next: T-176, a one-domain numeric-bound fixture with an explicitly configured numeric filter alias and one text category alias, same Task Generator prompt/model/temp, synthetic and terminal.
