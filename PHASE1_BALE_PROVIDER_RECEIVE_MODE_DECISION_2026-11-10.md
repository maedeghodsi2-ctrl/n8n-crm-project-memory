# Phase 1 — Bale Provider Receive-Mode Evidence and Decision

**Date:** 2026-11-10  
**Status:** Official-doc evidence reviewed; polling is the recommended first POC mode, but no receive mode has been enabled or tested with the real bot.  
**Scope:** Bale Bot API only. No n8n workflow/credential, provider webhook, bot token, database, Sheet or Qdrant object was changed.

## 1. Official provider facts verified

Source reviewed: official Bale Bot API documentation, https://docs.bale.ai/ (sections “دریافت آپدیت‌ها”, “Update”, “getUpdates”, “setWebhook”, “deleteWebhook”, “getWebhookInfo”, “User”, “Chat”, “Message”).

| Topic | What the published docs say | Architecture consequence |
|---|---|---|
| Receive modes | Updates can be received via `getUpdates` or webhook. The docs describe them as separate methods; `deleteWebhook` disables the webhook before returning to polling. | Treat them as mutually exclusive for one bot/account. Do not run both against the same update stream. |
| Polling acknowledgement | `getUpdates(offset)` returns updates starting at the requested offset. An update is considered confirmed when a later `getUpdates` call uses an offset greater than that update's `update_id`. Offset must be one greater than the highest previously received update ID. | A poller can defer provider confirmation until its previous response has been durably journaled. |
| Polling bounds | `limit` is 1–100 (default 100); `timeout` is a long-poll wait in seconds. A negative offset retrieves from the end and forgets all earlier updates. | Use a bounded positive offset and limit ≤100. Never use negative offset in the CRM poller. |
| Update identifier | `update_id` is documented as unique, starting from zero and increasing sequentially; it supports duplicate detection and recovery of correct order when updates arrive out of order. | Preserve it exactly as text and as a numeric ordering value. Migration 003 already models this account-wide numeric ordering domain. |
| Update shapes | An Update can contain at most one optional update payload. Documented fields include `message`, `edited_message`, `callback_query`, and `pre_checkout_query`. | Journal every well-formed Update ID, even if its event type is currently unsupported by the CRM. Do not drop the event before journaling. |
| Message identity | `message_id` is unique within its chat. `chat.id` identifies the conversation. `from` is optional on Message; for channel-originated messages it may be absent. | Keep `conversation_id=chat.id` separate from `platform_user_id=from.id`. Never fall back from missing sender ID to chat ID; quarantine/review instead. Do not use message_id alone as account-global idempotency. |
| User/chat numeric range | The docs warn that user IDs may exceed signed 32-bit; User.id and Chat.id can be up to 52 bits. | Convert numeric IDs to decimal strings immediately; never pass through a 32-bit integer. The current SQL text/numeric(20,0) representation is suitable. |
| Webhook setup | `setWebhook` takes an HTTPS URL and sends JSON-serialized Updates by HTTPS POST. Supported ports are 443 and 88. `getWebhookInfo` reports the current URL; it is empty when polling is in use. | Use read-only `getWebhookInfo` before any cutover. Do not overwrite an existing URL automatically. |
| Provider retention | The docs state that undelivered updates are retained up to the latest 2000 messages for 24 hours. | Poller outage/backlog needs an alert well before the 24-hour window or 2000-update bound is exhausted. This is not a substitute for CRM persistence. |
| API token | Bot API requests use HTTPS URLs in the form `https://tapi.bale.ai/bot<token>/METHOD_NAME`. | The token must be kept in managed secret storage and excluded from workflow-visible static URLs, GitHub, execution data and reports. Rotate the token embedded in the current draft before release. |

## 2. What is not established by the official documentation

The public API reference reviewed on 2026-11-10 does **not** specify:
- whether a failed webhook POST (non-2xx, timeout, connection reset) is retried;
- retry count, retry schedule, expiry or dead-letter behavior for webhook delivery;
- a webhook `secret_token`, signature header or other request-authentication parameter for `setWebhook`;
- an IP allowlist or signed body field that would let the receiver authenticate the webhook sender.

A search of the official documentation page found no `retry`, `secret_token` or `authentication` entry. This is a documentation gap, not proof that Bale cannot support any such mechanism. Do not copy Telegram's webhook retry or secret-header contract into Bale without evidence.

Therefore, a webhook response-after-commit design is not yet a proven reliable-delivery contract. The current n8n node's `onReceived` mode is definitely too early; but changing it to a non-2xx-on-error response is not sufficient until provider retry behavior is established.

## 3. Receive-mode recommendation for the first Bale POC

**Recommend a dedicated `getUpdates` poller for the first controlled POC**, rather than activating the current webhook draft.

Reasons:
1. The provider documents an explicit acknowledgement mechanism: the next offset confirms all prior update IDs.
2. Inbound transport can remain outbound-only from n8n; no public webhook endpoint or undocumented webhook-authentication assumption is required.
3. The poller can commit the full provider update envelope to the account-scoped journal before advancing its durable offset.
4. Exact replay is naturally handled by Migration 003's scoped Update ID + immutable payload comparison.
5. The current main workflow's immediate webhook response and exposed inline sender token are not release-ready.

This is an architecture recommendation, not an instruction to call `deleteWebhook`, `getUpdates`, `getMe`, or any bot endpoint now. The actual bot/account ID and trusted `A001 / bale-primary` mapping still require owner-controlled read-only verification with the rotated/approved credential.

## 4. Required polling topology

Keep three responsibilities separate:

```text
Bale getUpdates poller
    |
    | fetch page at durable next_offset
    v
Normalize every Update + compute canonical hash
    |
    | record_provider_update (one row per Update ID)
    v
Provider update journal (Migration 003)
    |
    | after entire fetched page is durable:
    | advance provider-poll acknowledgement cursor
    v
Next getUpdates call with offset = ack_update_id + 1

Separate ordered worker:
provider_update_batches -> read_claimed_provider_updates
    -> accept_inbound_message (Migration 002/004)
    -> finalize_provider_update -> complete_provider_update_batch
    -> shared CRM response pipeline -> response_results/outbox
```

### Required durability invariant

The poller must never request an offset greater than an Update ID whose payload (or durable conflict evidence) is already committed to `provider_update_journal`.

For one fetched page:
1. Fetch with the current stored `next_offset`; do not increment it in memory before receiving the page.
2. Normalize every response item. Preserve the original `update_id` string and complete canonical payload needed for replay/conflict diagnosis.
3. Call `record_provider_update` for every item. `accepted_new`, exact `duplicate_noop`, or a fully persisted `review_required` conflict are durable outcomes. A malformed ID, SQL error, connection error or uncertain commit stops this page; do not advance the polling offset.
4. After every item in the page is known durable, atomically advance the durable polling acknowledgement watermark to the highest safely contiguous Update ID represented by the page.
5. The next API call uses `offset = durable_ack_update_id + 1`. If the process crashes before step 4, the provider may return duplicates; Migration 003 must return `duplicate_noop`. If it crashes after step 4, all updates confirmed by that offset are already durable in the journal.
6. A numeric gap or a payload conflict holds the poll-ack watermark. Do not jump the offset over an unresolved ID. Use the audited Migration 003 operator resolution before resuming.

### Important cursor separation

Migration 003 currently has:
- `max_seen_update_id`: highest Update ID already stored in the provider journal;
- `last_contiguous_update_id`: advanced by `complete_provider_update_batch` only after each item in the frozen range is terminally `dispatched` or `ignored`.

These are not the same as the provider's polling acknowledgement watermark. Do **not** use `last_contiguous_update_id` as the polling offset: it is a processing-completion cursor, not an ingestion-commit cursor. Delaying provider acknowledgement until all CRM/LLM processing finishes would unnecessarily couple transport receipt to answer latency and could cause the same unprocessed page to be returned repeatedly.

A safe poller therefore needs a separate durable `poll_ack_update_id` / `next_offset` and an account-scoped polling lease/generation so two poller executions cannot advance the same offset concurrently. The lease must be separate from Migration 003's processing-worker lease. The advance API should verify that every Update ID in the requested contiguous range has a journal row (including intentionally ignored and conflict-held events) before changing the acknowledgement watermark.

**Migration decision remains open:** do not edit Migration 003 after its CI PASS. The poll-ack cursor/lease must be a new additive migration/API. Migration 005 is currently reserved for retention policy design; do not silently repurpose or renumber it. Decide the migration sequence explicitly before writing DDL (e.g. keep retention as 005 and place the polling extension after it, or formally reschedule retention). See `PHASE1_BALE_POLL_ACK_CURSOR_006_DESIGN_2026-11-10.md` for the proposed cursor, lease, APIs, page state machine, crash/replay and gap/conflict behavior. Migration 006 is a provisional slot only; it is not authored or applied.

## 5. Normalization rules for the current Phase 1 scope

- Supported CRM event remains private text from a non-bot sender.
- `conversation_id` = `message.chat.id`; `platform_user_id` = `message.from.id`; `provider_message_id` = `message.message_id`; `provider_update_id` = `update.update_id`.
- If `message.from` is absent, do not substitute chat ID as person ID. Persist the event as non-dispatchable/review or known-ignored under the approved event policy.
- Private non-text, group/channel, edited-message, callback and payment events remain outside current CRM answer scope, but their well-formed Update IDs must still be journaled and explicitly finalized as `ignored` or `review_required` according to a versioned adapter policy.
- Unknown future Update shapes must not silently disappear. Persist and hold for review.
- Hash a deterministic canonical JSON representation. Do not hash local receive time, random n8n execution IDs or LLM-authored fields.

## 6. Conditional webhook path

A webhook remains an option only after an owner-controlled probe establishes:
1. how Bale treats endpoint responses 2xx vs non-2xx;
2. whether it retries failed delivery and for how long;
3. what request-authentication mechanism Bale actually supports (or which compensating public-edge controls are approved);
4. how `getWebhookInfo` will be used to detect/correct drift.

Only then wire n8n `responseMode=responseNode` (Respond to Webhook) downstream of committed `record_provider_update`. Every path must reach exactly one explicit response node; no empty-item branch may silently terminate with 200. The DB failure path must not flow into the success response.

## 7. Owner/implementation gates

1. Verify the real bot identity via the official `getMe` method with the owner-approved rotated credential; capture only non-secret bot ID/username evidence.
2. Verify the canonical server-side channel account maps the actual provider bot ID to Business_ID `A001`, channel `bale`, internal account key `bale-primary`, and status verified/enabled.
3. Approve polling as the first receive mode, or supply evidence that webhook retries/authentication satisfy the same durability boundary.
4. Design the separate poll acknowledgement cursor and singleton poller lease as a new additive migration/API; keep Migration 003 unchanged.
5. Build a separate inactive Bale adapter/poller. Do not patch or activate `bale_crm 2` during this step.
6. Test page replay, crash-before-ack, crash-after-ack, gaps, changed payload, unsupported Update types and two concurrent poller attempts using synthetic data.
7. Keep the 45-scenario acceptance register frozen. These are implementation-rehearsal cases inside approved boundaries, not new acceptance IDs.

## 8. Safety state

No provider API request, webhook registration/deletion, bot credential read, n8n workflow edit/activation, live PostgreSQL write, Sheet/Qdrant operation or customer message occurred during this evidence review. `bale_crm 2` remains inactive/unpublished. The embedded bot token must be rotated before any release.


## Canonical account registry cross-check — 2026-11-10

Migration 001 already has the required trusted account columns:
- `business_id`, `channel`, `channel_account_id` (internal stable account key);
- `provider_account_id text NOT NULL` (actual provider bot/account ID);
- `credential_reference` (secret/credential reference only, never a token value);
- `enabled`, `verification_status`, `verified_at` and bounded processing settings.

The table primary key is `(business_id, channel, channel_account_id)` and a database unique constraint enforces `(channel, provider_account_id)`; the same provider account cannot be assigned to two Business_ID values on one channel. Thus `bale-primary` belongs in `channel_account_id`; the actual numeric/string Bale Bot `getMe().id` belongs in `provider_account_id`. The current `A001 / bale / bale-primary` workflow constants are not a substitute for that verified row.

Owner-controlled verification procedure (not performed by this review): call the read-only `getMe` method using the newly rotated managed credential, capture only the non-secret returned bot `id` and `username`, compare the exact ID string with the intended `channel_accounts.provider_account_id`, and separately inspect `getWebhookInfo` before choosing polling/webhook mode. No token value or API response was read during this work.



## Poll-cursor source-review addendum — 2026-11-10

A deeper review of the provisional Migration 006 design clarified three receive-boundary rules:

1. The local poll cursor is now named `safe_ack_update_id`: it is the highest contiguous Update ID whose journal/conflict evidence is durable and which is safe to confirm on the *next* getUpdates request. It does not claim Bale has already received that acknowledgement. If a request times out, retry the same offset and re-read local state.
2. A changed-payload conflict may be provider-acknowledged only after both the original provider journal row and immutable conflict evidence have committed. The poller can then continue intake; Migration 003 remains `review_hold` and does not dispatch the conflict without operator resolution.
3. A numeric gap must be resolved across both the poll safe-ack cursor and Migration 003's processing cursor in one audited transaction. A poll-only gap skip is not acceptable.

### Existing-bot cutover baseline

A new, never-consumed stream may use baseline `-1` and first offset `0`. An existing bot/webhook-to-polling cutover must use an explicit owner-approved baseline; it must not assume `-1` or auto-anchor to the first event observed. The reviewed Bale WebhookInfo schema documents the current URL, but not a pending-update count or the last confirmed Update ID. A diagnostic getUpdates call without an offset does not itself confirm the returned page; a later call with an offset greater than an Update ID performs confirmation. If a staged first-unconfirmed page is used to propose a baseline, both M003 and poll cursors must be initialized to that exact approved baseline before journal processing starts. An existing initialized M003 cursor cannot be silently rebased.

The full source review is recorded in `PHASE1_BALE_POLL_ACK_CURSOR_006_SOURCE_REVIEW_2026-11-10.md`. No getMe, getWebhookInfo, deleteWebhook, setWebhook or getUpdates request was made. No DDL, credential or n8n workflow was changed.


## Ordered-worker classification cross-check — 2026-11-10

Migration 003 finalize_provider_update already supports review_required. The planned ordered worker can therefore route known unsupported Update types to ignored and unknown-but-well-formed Update shapes to review_required through the existing fenced batch API; it does not need to update the journal table directly. Poll safe-ack remains separate from processing: a review_required item may be provider-acknowledged once its canonical journal payload is durable. If the review_required reason is a changed-payload conflict, the matching provider_update_conflicts row must also be present. Migration 003's worker cursor stays review_hold until an operator resolves the event.


## Retention and adapter documents — 2026-11-10

Migration 005's owner decision requirements are captured in `PHASE1_M005_RETENTION_OWNER_DECISION_MATRIX_2026-11-10.md`. It includes M006 poll-failure and poll-operation audit classes; no retention durations are assumed. The separate receive-only workflow topology is in `PHASE1_BALE_POLL_ADAPTER_N8N_WORKFLOW_DESIGN_2026-11-10.md`. These are design documents only; no provider method or n8n workflow was called/created.


## Token-path isolation and installed n8n node review — 2026-11-10

The linked n8n instance reports HTTP Request node v4.5 with `responseFormat=text`, `fullResponse` and `neverError`; Code node v2 is sandboxed without `require`/network. There is no dedicated URL-path secret credential field in the returned HTTP Request schema. The recommended token boundary is therefore a private internal Docker proxy that reads a read-only secret file and injects the token into the Bale upstream path; see `PHASE1_BALE_TOKEN_PATH_PROXY_DESIGN_2026-11-10.md`. No workflow, proxy, Docker network, secret or API call has been made.
