# SESSION LOG — T-181 optional_domains inconsistency reproduced

Date: 2026-10-13
Workflow: bale_crm 2 / 5JoiNHqrA5YFLnYS
Execution: 2473
Verdict: PASS for tasks and task roles; FAIL for top-level optional_domains consistency

The T-177-style generic fixture was repeated without relation rules. The Planner fixture selected required asset_catalog and optional help_catalog. Both domains were available; each allowed Name. User message was unchanged: “لطفاً کالای «دفتر آبی A5» رو پیدا کن و اگر امکان داره راهنمای «ارسال فوری» رو هم بررسی کن.” Task Generator prompt/model/temperature remained unchanged.

Execution 2473 succeeded 2026-10-13T13:29:18.893Z–13:29:21.236Z (2,343 ms). Agent 2,274 ms; model 2,242 ms. Both tasks and roles were correct:
- asset_catalog / required / Name “دفتر آبی A5”
- help_catalog / optional / Name “ارسال فوری”
But top-level optional_domains was [] again.

Comparison: T-177 and T-180 also returned an empty optional_domains list for optional tasks; T-179 returned ["room_catalog"]. Read-only Build Final Tasks inspection shows downstream logic consumes parsed.tasks and preserves task_role, not optional_domains. So no downstream break has been demonstrated, but the output schema’s declared list is inconsistent.

Pretest snapshot: backups/bale_crm_2_t181_optional_domains_repeat_pretest_2026-10-13.json (commit 834a7635ab7a74207d3cbb4d600411132539f884).
Precleanup snapshot: backups/bale_crm_2_t181_execution2473_optional_domains_precleanup_2026-10-13.json (commit e87ff8ee71cc2dbc63bb21ad951338d48ca92769).
Postcleanup snapshot: backups/bale_crm_2_t181_execution2473_optional_domains_postcleanup_2026-10-13.json (commit 91b001814000445b9d1ab75464fa6bc30933a24b).

Cleanup/read-back pass: live version 4da5e8e6-8fc7-4991-8020-1d3bd6c98d4c, 72 nodes, inactive/unpublished, zero triggers; TEMP nodes disabled and original input/routing restored; all 90 graph edges match baseline; Customer State cap 768 retained; Task Generator parameters unchanged; fail-closed routes intact; Response Guard disconnected from sender. No real I/O, sends, activation or publication.

Next T-182: one systemMessage-only patch specifying exact optional_domains derivation, then replay this same fixture with model/temperature/input expression and graph unchanged.
