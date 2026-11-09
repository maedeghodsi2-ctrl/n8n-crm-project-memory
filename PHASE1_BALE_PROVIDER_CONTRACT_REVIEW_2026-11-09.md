# Phase 1 — Bale Bot API contract and adapter boundary review

Date: 2026-11-09  
Status: **Read-only provider-contract review + GitHub design corrections. Not live-tested.**

## Scope

Reviewed the currently published official Bale Bot API documentation at https://docs.bale.ai/ and read the saved n8n draft for `bale_crm 2` (ID `5JoiNHqrA5YFLnYS`). No provider API request, webhook registration, n8n edit, workflow execution, database write or message send/receive was performed.

## Confirmed from the published Bale documentation

1. **Transport and response envelope.** Bot API calls use HTTPS at `https://tapi.bale.ai/bot<TOKEN>/METHOD_NAME`. JSON responses include `ok`; successful responses include `result`. For `sendMessage`, the returned result is a Message object. Interpret `ok=true` as provider acceptance only, not as proof of delivery or read.
2. **Update identity and order.** `Update.update_id` is documented as a unique integer that increases sequentially. The docs explicitly describe using it to ignore duplicate updates and recover the correct sequence when webhook updates arrive out of order. Keep it as a string/64-bit-safe value; never downcast to a 32-bit integer.
3. **Retention boundary.** The documented update retrieval behavior retains no more than the latest 2,000 updates and no longer than 24 hours. This is a bounded recovery window, not a durable event store.
4. **Message IDs are chat-scoped.** `Message.message_id` is documented as unique within a chat. It is not safe to impose uniqueness across every conversation handled by one bot account.
5. **Identifier width.** User and chat identifiers may exceed the signed 32-bit range (the docs describe up to 52 significant bits). Persist as text or a suitably wide integer; never use a 32-bit integer column.
6. **Webhook authentication.** The currently published `setWebhook` method documents the webhook URL parameter. The published API pages reviewed do not document Telegram's `secret_token` or `X-Telegram-Bot-Api-Secret-Token` header behavior. This is an absence from the current published contract, not proof that Bale could never add such a feature. Do not assume Telegram compatibility. An opaque URL path is obscurity, not cryptographic request authentication.
7. **Delivery/read receipts.** The published Update object/type list reviewed does not establish a provider delivery/read receipt event for outbound bot messages. Do not enable delivery/read reconciliation for Bale until an authoritative Bale contract or controlled sanitized provider example establishes the event, identifiers and ordering.
8. **Webhook retry guarantees.** The reviewed published API does not specify an end-to-end webhook retry/backoff contract. Do not design recovery around Telegram retry assumptions.

## Corrections made to the GitHub design package

A further static audit identified and corrected three schema/API defects:

- Migration 001 had two declarations of `outbound_outbox_provider_message_uq`. The duplicate second declaration would have stopped the migration at application time; it has been removed.
- The outbox provider-message unique index was changed from account-wide scope to `business_id + channel + channel_account_id + conversation_id + provider_message_id`.
- `outbound_delivery_receipts` now stores `conversation_id`. Receipt lookup, provider-message advisory lock and pending-receipt linking are chat-scoped. The event/update key remains unique at the business/channel/account scope.
- The receipt table references the canonical `conversation_state` row and references the exact outbox intent through a five-column foreign key including `conversation_id`. This blocks cross-chat receipt attachment at the relational layer.
- The `record_delivery_receipt` function signature, explicit runtime grant, exact rollback signature and smoke fixture were updated together.
- The synthetic smoke fixture now exercises a duplicate numeric provider message ID across two different chats and verifies receipts link only to their own chat. It remains unexecuted.

## Current n8n adapter findings (read-only)

- `bale_crm 2` is a 79-node draft, still inactive/unpublished. Its webhook is POST with `responseMode=onReceived` and currently acknowledges immediately.
- The draft contains no PostgreSQL node, and no inbox persistence happens before acknowledgement. It is not safe to register for live traffic yet.
- The normalizer supports private text only; other update shapes are dropped before persistence. Since Bale documents a global increasing `update_id`, a future durable account-level cursor must account for every update ID, including unsupported event types intentionally ignored by CRM, otherwise an ordering/gap processor may misinterpret skipped IDs as missing events.
- The current code sets `channel_account_id = bale-primary`; this is provisional. No owner-controlled `getMe` request was performed, so the actual bot User.id/provider-account mapping remains unverified.
- The bot token is still embedded literally in the inactive HTTP Request URL field. It must move to an approved secret-backed credential before any live sender enablement. The secret value is intentionally not reproduced here.
- Read-only credential inventory shows only `CRM PostgreSQL - Local`, a bootstrap `crm_app` credential. No least-privilege `crm_runtime` credential is present. The bootstrap credential must not be used by message-processing nodes.

## Required design before live ingress

1. Add an account-level update cursor/order policy based on numeric `update_id`: exact duplicate handling, bounded out-of-order buffer, gap detection/recovery, maximum wait, and terminal handling of intentionally ignored updates. Do not equate local `received_sequence` with Bale provider order.
2. Confirm bot identity with owner-controlled `getMe`; use the returned bot User.id as the verified provider-account mapping before replacing `bale-primary`.
3. Define a trusted webhook ingress boundary without assuming undocumented Bale secret headers. If the public provider cannot supply an authenticated signature/header, define and test the accepted compensating control and its limits before live customer traffic.
4. Implement durable inbox commit before HTTP 2xx and map SQL outcomes/errors to webhook responses; never send 2xx on a failed persistence transaction.
5. Move the bot token to a supported secret-backed n8n credential and provision a distinct least-privilege runtime PostgreSQL credential.
6. Establish retention/deletion for inbound payload, conflict evidence and output/receipt records; the schema's `retention_until` field by itself does not delete data.
7. Only after the above, validate controlled private-message receive/replay/out-of-order behavior and owner-only outbound acceptance. Do not register the production webhook or publish/activate `bale_crm 2` automatically.

## Validation state

- GitHub SQL/package edits and static review only.
- Migration 001 normalized SHA-256: `612c6dd617aca0fc2f63825557e2b49854d0cd50eccffa688c23611f51fdf941`.
- Migration 002 normalized SHA-256: `f037aaeb75b667ce7956e7a903512f59af529ce7d270991b47ad97ef7307e350`.
- Hashing implementation was checked against the standard `SHA256("test")` vector before hashing the files.
- No PostgreSQL 17 parser/server, migrations, functions, rollback, concurrency tests or smoke SQL were executed.
- No DB DDL/data, n8n workflow/credential, Google Sheets, Qdrant, webhook registration or provider message was changed.
- Frozen acceptance register remains unchanged; no test IDs were added.

Official reference: https://docs.bale.ai/.


## Ordering policy handoff

The separate account-level durable ordering proposal is in `PHASE1_BALE_UPDATE_ORDERING_POLICY_2026-11-09.md`. It defines a provider transport journal distinct from the CRM inbound inbox, a cursor anchored by an owner-approved cutover, contiguous draining, durable ignored-event handling, and account-level hold on unresolved gaps. It remains a proposal; migration 003 and its SQL smoke/concurrency fixtures have not been authored or executed.


The detailed API shape for the future cursor/journal/batch layer is in `database/functions/003_provider_update_ordering_api_contract.md`. It is still a contract draft, not an applied or executable migration.


## AUTHORITATIVE CHECKPOINT — Bale provider-ordering migration 003 third-pass review (2026-11-09)

Migration 003, its rollback, and its rollback-only smoke fixture now exist in GitHub. This supersedes the earlier stale notes above saying that the executable 003 files had not yet been authored.

Files:
- `database/migrations/003_phase1_provider_update_ordering.sql`
- `database/migrations/003_phase1_provider_update_ordering.rollback.sql`
- `database/tests/003_phase1_provider_update_ordering_smoke.sql`
- `database/functions/003_provider_update_ordering_api_contract.md`
- `PHASE1_POSTGRES_THIRD_PASS_REVIEW_2026-11-09.md`

Migration 003 normalized SHA-256 (checksum field replaced with 64 zeroes before hashing): `956bf43d9bc9cfef1e6d4ad11c675f3289fc13b2c0d9ddc79d4bd8651dd7e6f7`. Hash routine verified against standard SHA256("test") vector; the embedded digest was re-fetched and matches.

Third-pass SQL corrections: payload-conflict replay fences an active worker even if the original update was already terminal; `review_required` immediately clears worker lease and increments fencing generation; provider read/heartbeat/finalize/complete calls require cursor status `ready`; dispatch requires a supported private-text event and an exact account/update/chat/user/message/timestamp match to the single CRM inbox row; resolving one event does not release an active dead-lettered batch.

Static crosswalk: 5 tables/5 reverse-order drops; 9 functions/9 rollback signatures/9 exact grants (7 runtime + 2 migrator); 9/9 SECURITY DEFINER with fixed search_path; balanced lexical scan. The rollback-only smoke fixture has 38+ assertions and includes active-batch conflict fencing/reclaim plus review-required fencing. It has NOT been executed.

Still not done: PostgreSQL 17 parser/apply/rollback/concurrency rehearsal, Bale getMe/account binding, webhook auth/retry verification, trusted route binding, retention/purge, dead-letter release process, n8n commit-before-ack adapter. Main `bale_crm 2` remains inactive/unpublished and immediately acknowledges before durable storage; it has no PostgreSQL node. No DB, n8n, provider, Google Sheets, Qdrant or real message state changed. Do not register webhook or apply to existing `crm_state`.


## Final reclaim-state correction — 2026-11-09

A further edge-case review found that `accept_original_conflict` intentionally resets a nonterminal journal item from `review_required` to `received`, but the existing-batch reclaim path did not restore that item to `claimed`. Migration 003 now reclaims every nonterminal journal row (`received` or prior `claimed`) inside the exact frozen batch before returning the new worker lease. Terminal `dispatched`/`ignored` rows remain terminal and are not reprocessed. This preserves the same batch ID/range and makes the next finalize valid only for the new fencing generation.

The rollback-only smoke now tests both payload-conflict shapes: (a) a changed replay after the original item was dispatched, and (b) a changed replay while a later item is still nonterminal. Both fence the old worker; the latter verifies audited resolution, same-batch reclaim, re-claim of the row, and successful later processing. It also asserts that `review_required` finalization fences the worker.

Final normalized migration 003 SHA-256: `956bf43d9bc9cfef1e6d4ad11c675f3289fc13b2c0d9ddc79d4bd8651dd7e6f7`. Static crosswalk after this correction: five tables/five rollback drops; nine functions/nine rollback signatures/nine explicit grants; nine fixed-search-path SECURITY DEFINER functions; 43 smoke `RAISE EXCEPTION` assertions; lexical delimiter checks balanced. PostgreSQL parser/apply/rollback/concurrency execution remains NOT RUN.
