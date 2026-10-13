# SESSION LOG — T-176 numeric upper-bound fidelity

Date: 2026-10-13
Workflow: bale_crm 2 / 5JoiNHqrA5YFLnYS
Execution: 2468
Verdict: PASS (narrow synthetic test)

The synthetic inventory_catalog configuration allowed filters Category and Max_Weight_g. The latter was declared as a numeric upper bound for item weight in grams. Request: “لطفاً محصولی از دسته نوشت‌افزار پیدا کن که وزن آن حداکثر ۲۰۰ گرم باشد.” The input was routed directly to Task Generator Agent and its output was terminal. No prompt/model/temperature change occurred.

Execution 2468 success: 2026-10-13T13:11:16.464Z–13:11:20.856Z (4,392 ms); Task Generator Agent 3,525 ms; Groq model 3,413 ms. Output contained exactly one required search task:
- filters.Category = “نوشت‌افزار”
- filters.Max_Weight_g = 200 (JSON number, not string)
- mission described inventory items in the category with weight up to 200 grams.

Pretest snapshot: backups/bale_crm_2_t176_task_generator_numeric_bound_pretest_2026-10-13.json (commit 7e15940d23516e9171dc70c214fb7e77952d5330).
Precleanup snapshot: backups/bale_crm_2_t176_execution2468_numeric_bound_precleanup_2026-10-13.json (commit 686ce607a2f2f5f6b058b009efec05845bd5b575).
Postcleanup snapshot: backups/bale_crm_2_t176_execution2468_numeric_bound_postcleanup_2026-10-13.json (commit 8227184bf11d075fb94a7475b120b2143e1a8856).

Cleanup/read-back pass: version b485e1a8-6012-4a87-b20c-c3df17bb7d3e, updatedAt 2026-10-13T13:11:59.311Z, 72 nodes, inactive/unpublished, zero triggers. TEMP nodes disabled, original input code/routing restored; all 90 edges match baseline with zero missing/extra; Customer State cap 768 retained; Task Generator has no explicit token cap; fail-closed routes intact; Response Guard has no sender edge. No real Lookup, Sheets/CRM/Qdrant I/O, sends, publish or activation.

Next: T-177, two selected synthetic domains (one required, one optional) to check exact one-task-per-domain behavior and role preservation, unchanged Task Generator prompt/model/temperature, and terminal output only.
