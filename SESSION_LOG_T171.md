# SESSION LOG — T-171

Test: Task Generator exact Name filter preservation
Date: 2026-10-13
Workflow: bale_crm 2 (5JoiNHqrA5YFLnYS)
Execution: 2463 — PASS, narrow scope

Synthetic request explicitly asked to preserve the exact catalog name “ZX-QUARTZ-731 Alpha Needle” and use it as a Name filter. One required inventory_catalog search task was returned with filters.Name exactly equal to that full string; mission also retained the name. Task Generator finished in 4,130 ms; the Groq model call finished in 4,090 ms. The Task Generator prompt, model, temperature and config were unchanged.

Interpretation is deliberately limited: an explicit instruction to preserve the name was present. A follow-up T-172 should use ordinary wording with the same synthetic config and unchanged prompt/model to test default extraction. Do not patch the prompt until that comparison provides evidence.

Snapshots:
- backups/bale_crm_2_t171_task_generator_exact_filter_pretest_2026-10-13.json
- backups/bale_crm_2_t171_execution2463_exact_filter_precleanup_2026-10-13.json
- backups/bale_crm_2_t171_execution2463_exact_filter_postcleanup_2026-10-13.json

Cleanup verified: live workflow version a0f35555-0da5-441f-92d9-f31e788ef997; 72 nodes; inactive/unpublished; zero triggers; TEMP nodes disabled and restored; all 90 graph edges identical to pretest baseline; Customer State 768-token cap retained; Task Generator has no explicit token cap; Switch fail-closed outputs intact; Response Guard has no outgoing sender connection. No real retrieval, Sheets/CRM/Qdrant I/O, outbound message, publish or activation.
