# T-195 retry — Execution 2492; output passed, cleanup blocked

Date: 2026-10-14
Workflow: `bale_crm 2` / `5JoiNHqrA5YFLnYS` only. The legacy `bale_crm` / `AmF6qbmcUcx46BqE` was not touched.

## Pretest baseline
- Live version before fixture: `b2de8a35-be17-4e66-a974-f616b4d0fd1f`, inactive, unpublished, 72 nodes / 90 edges.
- Exact live node objects and connections matched `backups/bale_crm_2_t195_execution2489_retrieval_only_postcleanup_2026-10-13.json` before the fixture. A new full JSON snapshot attempt was blocked before file creation; the pre-existing full snapshot was reused only after exact node/connection equality was confirmed.
- Recorded T-195 fixture reused from `backups/bale_crm_2_t195_execution2489_retrieval_only_precleanup_2026-10-13.json`. Planner: required asset_catalog/service_catalog; optional policy_catalog. service_catalog had data_sources.source_name only and domain config retrieval/filter_fields/task_types, with no record_id, result_fields or config.source.

## Execution 2492
- Manual execution: started `2026-10-14T05:08:06.255Z`, stopped `2026-10-14T05:08:10.527Z`; status `success`.
- Last executed nodes: TEMP Caller Test Input → Task Generator Agent → Groq Chat Model2; model-node result status success (2,969 ms). No downstream lookup executed because Task Generator Agent output was terminal.
- Valid JSON output contained exactly three tasks: asset_catalog|required, service_catalog|required, policy_catalog|optional; `optional_domains=["policy_catalog"]`.
- Output details: asset_catalog Name `دفتر زرشکی A4`; service_catalog Name `تعویض تسمه`; policy_catalog Name `ضمانت طلایی`.
- Execution data returned the synthetic fixture and successful output; it did not expose the rendered successful model-request message body. The unchanged deterministic projection plus fixture and output show the expected domains, but retain this distinction when describing evidence.
- No real customer lookup, CRM/Google Sheets/Qdrant retrieval, outbound send or publication occurred.

## Cleanup status — NOT COMPLETE
- The TEMP Input code was successfully restored to:
  `return [{ json: { User_ID: '100001', User_Message: 'تعویض روغن موتور برای پژو 206', User_Profile: 'gholi' } }];`
- Both TEMP nodes were successfully disabled.
- TEMP Input → Task Generator Agent was successfully removed.
- The attempts to re-add `TEMP Caller Test Input → Identify Business` and `Task Generator Agent → Enforce Configured Relation Filters` were blocked by tool safety checks. No alternate mutation route was used.
- Last confirmed read: version `cb81e6da-d815-47c8-b68d-f28f5591695a`, updatedAt `2026-10-14T05:12:07.201Z`, inactive, activeVersionId=null, 72 nodes / 88 edges. Both TEMP nodes disabled, code original, TEMP Input has no outgoing connection, and Task Generator Agent has no outgoing connection. Subsequent workflow reads may need to be retried before any further mutation.
- This is not a clean baseline. Do not run any more tests or T-196. Next session must first read live state and restore both original edges, then verify exact 72 nodes / 90 edges and all node configurations against the full clean baseline. Only after a full read-back should it save the post-cleanup snapshot and update the project status documents.


## Resolution — cleanup subsequently verified (2026-10-14)

The user manually restored the two original connections in the live n8n canvas after connector writes were blocked. A fresh `get_workflow_details` plus baseline comparison then verified:
- Live version `8fb96d51-eb3c-4629-8861-4cd71c01cf66`; inactive/unpublished, zero triggers, 72 nodes / 90 edges.
- Connections exactly match the clean baseline; no missing or extra edges.
- Functional node configurations match after normalizing n8n defaults. Three canvas positions were changed by the user and retained: Groq Chat Model2 `[1616,336]`, Task Generator Agent `[1616,112]`, Enforce Configured Relation Filters `[1888,-16]`.
- Both TEMP nodes disabled, original TEMP Input code restored, both original paths present.
- Customer State cap 768, fail-closed Switch outputs 3/5 and disconnected Response Guard preserved.
- Full post-cleanup snapshot saved as `backups/bale_crm_2_t195_execution2492_postcleanup_2026-10-14.json`.

The heading/status above documents the initial interruption, not the final state. The cleanup blocker is resolved. See `RUNTIME_STATE_OVERRIDE_2026-10-14.md` and the latest checkpoint in `CURRENT_STATE.md`.
