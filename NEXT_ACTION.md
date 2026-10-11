# NEXT ACTION — controlled Answer System integration test

## Live workflow state
- Main workflow: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, versionId `990155a5-a9bd-495a-9122-b4c09ba9ab77`, 71 nodes, `active=false`, `activeVersionId=null`, `triggerCount=0`.
- Six model nodes are routed and configured in the draft:
  - Customer State & Style Analyst — `openai/gpt-oss-20b`
  - CRM Question Prioritizer — `openai/gpt-oss-120b`
  - Product Evidence Analyst — `openai/gpt-oss-120b`
  - Service Evidence Analyst — `openai/gpt-oss-20b`
  - Response Strategy Agent — `openai/gpt-oss-120b`
  - Response Writer Agent — `openai/gpt-oss-120b`
- Six named Groq credentials were assigned through six successful workflow update operations. Exact dedicated credentials were smoke-tested individually in temporary workflow `lTrzpy8mTuNLvcxP`, execution 2234: each returned `OK`, with no authentication/API error.
- Model benchmark workflow `vmGkabR135pTgfPi` remains inactive. Execution 2232 gave useful GPT-OSS smoke outputs but Qwen hit an output-token-per-minute rate limit. Execution 2233 fit all three models under a 250-token output ceiling, but GPT-OSS outputs were truncated. Treat the comparison as qualitative/provisional, not as a definitive benchmark.
- Detailed sanitized checkpoint: `backups/bale_crm_2_groq_model_selection_2026-10-11.json`.
- The main workflow is still **unpublished/inactive**; the latest integrated Answer System runtime test has not been run.

## Next action: T-086
Run one controlled draft-only integration test on `bale_crm 2` using synthetic input and pinned/mocked external inputs where appropriate. Validate:
1. All six Agent/model branches execute with the intended credentials/models.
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
3. Use a synthetic request with a deliberately missing price/stock and one known product record. Mock/pin external lookups so no production service/write occurs.
4. Execute the manual draft, inspect each Agent output and Response Guard, and correct only test-discovered defects in small steps.
5. Update `CURRENT_STATE.md`, `TEST_INDEX.md` and append evidence to `SESSION_LOG.md`. Next new logical test after T-085 is T-086; retries of T-086 keep the same test ID.
