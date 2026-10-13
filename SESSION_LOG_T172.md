# SESSION LOG — T-172 blocked pending live read-back

Date: 2026-10-13
Workflow scope: bale_crm 2 / 5JoiNHqrA5YFLnYS only
Test ID: T-172 — ordinary-wording extraction of a configured Name filter
Status: BLOCKED_PENDING_LIVE_READBACK (no T-172 execution was started)

Last confirmed clean live version before attempting T-172 setup: a0f35555-0da5-441f-92d9-f31e788ef997, updatedAt 2026-10-13T12:01:57.601Z, 72 nodes, inactive/unpublished, zero triggers. Both TEMP nodes were disabled and restored; graph had 90 edges with no difference from the T-171 pretest baseline.

A fresh pretest snapshot was saved before T-172: backups/bale_crm_2_t172_task_generator_ordinary_name_pretest_2026-10-13.json (commit a4b78e0fa8bd8747cda9630766a2f7d3a6847d50).

T-172 changed only the synthetic User_Message compared with T-171: “Please find the catalog item named ZX-QUARTZ-731 Alpha Needle.” The request to configure this fixture returned an n8n MCP connection error. A subsequent get_workflow_details call also returned a connection error, so it is unknown whether the update operation committed. No execute_workflow call was issued for T-172.

Recovery instruction: Do not replay the update blindly and do not execute a workflow while its state is unknown. Once n8n access returns, read the live workflow version, TEMP Caller Test Input code and disabled state, graph edges, Task Generator parameters, and Customer State cap. If no test mutation was applied, run the isolated T-172 setup once. If any part was applied, compare against the pretest snapshot and restore the clean baseline first. Then inspect the real execution input/output/error and clean up with post-cleanup read-back. Keep the workflow inactive/unpublished; no lookup, Sheets/CRM/Qdrant I/O, sender, publish, or activation.
