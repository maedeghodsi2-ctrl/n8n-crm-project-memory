# NEXT ACTION — wait for Groq credentials

- Date: 2026-10-11
- Workflow: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, versionId `40169ac5-1944-4d4c-8f02-ddc4f1e9da02`, 71 nodes, inactive, unpublished, no active version and no production trigger.
- Retrieval input contract remains `retrieval-aggregation/1.0.0`.
- Snapshot before scaffold: `backups/bale_crm_2_retrieval_aggregation_v1_2026-10-11.json`.
- Snapshot after scaffold: `backups/bale_crm_2_answer_agents_scaffold_2026-10-11.json`.
- Design: `ANSWER_SYSTEM_DESIGN.md` Draft v0.2.
- T-085 has **not** been run; schema validation of the scaffold is not an execution-based acceptance test.

## Immediate next action

The six new Groq Chat Model nodes are named and wired to their Agent nodes, but **none has a credential assigned**. Wait for the user to configure credentials in n8n; do not execute model nodes before that.

1. `Groq - Customer State [GPT-OSS-20B]`
2. `Groq - CRM Questions [Qwen-27B]`
3. `Groq - Product Evidence [GPT-OSS-120B]`
4. `Groq - Service Evidence [GPT-OSS-20B]`
5. `Groq - Response Strategy [Qwen-27B]`
6. `Groq - Response Writer [GPT-OSS-120B]`

API keys/secrets must be entered through n8n Credentials, not pasted into chat. Separate keys inside the same Groq organization do not multiply its organization-level TPM ceiling. They can help separate access and usage tracking; confirm the actual account limits before deciding the credential/project layout. Official sources: https://console.groq.com/docs/rate-limits and https://console.groq.com/docs/projects.

After credentials are assigned:
1. Read back each model node and verify model/credential assignment.
2. Run a controlled draft-only test and capture each agent's input/output, error, latency and actual token usage where available. If the provider doesn't report actual tokens, label character counts only as proxies.
3. Check that Product/Service agents are skipped when their domain was not requested, and that the analysis Merge waits for the expected branch outputs.
4. Review CRM question-resolution candidates and Response Guard output.
5. Design and test Google Sheets writeback only after confirming the real customer sheet schema.

## Boundaries

- Keep the workflow inactive/unpublished.
- No Bale send path, no live customer messages.
- No writes to Google Sheets, Qdrant or CRM until a separately scoped test is prepared.
- Survey/satisfaction collection and proactive follow-up/lifecycle messaging belong to a later phase.
- The current guard is deterministic schema/status/evidence-ID validation, not a semantic fact checker.
