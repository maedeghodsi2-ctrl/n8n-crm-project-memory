# SESSION LOG — T-172 ordinary wording filter extraction (Execution 2464)

Date: 2026-10-13
Workflow: bale_crm 2 / 5JoiNHqrA5YFLnYS
Status: PASS (narrow, synthetic)

## Controlled test
- Baseline: version a0f35555-0da5-441f-92d9-f31e788ef997; 72 nodes; inactive/unpublished; 90 graph edges; TEMP nodes disabled and original TEMP input restored.
- Pretest snapshot: backups/bale_crm_2_t172_task_generator_ordinary_name_pretest_2026-10-13.json (commit a4b78e0fa8bd8747cda9630766a2f7d3a6847d50).
- Domain: synthetic inventory_catalog. Allowed filter alias only Name; result fields Record_ID/Name/Category; one selected required domain; task type search; no relation rules.
- Single changed variable compared with T-171: User_Message. Ordinary wording was: “Please find the catalog item named ZX-QUARTZ-731 Alpha Needle.” No explicit “exact”, “preserve”, or “use Name as a filter” command was given. Prompt, model, temperature and domain configuration were unchanged.
- Execution 2464: success from 2026-10-13T12:51:48.866Z to 12:51:53.123Z (4,257 ms). Task Generator Agent took 2,896 ms; Groq Chat Model2 took 2,721 ms.
- Output: one required search task for inventory_catalog; mission “Find catalog item named ZX-QUARTZ-731 Alpha Needle”; filters.Name exactly “ZX-QUARTZ-731 Alpha Needle”. **PASS** for ordinary English phrasing in this synthetic one-field scenario.
- Snapshot before cleanup: backups/bale_crm_2_t172_execution2464_ordinary_name_precleanup_2026-10-13.json (commit 12663296be926ad12e117d44b66a82ba585203b1).

## Cleanup / live verification
- Restored TEMP Caller Test Input → Identify Business; restored Merge3 → Task Generator Agent and Task Generator Agent → Enforce Configured Relation Filters; restored original TEMP input code and disabled both TEMP nodes.
- Post-cleanup snapshot: backups/bale_crm_2_t172_execution2464_ordinary_name_postcleanup_2026-10-13.json (commit 3f42cf36cd25deed62234494b68161087dfb389e).
- Live version be97dbb7-a731-44ef-9917-1fc3f10f1989; updatedAt 2026-10-13T12:52:56.062Z; 72 nodes; inactive/unpublished; zero triggers; all 90 edges exactly match baseline; zero missing/extra; Response Guard has no outgoing sender connection; fail-closed Switch outputs 3/5 retained.
- Customer State maxTokensToSample=768 retained; Task Generator model config restored to openai/gpt-oss-120b, temperature 0.1, no explicit token cap. No real lookup, Sheets/CRM/Qdrant I/O, customer message, publish or activation.
- Next test T-173: keep the same synthetic configuration and all model/prompt settings; change only User_Message to “لطفاً کالای با نام ZX-QUARTZ-731 Alpha Needle رو پیدا کن.” and inspect whether the exact Name filter is retained. Do not patch prompt before observing result.


## Follow-up note — T-173 completed; next is T-174

T-173 / Execution 2465 passed the same Name-filter fixture with only User_Message changed to natural Persian wrapper text “لطفاً کالای با نام ZX-QUARTZ-731 Alpha Needle رو پیدا کن.” The exact Name value was preserved. Post-cleanup live version 1c0f2fe7-4377-4c2f-af39-b4c9a9723ddb, 72 nodes, inactive/unpublished, zero triggers; all 90 baseline edges match; TEMP nodes disabled/restored; Response Guard has no outgoing sender connection. Pretest snapshot commit 6fa78132861e89ffc3c61daeb50a31f6d93f9ff5; precleanup commit 9b0b461686e7927b3fa846f8c0c3b36a06d17ddc; postcleanup commit db5712bddb1d3ecf9d9c46d931a9e3d1735ee209. Next T-174 uses a Persian-script item name, changing only User_Message.
