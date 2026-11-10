# Phase 1 — Bale durable ingress and n8n adapter contract

Date: 2026-11-09  
Status: **Design contract only. No n8n nodes or credentials changed. No live webhook registered.**

## 1. Purpose

This contract connects the Bale account-level provider journal (migration 003) to n8n while keeping the existing CRM inbound inbox and response pipeline as separate responsibilities. The central invariant is:

**HTTP 2xx is allowed only after the exact Bale Update has been durably committed to `provider_update_journal`.**

The provider journal must receive every well-formed Update ID, not only private text messages. Supported CRM messages are later dispatched into the single `crm_runtime.inbound_messages` inbox by the ordered worker. Known unsupported events are journaled and later finalized as `ignored`; unknown event shapes are journaled and held for review.

## 2. Exact n8n response behavior

Use the Webhook node response mode **Using Respond to Webhook node**, not `onReceived` / Immediately.

Important documented n8n behavior from the Webhook and Respond to Webhook node docs:

- Immediately responds before the downstream durable write.
- Respond to Webhook gives explicit control of status/body/headers.
- If the workflow errors before the first Respond to Webhook node, n8n returns an error response (500).
- If the workflow finishes without executing any Respond to Webhook node, n8n returns a standard 200 response.

Therefore:

1. Every valid, non-error branch must reach exactly one explicit Respond to Webhook node.
2. Never let a filter/Code node return an empty item array and silently end the webhook execution.
3. Do not enable `Continue On Fail` on the durable Postgres call unless its error output is wired to an explicit non-2xx response. A DB error must not reach the 200 response node.
4. No branch may call an immediate-response node before the database commit.
5. Keep the response path short and independent from LLM/CRM composition; slow response generation happens after durable receipt.

Reference: https://docs.n8n.io/integrations/builtin/core-nodes/n8n-nodes-base.webhook/ and https://docs.n8n.io/integrations/builtin/core-nodes/n8n-nodes-base.respondtowebhook/.

## 3. Proposed ingress topology

### 3.1 Webhook entry and trusted route

- Webhook receives POST from Bale.
- The adapter obtains `business_id`, `channel='bale'` and `channel_account_id` from a server-side route/configuration binding, not from arbitrary JSON body fields.
- The channel account must already be owner-verified and bound to the actual Bale bot User.id obtained through an owner-controlled `getMe` check. Store that value in `crm_control.channel_accounts.provider_account_id`; the exact credential-reference field is `credential_reference`. `bale-primary` is only the internal `channel_account_id`, not the provider ID.
- The current Bale `setWebhook` contract documents a URL parameter but does not document a Telegram-compatible secret-token header. Do not imply that an opaque URL path is a cryptographic signature. Any path capability token is only a compensating control and must have a documented exposure/rotation policy before live customer use.
- Keep polling and webhook reception mutually exclusive for the same bot account. Read `getWebhookInfo` before any cutover; never overwrite an existing webhook automatically.

### 3.2 Normalize every Update; do not discard

The normalizer must return one transport envelope for every well-formed update ID. It must not return `[]` solely because an event is outside the current CRM feature scope.

Minimum envelope:

- trusted business/channel/account scope;
- exact `update_id` as text (no 32-bit conversion) plus validated numeric form for API ordering;
- versioned `event_type`;
- deterministic canonical JSON payload and SHA-256;
- optional chat/conversation ID, platform user ID, provider message ID, provider event timestamp;
- received timestamp and adapter version.

Initial event classification:

| Event | Initial classification | Journal action |
|---|---|---|
| New private-chat text message from a non-bot | `private_text_message` | Persist; ordered worker may dispatch to CRM inbox |
| Private non-text message outside current feature scope | Known ignored event | Persist; worker finalizes `ignored` |
| Group/channel message | Known ignored event | Persist; worker finalizes `ignored` |
| Edited message, callback, pre-checkout/payment event outside Phase 1 | Known ignored event | Persist; worker finalizes `ignored` |
| Unknown future Update shape | Unknown event type | Persist; worker finalizes `review_required` and account holds |
| Missing/malformed `update_id` | Invalid envelope | Explicit non-2xx response; never silently return 200 |

Unknown events default to review, not ignore. Adding support for an event type is an explicit adapter-version change.

### 3.3 Stable payload fingerprint

Before hashing, create a canonical JSON representation with recursively sorted object keys and stable scalar serialization. Compute the hash from that canonical representation and pass the exact same representation to the SQL API. This avoids a false payload conflict caused only by JSON key order. Do not include volatile local receipt time in the provider payload hash.

Preserve provider event time separately. For Bale Message.date, convert seconds to a UTC timestamp without changing the source value. Keep numeric user/chat identifiers as text in the n8n envelope and SQL parameters.

### 3.4 Durable write and response

Use the n8n Postgres Execute Query operation to call only:

`crm_runtime.record_provider_update(...)`

- Use positional query placeholders (`$1`, `$2`, …) and the Postgres node's Query Parameters field. Do not interpolate payload text into SQL strings.
- The trusted account route values are fixed by server-side configuration. Do not accept `business_id`, `channel_account_id`, recipient or Customer_ID from the untrusted body.
- The function call must commit as its own database transaction before any successful HTTP response.
- Outcomes `accepted_new`, `duplicate_noop` and a durably recorded `review_required` conflict are all safe to acknowledge with HTTP 200 because the transport event/evidence is now persisted. The response should be minimal and must not claim the CRM answer was processed or sent.
- Invalid envelope/route should produce an explicit 4xx.
- Database/connection/commit errors must produce non-2xx (500 on unhandled error; an explicit 503 is acceptable only when the error branch is deliberately handled and can never flow into the 200 response node).

Suggested success body: `{"ok":true,"durable":"recorded"}`. This means the update is safely stored, not that it has been answered or sent.

## 4. Separate ordered worker

The worker should not be the same synchronous HTTP acknowledgement path. It may be a separate scheduled workflow or a controlled worker trigger, but it must use the migration 003 API only:

1. `claim_provider_update_batch` — one account-level contiguous provider range, using the lease/generation fence.
2. `read_claimed_provider_updates` — process in numeric `update_id` order.
3. For `private_text_message`: call `accept_inbound_message` with idempotency key derived from trusted account + exact update ID; then call `finalize_provider_update(...,'dispatched', inbound_message_id,...)`.
4. For a known ignored type: call `finalize_provider_update(...,'ignored',NULL,...)`.
5. For unknown/ambiguous type: call `finalize_provider_update(...,'review_required',NULL,...)`; this fences the worker and holds the account.
6. Complete the provider batch only after all IDs in its frozen range are durably terminal.

The provider journal is not a second CRM work queue. It is the account-level transport/order layer. The existing `inbound_messages` table remains the single CRM inbox; the existing per-conversation sequence remains independent.

Crash/replay contract: if the worker commits `accept_inbound_message` but crashes before provider-finalize, the same provider update is replayed; scoped inbound idempotency returns `duplicate_noop`, after which the worker finalizes the same provider journal row. Do not create a second CRM turn.

## 5. Retention and minimization

- Store only the canonical fields required for duplicate detection, routing, audit and supported event handling.
- Keep raw payload storage out of the long-lived CRM/LLM path. If raw payload retention is temporarily required for provider recovery, apply a specific retention window and deletion mechanism.
- `retention_until` is metadata, not deletion. A purge worker/policy must cover provider journal payloads, payload conflicts and operation evidence according to the approved retention schedule.
- Do not place bot tokens, webhook path secrets, or database credentials in code fields, static payloads, GitHub or execution logs.

## 6. Bounded integration acceptance and stop point

Do not add acceptance IDs or change the frozen 45-scenario register. Map tests to existing scenarios only where the relationship is direct.

### Gate A — isolated PostgreSQL 17

- Apply 001→002→003 to a separately approved disposable DB with pre-provisioned roles.
- Run the existing rollback-only smoke fixtures, including provider ordering and both payload-conflict/reclaim shapes.
- Run bounded concurrency checks: duplicate ID, interleaved chats, concurrent ingress for next expected IDs, competing worker claims, stale worker after review hold.
- Roll back 003→002→001 and verify no synthetic objects/rows remain.

### Gate B — n8n acknowledgement behavior

- Durable commit success → explicit HTTP 200.
- Exact duplicate → durable duplicate no-op → HTTP 200.
- Changed payload same update ID → conflict journal + account hold → HTTP 200 only after that evidence commits.
- Database unavailable/transaction error → HTTP non-2xx; prove no silent 200 branch.
- Unsupported known event → journaled before HTTP 200, later ignored.
- Unknown event → journaled before HTTP 200, then review hold.
- Malformed/missing update ID → explicit 4xx; no silent item-drop/200.

### Gate C — controlled provider cutover

- Verify bot identity via owner-controlled `getMe` and bind exact provider ID.
- Inspect `getWebhookInfo`; record current state and approved cursor baseline.
- Confirm no competing polling receiver.
- Only after explicit release approval, run owner-only inbound/replay/out-of-order and separate outbound acceptance checks. No real customer traffic.

**Stop point:** the adapter architecture is frozen after the trusted account route, 003 cursor baseline, event classification, canonical payload/hash contract, commit-before-ack response mapping, retention and recovery path are all approved. Test closure is only after A/B/C pass on the disposable/owner-controlled path. No live cutover is implied.

## 7. Current implementation state (read-only observation)

The saved `bale_crm 2` draft remains 79 nodes, inactive/unpublished. Its webhook is still set to `onReceived` with immediate acknowledgement; the current normalizer returns no items for non-private-text/group shapes; no PostgreSQL node or durable journal call exists in the path; `bale-primary` remains provisional; the sender token remains literal in the inactive HTTP URL field. No changes were made to the workflow or credentials in this review.


## 8. Read-only live-node crosswalk — 2026-11-09

A fresh read-only fetch of the saved `bale_crm 2` draft (workflow ID `5JoiNHqrA5YFLnYS`) reconfirmed that this contract is not yet implemented. The draft is 79 nodes, `active=false`, `activeVersionId=null`, and was last saved at `2026-11-08T22:21:06.086Z`.

### 8.1 Ingress mismatches

| Contract requirement | Current saved node behavior | Required correction before integration |
|---|---|---|
| Commit-before-ack | `Bale Inbound Webhook` uses `responseMode=onReceived`; response is returned before downstream processing | Set `Using Respond to Webhook`; allow exactly one 2xx path after `record_provider_update` commit |
| Journal every well-formed Update ID | `Normalize Bale Ingress` returns `[]` for non-private-text/group/non-text updates | Emit a classified envelope for every valid `update_id`; known unsupported types must be journaled as ignored; unknown types must be held for review |
| Explicit invalid-envelope response | Missing/unsupported fields can lead to an empty output or a thrown error while immediate acknowledgement has already happened | Route malformed/missing update IDs to an explicit 4xx; do not permit silent empty-output branches |
| Stable account routing | Normalizer hard-codes `channel_account_id='bale-primary'` | Resolve account scope from a server-side route/config binding after owner-controlled `getMe`; bind `provider_account_id` to the verified bot ID |
| Correct participant identity | Normalizer uses `message.from || {}` and falls back from missing `from.id` to `chat.id` for `platform_user_id` | For a dispatchable private-text event, require `message.from.id`; never substitute chat ID for sender ID. Missing/ambiguous sender is review-required |
| Canonical journal payload | Hash node hashes `JSON.stringify(update)`; `Finalize Bale Ingress` removes `raw_payload_hash_input`, and no `canonical_payload` object is emitted | Construct the minimized canonical JSON object with stable key ordering; hash that exact object and pass the same object to SQL |
| Provider event time | Normalizer emits `provider_timestamp` from `message.date` | Map the source timestamp to the SQL/API field `provider_event_at`; preserve source seconds separately if needed |
| Event classification | No `event_type` is emitted | Emit a versioned event class such as `private_text_message`, `known_ignored:<type>`, or `unknown:<type>` |
| Ordered update ID | Normalizer emits `provider_update_id` as text only | Validate a decimal non-negative update ID without lossy numeric conversion; pass exact text to migration 003, which also stores the numeric ordering form |

The present normalizer's fallback from `message.from.id` to `message.chat.id` is a concrete identity-boundary defect. Bale's own schema documents these as separate User and Chat identifiers, and documents that `from` may be absent for some message classes. The supported private-text dispatch contract therefore requires an actual `from.id`, not a fallback.

### 8.2 Exact SQL call mapping

Migration 003's runtime ingress API is:

`crm_runtime.record_provider_update(text,text,text,text,text,text,jsonb,text,text,text,timestamptz)`

The 11 positional values must map in this order:

1. trusted `business_id` (the current workflow's deployment-scoped `A001`, not a body field);
2. literal channel `bale`;
3. verified server-side `channel_account_id` (not the current provisional hard-coded alias unless it has been registered and verified);
4. exact `update_id` text;
5. versioned `event_type`;
6. SHA-256 of the canonical JSON;
7. the exact same canonical JSON object;
8. `message.chat.id` as conversation ID, or null for event classes without a chat;
9. `message.from.id` as platform user ID, or null for non-dispatchable event classes;
10. `message.message_id` as a chat-scoped provider message ID, or null when absent;
11. `message.date` converted to UTC for `provider_event_at`, or null when absent.

Do not map the current `idempotency_key` field to the provider journal API; that function deduplicates on the account-scoped numeric `update_id`. The downstream CRM inbox still receives its own deterministic key derived from trusted account plus exact update ID.

The workflow adds deployment-scoped `business_id='A001'` in `Identify Business` after normalization. This can be trusted only while the workflow remains dedicated to that business and the account registry binds the verified Bale bot account to the same business. It does not establish actual bot identity by itself.

### 8.3 Outbound response classification

Bale's documented API envelope has `ok` plus an optional `description`; failed responses include numeric `error_code`. A successful `sendMessage` returns the sent Message object, whose `message_id` is the provider message ID.

The current `Finalize Bale Send Result` correctly treats `ok === true` as provider acceptance (not delivery) and reads `result.message_id`. Its rejection test checks `response.error` or `response.description` but omits documented `response.error_code`. Add `error_code` to the explicit-rejection condition and preserve the code in the outbox result. A timeout or ambiguous transport outcome remains `unknown`; it must not trigger an automatic duplicate send.

The saved `Bale Send Message` node still has the bot token embedded in its URL field rather than a secret-backed credential. Keep it out of source files, execution samples and reports; move it to approved secret-backed configuration before any live sender release.

### 8.4 Reconfirmed implementation boundary

- No PostgreSQL node, provider journal call, or Respond to Webhook node exists in the current 79-node graph.
- The only listed PostgreSQL credential remains the bootstrap/local credential; there is no dedicated `crm_runtime` credential available for this workflow.
- No workflow node, connection, parameter, credential, database object/row, provider webhook, Sheet, Qdrant record or test-register status was changed in this read-only crosswalk.
- The next implementation unit is the isolated durable receiver plus explicit response branch, followed by a separate account-ordered provider-journal worker. Do not attach the existing bootstrap `crm_app` credential to a workflow.

References: official Bale API schema at https://docs.bale.ai/ (Update, User, Chat, Message, getMe, sendMessage, setWebhook, getWebhookInfo); n8n Webhook and Respond to Webhook behavior at https://docs.n8n.io/integrations/builtin/core-nodes/n8n-nodes-base.webhook/ and https://docs.n8n.io/integrations/builtin/core-nodes/n8n-nodes-base.respondtowebhook/.


## Bale receive-mode evidence addendum — 2026-11-10

See `PHASE1_BALE_PROVIDER_RECEIVE_MODE_DECISION_2026-11-10.md` for the official-doc evidence and recommended POC mode.

The official Bale docs describe both `getUpdates` and webhook. Polling has a documented acknowledgement rule: an update is confirmed when a later `getUpdates` call uses an offset greater than its `update_id`. The webhook docs specify HTTPS POST and a URL, but the public reference does not document failed-POST retry semantics, retry limits, or a secret-token/signature header. The absence of a documented parameter is not proof it is unsupported; do not assume it exists.

**POC recommendation:** use one dedicated `getUpdates` poller until webhook retry/authentication behavior is empirically verified. Its equivalent of commit-before-ack is: journal every Update ID first, then advance the durable polling offset. Do not advance offset on any uncertain write. Polling and webhook are mutually exclusive per bot account.

Migration 003's `last_contiguous_update_id` is a processing-completion watermark advanced only after the entire frozen batch is terminal; it is not the provider polling acknowledgement watermark. A polling adapter therefore requires a separate durable poll-ack cursor and account-scoped poller lease. Do not alter Migration 003 or reuse its processing cursor to emulate provider acknowledgement. A new additive migration/API and its position in the migration sequence must be decided before implementation.

The current `bale_crm 2` remains unchanged and inactive. No `getUpdates`, `deleteWebhook`, `getWebhookInfo`, `getMe` or send API was called during this documentation review.
