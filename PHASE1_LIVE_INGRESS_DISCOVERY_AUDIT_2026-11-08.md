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
