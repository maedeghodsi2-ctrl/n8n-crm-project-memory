# Live connector, Groq and inbound-workflow probe — 2026-11-06

## Scope

Read-only discovery plus two manual synthetic executions. No workflow configuration was changed. The main workflow remains inactive and unpublished. No real inbound event, message send, Sheets/CRM write or Qdrant upsert was performed.

## Exact executions

### Execution 4397 — synthetic caller

- Workflow: `TEMP - bale_crm 2 Full Path Synthetic Caller (No Send)` (`lCfTwAxzAyiEV6eX`).
- Manual-only, inactive; three nodes.
- Sends one synthetic Peugeot 206 / 5W30 + service + purchase-history request to the actual `bale_crm 2` Execute Workflow Trigger.
- Caller execution started successfully and created integrated child execution 4398.

### Execution 4398 — actual main workflow

- Workflow: `bale_crm 2` (`5JoiNHqrA5YFLnYS`), 70 nodes; inactive, `activeVersionId=null`.
- Passed: `When Executed by Another Workflow`, `Identify Business`, `Prepare Customer Input`.
- Failed at `Load Customer State` after 32.585 seconds.
- Operation: Google Sheets `read`, spreadsheet `Bale_CRM_Test`, tab `Customer_State`, filtered by synthetic `User_ID`.
- Bound credential label: `Google Sheets account`.
- Exact error: `The credential "Google Sheets account" needs to be reconnected.`
- Error description says access could not be refreshed because the connected account revoked access, the refresh token expired, or account password/permissions changed. The node failure is `credential-invalid`, not a DNS timeout or Groq error.
- Groq nodes and Product/Service/CRM lookup children were not reached.
- The credential inventory also contains `Google Sheets account 2`; it was not substituted because equivalence/permissions were not verified.

## Execution 4399 — independent six-credential Groq smoke test

- Workflow: `TEMP - Groq Credential Smoke Test (inactive)` (`lTrzpy8mTuNLvcxP`), manual-only, 14 nodes.
- Prompt is synthetic: `Reply exactly OK and nothing else.`
- Intended branches: Customer State, CRM Questions, Product Evidence, Service Evidence, Response Strategy and Response Writer.
- Only the first branch ran before the workflow stopped:
  - Credential label: `Customer State`
  - Model: `openai/gpt-oss-20b`
  - Model node time: 2.642 seconds
  - Chain node time: 7.995 seconds
  - Exact error: `Forbidden - perhaps check your credentials?`
  - Description: `Access denied. Please check your network settings.`
- The other five branches have zero runs in execution 4399. They are **untested**, not passed or failed.
- The test harness currently fails fast on the first failed branch. Run each remaining credential independently, or make a narrow temporary harness change to continue after branch errors, only after the owner changes the VPN and the preference check is done.
- Groq model-catalog discovery returned model metadata with `verified=false`; it is not counted as credential/inference verification.

## Inbound workflow discovery

- Full workflow inventory returned 116 workflows; exactly two were active at the time of inspection:
  - `aliagha` (`M9OTPQfN80rooJ3j`): contains Bale webhook and image/AI processing, but no Execute Workflow node referencing `bale_crm 2`. It is not the CRM response caller.
  - `Product Indexer` (`HWl3w4iMas70Owsq`): active Product/Service indexing and search webhook workflow, with no Execute Workflow node referencing `bale_crm 2`.
- No active Production caller for `bale_crm 2` was identified in this inventory. The intended Bale CRM inbound adapter/provider payload remains unverified. Do not use `aliagha` as the CRM gateway.
- `bale_crm 2` remains a subworkflow beginning at `When Executed by Another Workflow`; the synthetic caller is a safe manual-only test harness, not the production gateway.

## Gate interpretation

- T-478: PARTIAL/BLOCKED — Docker is confirmed, but sanitized Compose/runtime facts remain missing; no active production caller was identified.
- T-479: PARTIAL — generic identity contract/simulation exists, but the real Bale provider payload and conversation/order keys are not mapped.
- T-489: PARTIAL PASS remains based on the separate read harness; this full-path run did not get beyond Customer_State, so it adds no lookup-success count.
- T-490: BLOCKED_AUTH for this main-path run — the bound Google Sheets OAuth credential needs reconnect. This is distinct from the earlier DNS/latency evidence and does not prove quota exhaustion.
- T-493: PARTIAL / NETWORK-ACCESS FAILURE OBSERVED — one dedicated Groq key/model returned 403 with the network-settings message; five other dedicated keys did not execute. Existing prior successful inference evidence for other credentials is not invalidated by this separate key result.
- T-499 remains the final test and release gate.

## Next actions

1. Owner changes VPN/network route; then rerun the Customer State Groq probe and individually test the five remaining role credentials. Report the exact failing role/model/credential label and error.
2. Owner reconnects the existing `Google Sheets account` OAuth credential in n8n. Do not silently substitute `Google Sheets account 2`.
3. Repeat synthetic caller 4397 only after Sheets auth is restored; inspect the full node path and verify which Groq roles actually execute.
4. Identify/design the intended inactive Bale CRM inbound adapter and map provider account, conversation/chat/thread ID, event/message ID and provider-native order key before building T-480/T-481.
5. Continue the existing test register; finish remains T-499.

