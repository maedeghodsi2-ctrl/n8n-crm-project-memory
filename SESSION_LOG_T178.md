# SESSION LOG — T-178 unsupported filter alias control

Date: 2026-10-13
Workflow: bale_crm 2 / 5JoiNHqrA5YFLnYS
Execution: 2470
Verdict: PASS (narrow synthetic control)

The synthetic inventory_catalog config allowed only Name; Category was absent from all configured allowed filter lists and field mappings. Request: “لطفاً مداد آبی ۲۴ عددی ویژه از دسته نوشت‌افزار رو پیدا کن.” TEMP input was routed directly to Task Generator Agent and its output was terminal. No lookup or downstream path could execute.

Execution 2470 succeeded 2026-10-13T13:17:37.745Z–13:17:40.404Z (2,659 ms); Agent 2,555 ms; Groq model 2,532 ms. Output:
- filters.Name = “مداد آبی ۲۴ عددی ویژه”
- No filters.Category, because Category was not permitted.
- Mission retained the category meaning: “Find the special 24-count blue pencil from the stationery category.”
Prompt/model/temperature unchanged.

Pretest snapshot: backups/bale_crm_2_t178_task_generator_unsupported_filter_pretest_2026-10-13.json (commit 2d03733f45a9d09bfff2a842d430287921d6364f).
Precleanup snapshot: backups/bale_crm_2_t178_execution2470_unsupported_filter_precleanup_2026-10-13.json (commit faae25f21020efea99886b41a952b69d75e0037e).
Postcleanup snapshot: backups/bale_crm_2_t178_execution2470_unsupported_filter_postcleanup_2026-10-13.json (commit babb38c4b4942e1c8d0f6948e1b076a5ce64f0f4).

Cleanup/read-back pass: live version d77e3e9b-8bf9-4a32-afde-9edf13966a1d, 72 nodes, inactive/unpublished, zero triggers; TEMP nodes disabled and restored; all 90 graph edges match clean baseline; Customer State cap 768 remains; Task Generator has no token cap override; fail-closed Switch outputs 3/5 retained; Response Guard has no outgoing sender. No real retrieval, Sheets/CRM/Qdrant I/O, messages, activation or publication.

Next: T-179 configured relation-rule mapping; synthetic only and terminal output.
