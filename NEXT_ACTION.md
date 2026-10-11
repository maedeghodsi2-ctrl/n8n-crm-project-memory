# NEXT ACTION — controlled Answer System integration test

## Live workflow state
- Main workflow: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, versionId `fe43a3e3-084c-4649-b9e1-ed3ac899e899`, 71 nodes, `active=false`, `activeVersionId=null`, `triggerCount=0`.
- The six answer-system model nodes are all set to `openai/gpt-oss-120b` in the inactive draft. Qwen is not used.
- All six named Groq credentials have been assigned to their corresponding answer-role model nodes. Credential IDs and secrets are not recorded in this file.
- T-085 expanded model comparison: execution 2248, temporary workflow `PKInWdGnIROlKiA9`, 12 calls succeeded (six role prompts × GPT-OSS-20B and GPT-OSS-120B). The test workflow was archived after completion. Result: 120B is the selected default for all six roles based on cleaner structured output and better retention of unresolved requests in this small qualitative test. This is not a statistically robust benchmark.
- Sanitized details: `backups/groq_model_comparison_2026-10-11_execution-2248.json`.
- Main workflow remains **unpublished/inactive**; full integrated Answer System runtime test has not been run.

## Next action: T-086
Run one controlled draft-only integration test on `bale_crm 2` using synthetic input and pinned/mocked external inputs where appropriate. Validate:
1. All six Agent/model branches execute with the intended credentials and GPT-OSS-120B.
2. The request is fully covered; the Response Writer returns the required `answer-system/0.1.0` JSON contract.
3. Unknown price and stock remain unknown; a catalog match is not presented as confirmed stock.
4. Empty/error/partial retrieval is disclosed correctly, CRM evidence is not invented, and output evidence IDs refer to supplied test records.
5. Record execution ID, statuses, latency, model errors, actual token usage if available, and concise output excerpts.

## Safety and user choices
- Keep this test **manual/draft-only**. Do not publish/activate the main workflow.
- Do not create an outbound Bale/send path, send messages, or write to Google Sheets, Qdrant or CRM.
- User explicitly asked that the inline Gemini key in Product Indexer's `HTTP Gemini` node remain unchanged, and said Qdrant auth/network/TLS configuration is not important to them. Those settings have not been changed; do not modify them unless the user revises this instruction.
- The existing Product Indexer draft-versus-active mismatch and webhook configuration are separate work; don't publish or alter them as part of T-086.
- Existing non-blocking disconnected `Edit Fields` warning in `bale_crm 2` remains.
- Secrets must never be pasted into chat or stored in project checkpoint files.

## Suggested run order
1. Read the live main workflow before testing, and confirm it remains inactive with no outbound path.
2. Snapshot the current draft and relevant model/prompts in a sanitized backup before any additional edits.
3. Use a synthetic request with deliberately missing price/stock and one synthetic known product record. Mock/pin external lookups so no production service/write occurs.
4. Execute the manual draft, inspect each Agent output and Response Guard, and correct only test-discovered defects in small steps.
5. Update `CURRENT_STATE.md`, `TEST_INDEX.md` and append evidence to `SESSION_LOG.md`. T-085 has expanded comparison execution 2248; next new logical test is T-086. Retries of T-086 keep the same test ID.
