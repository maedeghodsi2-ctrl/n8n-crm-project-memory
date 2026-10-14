# NEXT ACTION — T-224: generic regression before integrating Planner assignment handoff further

## Latest state — T-223 PASS; Planner now assigns request owners and required/optional roles correctly; cleanup verified (Execution 2534; 2026-10-14)

- One Planner systemMessage change retained the T-222 `request_assignments` rule and added strict main-vs-ancillary role semantics. Actual Planner selected asset|required and service/policy|optional and returned four correct owner assignments.
- Merge3 passed the actual Planner output to unchanged Task Generator; final tasks/filters passed all 15 assertions. No retrieval/CRM/Sheet/Qdrant/other external integration ran.
- Cleanup PASS at version `ba811aa0-8eda-4119-89bd-0bca369e733a`, inactive/unpublished, 72 nodes / 90 edges, exact config/node/connection parity with the post-prompt baseline, TEMP disabled and original code/routes restored.
- Evidence: `backups/bale_crm_2_t223_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t223_postprompt_pretest_snapshot_2026-10-14.json`; `backups/bale_crm_2_t223_preexecution_role_classification_2026-10-14.json`; `backups/bale_crm_2_t223_execution2534_precleanup_2026-10-14.json`; `backups/bale_crm_2_t223_execution2534_postcleanup_2026-10-14.json`.

## Next action — T-224 (diagnostic / regression only)

1. Read the latest live workflow, T-223 post-cleanup snapshot, and existing execution history. Preserve the approved Planner systemMessage and unchanged Task Generator prompt/model.
2. Choose a generic regression fixture that does not reuse the oil/Peugeot/A4/guarantee content verbatim. Cover one primary request plus at least one optional standalone record and a related service constraint; use only synthetic domains and records.
3. Add no nodes and change no domain config, mappings, model, or projection. First verify the Planner returns one owner assignment per distinct request, correct required/optional roles, and the existing Merge3 handoff preserves them.
4. Keep the existing TEMP harness, Task Generator output terminal, all side-effecting routes disconnected from the test path. Save full pre-execution and pre-cleanup evidence. After run, restore TEMP code/routes, disable both TEMP nodes, and require 72 nodes / 90 connections, exact graph/config parity except the approved Planner prompt, inactive/unpublished workflow.
5. If the generic regression passes, record the validated Planner contract and next assess whether Planner needs domain metadata in its input projection. Do not change the projection until a test demonstrates that it is a remaining failure source.

No T-224 fixture or execution has been started.
