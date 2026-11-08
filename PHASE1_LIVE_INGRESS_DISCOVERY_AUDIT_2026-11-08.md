
## Follow-up — legacy `bale_crm` workflow inspection

The owner's pointer to the older `bale_crm` workflow was correct: the current saved version contains a small amount of historical Bale ingress logic. This refines, but does not reverse, the finding that no live CRM ingress is established.

### Read-only graph details
- Workflow: `bale_crm`, ID `AmF6qbmcUcx46BqE`, version `c9525f67-1a07-4c0e-9a7a-ab700a7c1aea`, 4 nodes, inactive/unpublished.
- Only saved version in history is dated 2026-06-01. Execution search returned **0 executions**.
- Polling branch: `HTTP Request` (GET Bale `getUpdates`) → `Edit Fields` → `Append row in sheet`.
- The Set node maps:
  - `result[0].message.chat.id` → `User_ID`
  - `result[0].message.text` → `User_Message`
  - `result[0].message.from.username` → `User_Profile`
- Append target is the same `Bale_CRM_Test` spreadsheet, tab `Sheet1`, operation `append`.
- A separate POST Webhook node exists at path `bale-crm`, with no authentication configured, but it has **no outgoing connection**. It is not connected to the polling branch or to `bale_crm 2`.
- No provider update ID, provider message ID, bot/channel account ID, explicit conversation ID, tenant ID or canonical Customer_ID resolution is mapped by this four-node workflow.
- The HTTP Request URL contains a bot token inline as a literal URL component. The exact token is deliberately excluded from this report. Do not reuse/reactivate this workflow as-is; rotate that bot token through the provider's bot management channel before any future reuse.

### Interpretation
- This is useful historical evidence for the legacy input field names and a likely provider payload shape; it explains why the current CRM contract uses `User_ID`, `User_Message`, and `User_Profile`.
- It does **not** establish that the webhook was ever used (there are zero execution records), that the polling request is currently viable, that this bot/account is the intended active CRM bot, or that it safely identifies a tenant/customer.
- Do not reconnect the old nodes or copy the old bot token into a new workflow. Keep the old workflow inactive and unchanged.
- The active `aliagha` image-processing workflow still has no caller edge to `bale_crm 2`. The only direct Execute Workflow caller found remains the inactive synthetic manual fixture `lCfTwAxzAyiEV6eX`.

### Updated next decision
Use this old graph as a **legacy schema clue only**. To proceed with a new isolated ingress candidate, the owner must identify whether this old Bale bot/account is still the intended CRM account and provide one redacted real update payload (or approve a documented provider schema). The candidate must preserve event/update IDs, account identity and conversation identity in addition to the three legacy fields, then resolve trusted Business_ID/Customer_ID from a server-controlled map.

# Phase 1 — Live n8n Ingress Discovery Audit
Date: 2026-11-08
Status: **Read-only discovery complete; no active CRM ingress/caller established.**

## Scope and safety
- Read-only n8n workflow inventory and graph inspection only.
- No workflow, credential, webhook, Sheets row, CRM record, Qdrant point, PostgreSQL object/row, or provider message was changed.
- Phase 1 only. Phase 2 and Phase 4 implementation remain out of scope.
- Main workflow `bale_crm 2` remains inactive/unpublished and unchanged.

## Instance-wide workflow inventory
- `search_workflows(limit=200)` returned **175 workflows**.
- Exactly two workflows were active in the inventory:
  - `aliagha` — ID `M9OTPQfN80rooJ3j`, version `61c9dbf1-e4a2-49cc-8fe7-8f2c13e31b04`, 32 nodes.
  - `Product Indexer` — ID `HWl3w4iMas70Owsq`, version `9c2e7a59-cdc4-4436-a174-5b5c33d69055`, 13 nodes.
- No other active workflow was returned by the instance-wide inventory.

## Active workflow review
### `aliagha`
- Contains three POST Bale Webhook nodes, each with path `bale-webhook`.
- The connected branches perform image processing/editing and send image results.
- No Execute Workflow node references `bale_crm 2` (`5JoiNHqrA5YFLnYS`).
- This is not evidence of a CRM caller. Do not treat it as the CRM ingress without an explicit owner decision and a reviewed input contract.

### `Product Indexer`
- Its webhook routes are product ingestion, product search, and service search.
- No Execute Workflow node references `bale_crm 2`.
- It is unrelated to the Phase 1 inbound customer-message contract.

## Main CRM workflow review
### `bale_crm 2`
- ID: `5JoiNHqrA5YFLnYS`
- Version: `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`
- 70 nodes; inactive and unpublished.
- Its only trigger is `When Executed by Another Workflow` with `inputSource=passthrough`; it has no Bale Webhook trigger.
- `Identify Business` assigns the deployment constant `A001`.
- `Load Customer State` searches the Google Sheet `Customer_State` by `User_ID` and uses `returnFirstMatch=true`.
- Therefore the workflow does not itself establish a trusted inbound provider identity or a tenant/account-scoped canonical Customer_ID mapping.

### Synthetic caller
- `TEMP - bale_crm 2 Full Path Synthetic Caller (No Send)`, ID `lCfTwAxzAyiEV6eX`, is inactive and has three nodes.
- Its path is Manual Trigger → synthetic request builder → Execute Workflow to `bale_crm 2`.
- This is a test fixture caller, not a live provider ingress.

## Finding
**No active, verified Bale-to-CRM ingress path exists in the current n8n workflow inventory.** The active Bale webhook workflow `aliagha` is an image-processing workflow and has no connection to the CRM main workflow. The CRM main workflow is a passthrough subworkflow with a hardcoded Business_ID and a first-match User_ID lookup.

Do not infer or invent the following mapping:
`Business_ID + Channel + Channel_Account_ID + Platform_User_ID → Customer_ID`.

## Required owner decision before identity-bound implementation
Identify the actual Bale webhook/caller intended for CRM messages, or authorize the creation of a separate inactive ingress candidate. The candidate must be based on a real, redacted provider update example or an approved provider payload schema. It must distinguish:
- server/deployment-trusted Business_ID (not a value trusted from the message body);
- Channel;
- Channel_Account_ID / provider bot or account identifier;
- Platform_User_ID;
- provider Conversation_ID;
- provider event/message ID and delivery/idempotency identity;
- canonical Customer_ID resolution source and uniqueness scope.

A bare chat/user ID is not an adequate tenant-safe identity key.

## Next gates
1. Resolve the actual inbound caller and trusted identity contract.
2. Resolve nine duplicate Customer_State physical-column consumer/writer precedence rules, AD meaning, and BD/BE consent/opt-out semantics.
3. Approve the canonical append-only event/delta schema; do not repurpose legacy `CRM_Final` as an event ledger by assumption.
4. Only then freeze application DDL/functions and create a least-privilege runtime role/credential. The current `crm_app` credential is bootstrap/superuser and must not be used by ordinary customer workflows.
5. Run only registered dependent tests (D01/D06/D07; F01/F02; and G01–G03 after explicit isolated synthetic-write approval). Do not add test IDs or rerun green candidates.

## PostgreSQL status retained
The existing PostgreSQL 17.11 Docker service and n8n credential are already verified by read-only execution 4664; 4665 confirmed `crm_app` is superuser-level. The named Docker volume remains in place by owner choice. No application schema/tables/functions/rows or transaction tests have been created/run.
