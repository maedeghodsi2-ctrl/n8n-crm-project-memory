# Phase 1 — Bale Ingress Acknowledgement Strategy

**Date:** 2026-11-10  
**Status:** Architecture decision draft based on the official Bale documentation; no provider request or workflow change made.  
**Applies to:** `bale_crm 2` (currently inactive/unpublished), Migration 003 provider-update journal, canonical inbound inbox in migrations 001/002/004.

## 1. Official provider contract verified

Source: official Bale Bot API documentation, https://docs.bale.ai/ (sections “دریافت آپدیت‌ها”, `getUpdates`, `setWebhook`, `deleteWebhook`, `getWebhookInfo`).

Verified facts:
- Bale documents two separate update-delivery modes: `getUpdates` and webhook.
- Updates are retained on Bale's server until received by one of these methods; the documentation currently states the last 2,000 messages are retained for 24 hours.
- `getUpdates` supports `offset`, `limit` (1–100, default 100) and long-poll `timeout`. An update is considered confirmed as soon as a later `getUpdates` call uses an offset greater than that update's `update_id`.
- `setWebhook` sends an HTTPS POST containing the JSON-serialized Update to the configured HTTPS URL. The official method documents `url` as the required parameter and lists supported webhook ports 443 and 88.
- `deleteWebhook` disables webhook delivery so `getUpdates` can be used again.
- `getWebhookInfo` returns the webhook status; the documentation explicitly describes its `url` field.

Not documented in the reviewed official API reference:
- Exact retry schedule/count for a failed webhook POST, which HTTP status codes are retried, or when a delivery is abandoned.
- A webhook secret-token/header option or a signed-payload verification contract.
- Detailed `WebhookInfo` failure metadata such as pending count or last error fields.

Do not infer Telegram's retry or secret-header behavior for Bale merely because the API resembles Telegram. These points need a controlled real-bot verification before relying on them.

## 2. Chosen Phase 1 default: getUpdates as the durable intake protocol

Until webhook retry/acknowledgement semantics are confirmed, the safest default is one account-scoped long-poll worker using `getUpdates` and the already-built provider cursor/journal (Migration 003). This makes acknowledgement depend on a durable database watermark rather than an undocumented webhook retry behavior.

The poller must be single-writer per `business_id + channel + channel_account_id`, fenced by the Migration 003 cursor/batch APIs. Never run two uncoordinated pollers for the same bot/account.

### Required transaction sequence

1. Read the account's last contiguous, durably finalized provider Update ID from `provider_update_cursors`.
2. Request `getUpdates(offset = last_contiguous_update_id + 1, limit <= 100, timeout = configured long-poll value)`. Initial cursor behavior must be initialized explicitly using the existing Migration 003 API; do not invent a separate in-memory offset.
3. For every returned Update, in numeric `update_id` order, persist the immutable provider event through `record_provider_update`, including the original immutable payload hash and safe metadata. Do not acknowledge/advance the provider offset yet.
4. Claim and read the ordered batch through the Migration 003 cursor/batch APIs. Process each event:
   - for a supported private text message, create/resolve its canonical inbound record through the identity-aware inbound API;
   - for unsupported event types, group/channel messages, non-text media or events outside Phase 1 scope, record an explicit terminal `ignored` disposition with a reason (do not silently drop before persistence);
   - for an event requiring human identity review, retain the review state and do not advance past it until the defined provider-ordering policy permits progress.
5. Finalize every event in the claimed range with the existing provider update API. The contiguous watermark advances only when the full earlier range is terminal.
6. Only the next `getUpdates` call with an offset greater than the new contiguous watermark acknowledges those updates to Bale.

Crash/replay properties:
- Crash before journal commit: the same update is returned again; record it normally.
- Crash after journal commit but before inbound acceptance/finalization: the update remains unconfirmed at Bale because the cursor watermark has not advanced; replay is idempotent and the worker resumes from the durable journal.
- Crash after all events are terminal but before the next poll call: Bale may return duplicates; the existing provider Update ID idempotency prevents duplicate journal/inbound effects.
- Never call `getUpdates` with an offset beyond the contiguous durable watermark. In particular, do not use the maximum Update ID in a received batch as the next offset if an earlier event is unresolved.

This strategy deliberately reuses the account-level ordered journal and fencing tested in PostgreSQL CI; it does not create a second ad-hoc polling cursor.

## 3. Retention and lag limits

The official documentation states a retention window of the latest 2,000 updates for 24 hours. This is an external limit, not a promise of unlimited queueing. The worker therefore needs operational monitoring for:
- age of the oldest unconfirmed update / age of the contiguous cursor lag;
- difference between highest observed Update ID and last contiguous finalized ID;
- repeated provider or database failures;
- approaching the 24-hour / 2,000-update retention boundary.

A prolonged outage can exceed the provider retention window. The system must alert and record a possible provider-side gap; it must never silently jump the cursor to the newest Update ID.

## 4. Webhook mode remains a future option, not the current release default

The current workflow webhook is configured as POST with `responseMode=onReceived`, so n8n acknowledges before downstream processing. This is not accepted for release.

A future webhook implementation would need to:
1. durably record the raw immutable provider Update in the provider journal before returning HTTP success;
2. respond only after that commit;
3. process the journal independently through the same ordered worker and canonical inbox;
4. handle duplicate webhook deliveries idempotently;
5. validate the actual Bale webhook failure/retry behavior with controlled tests before assuming that a non-2xx response causes a retry.

Even after those tests, the webhook path must not send to an LLM or read/write customer state before the durable provider event is committed.

## 5. Provider identity and account mapping

The current `bale_crm 2` adapter hard-codes:
- `Business_ID = A001`;
- `channel = bale`;
- `channel_account_id = bale-primary`.

These may be valid deployment-scoped constants, but they are not evidence that the real bot is the provider account currently marked verified/enabled in PostgreSQL. Before connecting the poller:
- use an owner-controlled, read-only bot identity check (e.g. provider `getMe`) with the rotated/managed bot credential;
- compare the returned bot ID with `channel_accounts.provider_account_id`;
- confirm the exact `Business_ID`, `channel` and `channel_account_id` tuple exists and is `verified` + `enabled`;
- do not derive or accept Business_ID from the inbound customer payload.

The bot token must not be embedded as a literal in the saved HTTP Request URL. The official Bale API requires the token in the Bot API URL path, so the integration must construct that path from an approved managed secret at runtime. Rotate the currently embedded token before any release.

## 6. Event-shape scope

The official Bale Update schema allows optional event payloads such as `message`, `edited_message`, `callback_query` and payment-related events; at most one optional event payload is present in one Update. Message objects can contain text, media and other fields; chat types include private, group and channel.

Phase 1 may remain **private text only**, as the current adapter intends, but every received Update must first be durably journaled. Unsupported event types should be finalized as explicit ignored events rather than being filtered out before the provider journal. The current adapter's early `return []` for groups, non-text messages and other Update shapes would otherwise discard them before durable tracking.

The current code converts provider IDs to strings before the SQL interface. Preserve this: Bale documents user/chat IDs that can exceed signed 32-bit range, so do not narrow them to 32-bit integers in n8n or in any adapter field.

## 7. Decisions and remaining checks

Decision:
- Phase 1 canonical intake default = `getUpdates` long polling + Migration 003 ordered cursor/journal + canonical inbound acceptance.
- Webhook mode is not the default until the provider failure/retry contract has been tested and the current immediate-ack design is replaced.
- One poller per provider account; database cursor is the only authoritative offset.
- All updates are journaled before classification; unsupported shapes become explicit ignored records.

Still required:
1. Confirm actual bot/account ID and the trusted `A001 / bale / bale-primary` row with the owner.
2. Decide the poller's execution mechanism in n8n/Docker (single account lease, bounded long-poll duration, no duplicate schedulers).
3. Map existing Migration 003 function contracts to the exact inbound accept/resolution API calls and transaction boundary.
4. Test crash/restart after fetch, after journal commit, during inbound acceptance, after finalization and before the next offset-bearing `getUpdates` call.
5. Validate provider retention gap alerting and replay/recovery without skipping an Update ID.
6. Rotate the inline bot token and replace with a managed runtime secret before any live use.

No bot API request, webhook registration/deletion, n8n workflow edit, live database operation, Sheet/Qdrant write or real message send/receive was performed to create this decision record.
