# Phase 1 — bale_crm 2 Ingress/Outbound Read-Only Audit

**Date:** 2026-11-10  
**Workflow:** `bale_crm 2` (`5JoiNHqrA5YFLnYS`)  
**Result:** Read-only configuration audit completed; workflow remains inactive/unpublished.  
**No execution, activation, update, credential read, Sheet row read or provider request was performed.**

## Confirmed workflow facts

- Saved draft contains 79 nodes: 14 agents, 15 Groq chat-model nodes, 6 Execute Workflow nodes, 2 Google Sheets nodes, 1 webhook trigger and 1 HTTP Request node (plus utility nodes).
- No PostgreSQL/MySQL/SQLite/Redis/Supabase/database node is present in this workflow.
- The Google Sheets nodes load `Business_Config_Master` and `Customer_State`; the lookup subworkflows are connected through Execute Workflow nodes.
- Workflow status from n8n metadata is `active=false`. No production webhook is registered by this inactive draft.

## Inbound mapping observed

The webhook node is configured as:
- HTTP method: POST.
- Response mode: `onReceived`.
- No response body.
- No webhook-node authentication parameter is configured.

The downstream `Normalize Bale Ingress` Code node:
- Reads an update from `body` when it is an object, otherwise from the root item.
- Accepts only `message.chat.type === "private"`, non-empty text messages, and messages not sent by bots.
- Requires provider `update_id`, `message_id` and `chat.id`.
- Derives conversation ID from `message.chat.id`; platform user ID from `message.from.id` (falling back to chat ID).
- Hard-codes `channel="bale"` and `channel_account_id="bale-primary"`.
- Builds idempotency key `bale:bale-primary:<update_id>`.
- Hashes the source update, then `Finalize Bale Ingress` removes raw payload text from the downstream item.

The separate `Identify Business` node sets a code-fixed deployment Business_ID of `A001` and explicitly ignores inbound Business_ID values. This is a static per-workflow deployment constant; the workflow does not query PostgreSQL to verify that `A001 / bale / bale-primary` maps to a verified, enabled channel-account row.

## Inbound acknowledgement boundary — release blocker

The webhook's `onReceived` response mode acknowledges the HTTP request immediately, before normalization, hashing, identity resolution, durable inbox acceptance or answer processing. Consequently, a downstream failure cannot reliably cause the provider's original webhook request to receive a failure response after the work has failed.

This does **not** satisfy a commit-before-ack design. Before production activation, the ingress path must persist the immutable provider update through the canonical account-scoped API and only then return the success response. Duplicate delivery should be acknowledged only after the idempotent durable result is known; database/acceptance failure must map to a deliberate non-success response, subject to the verified Bale retry contract.

The current workflow contains no PostgreSQL persistence node or call to the Migration 003 provider-update journal APIs, nor a call to the canonical inbound acceptance API. This is a confirmed integration gap, not a failed database test.

## Outbound boundary — release blocker

- `Prepare Bale Outbound` only routes an answer when the source item is Bale-originated, has a conversation ID, contains non-empty answer text and Guard is not blocked.
- `Bale Send Message` posts to the Bale Bot API with the bot token embedded directly in the node URL. The node has no attached n8n credential.
- The exact URL/token is intentionally not copied into this audit or any checkpoint.
- `Finalize Bale Send Result` treats `response.ok === true` as `accepted`; other responses are classified as rejected/unknown. The node comment correctly does not equate API acceptance with recipient delivery/read confirmation.
- The send path currently bypasses the canonical PostgreSQL outbox claim/attempt/finalize/receipt APIs. A failed or ambiguous HTTP response therefore is not durably coordinated with the identity/outbox lifecycle already validated in Migration 004.

**Required secret-handling action before reactivation:** treat the embedded bot token as exposed to anyone who can read this workflow. Revoke/rotate it through the provider's official bot management channel, then replace the inline URL value with a supported managed-secret/credential-backed construction. Do not reuse or repeat the old token. This audit has not changed the workflow or token.

## Supported input scope today

The current adapter intentionally supports private text messages only. Group/supergroup/channel updates, media/attachments, caption-only media and non-text updates are filtered out. That scope must be preserved in the provider contract unless an explicit later requirement adds those event types and tests.

## Release gates, in order

1. Verify the actual Bale bot/account identity and owner-approved mapping to Business_ID `A001` and channel-account ID `bale-primary` using an owner-controlled read-only check. The workflow's static values alone are not evidence that the database account is verified/enabled.
2. Confirm the real Bale webhook retry and failure-acknowledgement contract; then replace `onReceived` with a response-after-durable-accept path.
3. Integrate account-scoped provider Update ID journal acceptance (Migration 003) and canonical inbound inbox acceptance (Migrations 001–002/004) before any customer-state lookup or LLM work.
4. Integrate response/outbound intent persistence, identity-aware outbox claim, provider outcome finalization and delivery-receipt handling. Do not send directly from the answer path.
5. Rotate the inline bot token and move the new token into an approved secret mechanism before any activation.
6. Only after the above, run bounded pinned-data and synthetic webhook tests while inactive; production publish/activation remains a separate release decision.

## Scope and safety

This was a metadata/code-configuration read only. The workflow was not executed or modified; no credential secret was read; no Sheet/Qdrant/PostgreSQL data was read or written; no webhook was registered; no Bale API was called; no message was sent. Main `bale_crm 2` remains inactive/unpublished.
