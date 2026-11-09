# Phase 1 — Bale account-level update ordering and durable ingress policy

Date: 2026-11-09  
Status: **Architecture proposal only. No DDL or live provider operation performed.**

## 1. Why a separate transport journal is required

Bale documents one globally increasing `update_id` stream per bot and explicitly says it can be used to suppress duplicates and restore the proper order when webhook updates arrive out of order. The current CRM inbox is conversation-sequenced, while `received_sequence` is assigned when a database transaction commits. That local sequence cannot prove the original order of provider updates across multiple chats.

The current n8n normalizer also drops non-private-text, group and unsupported update types before durable storage. Since each interaction can be a provider Update, silently dropping one update ID can make an account-level ordering layer mistake an intentionally ignored event for a missing event.

Keep two distinct concepts:

- **Provider transport journal:** one durable row for every Bale Update ID, including updates intentionally ignored by CRM. Its purpose is deduplication, ordered draining, gap evidence and ingress acknowledgement.
- **CRM inbound inbox:** existing `crm_runtime.inbound_messages`, containing only normalized actionable customer messages. It remains the one CRM work inbox; it is not duplicated.

## 2. Proposed migration 003 objects

### 2.1 `crm_runtime.provider_update_cursors`

One row per `business_id + channel + channel_account_id`.

Proposed fields:

- `baseline_update_id numeric(20,0)`: explicitly approved starting anchor for the integration epoch.
- `last_contiguous_update_id numeric(20,0)`: highest update ID whose outcome is terminally recorded as dispatched or intentionally ignored.
- `max_seen_update_id numeric(20,0)`: maximum update ID received, independent of the contiguous cursor.
- `cursor_status`: `initializing`, `ready`, `gap_hold`, `review_hold`, `disabled`.
- `gap_opened_at`, `last_update_received_at`, `row_version`, timestamps.

The cursor is account-scoped, not conversation-scoped. Use a decimal-safe numeric type for ordering; preserve the raw provider ID string in the journal/inbound record as well.

### 2.2 `crm_runtime.provider_update_journal`

One row per provider update:

- business/channel/channel_account scope;
- numeric `provider_update_id` plus its exact text representation;
- canonical event type and minimized canonical payload;
- payload SHA-256;
- optional conversation/chat ID and optional inbound-message ID;
- `handling_status`: `received`, `dispatched`, `ignored`, `review_required`, `conflict`;
- received/handled timestamps and short-retention metadata.

Unique key: `business_id + channel + channel_account_id + provider_update_id`.

A same-ID/same-hash replay is `duplicate_noop`. A same-ID/different-hash replay is durable conflict evidence and puts the account into `review_hold`; it must not overwrite the first payload.

This is a provider transport journal, not a second CRM inbound queue. Only supported actionable private-text updates are translated into `inbound_messages`.

## 3. Ordered transaction and webhook acknowledgement

1. Resolve the business and channel-account from trusted server-side routing/credential configuration, not from request-body tenant fields.
2. Validate the numeric update ID and compute the minimized-payload hash before LLM work.
3. In one database transaction, lock the channel-account policy row, then its cursor row, then insert/deduplicate the provider update journal record. Keep lock order consistent across ingress/drain functions.
4. Commit the journal row before returning HTTP 2xx. If persistence fails, do not return a false success acknowledgement. Bale's published webhook retry/backoff contract is not detailed, so retry behavior must be verified separately.
5. A separate bounded drain function/worker processes only the next contiguous update. For a supported private text message it calls the existing atomic inbound-acceptance API in the same transaction and marks the transport journal row `dispatched`.
6. For a recognized but intentionally unsupported event type (for example an edit, callback or payment update outside the current product scope), mark the transport row `ignored` only after that decision is persisted. It still advances the account cursor and creates no CRM turn.
7. Do not dispatch later update IDs past an unresolved gap or a `review_required` event. Do not advance the cursor merely because a larger update ID arrived.

## 4. Cursor anchoring and gap policy

- Do not initialize the account cursor from the first webhook update blindly: an out-of-order first arrival could make a missing earlier event invisible.
- Before webhook cutover, establish a controlled baseline for the intended bot/account. The official API separates `getUpdates` polling and webhooks; check `getWebhookInfo` first, do not overwrite an existing webhook, and use a one-time owner-approved polling/cutover operation to establish the last acknowledged update ID if historical backlog is to be excluded.
- If the integration is truly new and the provider account has no prior updates, initialize the cursor to the documented start anchor. Record who approved the anchor and when.
- Buffer out-of-order updates in the durable journal. If the expected next ID does not arrive within the configured maximum wait, set `gap_hold`, preserve all later rows, pause account-level dispatch and raise an operator alert.
- Never silently skip a gap or automatically move the cursor to `max_seen_update_id`. The official docs describe order recovery but do not specify webhook retry timing or a webhook-mode API to fetch an individual missing event. Any switch to polling for recovery must be a deliberate operator-controlled action because polling and webhook modes are separate.
- Once a gap is reconciled, drain the now-contiguous journal in update-ID order and resume the account.

## 5. What is intentionally not claimed

- The database `received_sequence` is still only per-conversation commit-arrival order.
- No guarantee is made that Bale webhooks retry a missing update on a particular schedule.
- No guarantee is made that delivery/read receipts exist for bot messages.
- No update is accepted into the CRM inbox solely because it has a plausible `chat_id` or `from.id`; channel account and customer identity are separate trusted mappings.
- No unsupported event type is discarded before the provider cursor/journal has durably recorded its terminal ignored/review decision.

## 6. Bounded Phase 1 closure gates

This policy adds implementation work to the existing Phase 1 gates; it does not create new acceptance IDs or alter the frozen 45-scenario register.

1. Freeze the migration-003 schema/function/rollback contract and exact retention rules.
2. On a disposable PostgreSQL 17 instance only: apply 001–003, inspect constraints/functions, run the existing rollback-only SQL smoke fixture plus bounded concurrency/out-of-order fixtures, then rollback 003→002→001 and verify no synthetic objects/data remain.
3. Prove update journal behavior for: first anchor, next-in-order update, duplicate same hash, changed-hash same ID, out-of-order arrival, gap hold, later gap fill, unsupported update advancing the cursor, and two chats interleaved under one bot account.
4. Prove webhook acknowledgement occurs only after journal commit; DB error does not return HTTP 2xx; replayed update does not create a second CRM inbound turn.
5. Verify bot identity with owner-controlled `getMe`; bind the returned bot User.id to the server-side channel account. Move bot token out of node URL into a secret-backed credential.
6. Only after provider and DB gates pass, consider an explicitly approved controlled test. Keep the current main workflow inactive/unpublished until separate release approval.

**Stop point:** the architecture gate is complete when the 003 provider cursor/journal contract, acknowledgement mapping, gap policy, account identity and retention rules are frozen. Test closure is complete only after the existing registered acceptance gates and the bounded provider-ordering scenarios above pass on an isolated target. No automatic live cutover is implied.

## Official reference

Bale Bot API: https://docs.bale.ai/  
Relevant sections: دریافت آپدیت‌ها / Update / getUpdates / setWebhook / getWebhookInfo / User / Chat / Message.


Detailed proposed function surface and state transitions are specified in `database/functions/003_provider_update_ordering_api_contract.md`. The contract is a design artifact only; migration 003, its rollback and smoke fixture remain uncreated.
