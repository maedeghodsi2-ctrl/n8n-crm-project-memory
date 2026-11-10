# Phase 1 — Bale durable ingress inbox and outbound outbox design
Date: 2026-11-09
Status: **Design proposal only — no PostgreSQL DDL, role, table, row, transaction, webhook registration, publication, or activation has been applied.**

## 1. Current live n8n state (verified)
- Main workflow: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`.
- Current draft version: `29891f5a-6702-43e5-a485-e6567da7a465`, 79 nodes.
- Main workflow remains inactive and unpublished (`active=false`, `activeVersionId=null`).
- Ingress graph: Bale POST webhook → normalize private text event → SHA-256 payload digest → remove raw serialized payload → existing `Identify Business` → Phase 1 core.
- Egress graph: `Response Guard` → channel-origin/eligibility gate → Bale `sendMessage` → response classification. The sender endpoint reuses the existing Bale bot token from the legacy flow. The token itself is not included in this document.
- Initial ingress rejects non-private chats, non-text updates, and bot-originated messages.
- Current draft is **not operationally live**: provider webhook is not registered; no provider event or outbound send has been tested.
- The generated production webhook hostname is `desktop-60tp8ff.tail10f800.ts.net`. This is a Tailscale-style hostname and has not been proven reachable from Bale's public infrastructure.
- Current webhook node is configured for immediate acknowledgement (`responseMode=onReceived`). This must change before the database-acknowledgement contract is implemented.
- The adapter currently sets `channel_account_id=bale-primary` as a provisional label, not a provider-verified bot account ID. The private-chat event carries separate `platform_user_id` and `conversation_id`, while the legacy `User_ID` field currently receives `chat.id`.
- The current output gate is structural only. No durable outbound command/attempt record is persisted yet.

## 2. Design goals and non-goals
Goals:
1. Persist an inbound update durably before returning success to Bale.
2. Enforce scoped idempotency and payload-conflict handling in PostgreSQL, not only in n8n memory.
3. Recover accepted-but-unprocessed inbound events after workflow crashes.
4. Serialize processing within one business/channel-account/conversation without conflating conversation lease versions with customer-state versions.
5. Persist outbound intent before any provider call and distinguish attempted, accepted, rejected, unknown, delivered, and read.
6. Keep customer identity mapping and physical Customer_State writer semantics explicit and reviewable.

Non-goals at this stage:
- No migration of the existing Google Sheets CRM.
- No assumption that `CRM_Final` is already an append-only event log.
- No customer-state writes until the duplicate-column, consent, and field-precedence contracts are approved.
- No real customer sends/receives.
- No cross-channel identity merge from a matching username, display name, phone text, or numeric provider ID.

## 3. Proposed logical PostgreSQL objects (not created)

### A. `crm_control.channel_accounts`
Purpose: trusted server-side mapping of a provider account to a tenant/business.
Required attributes:
- `business_id`
- `channel`
- `channel_account_id` (stable internal account key)
- `provider_account_id` (verified provider bot/account ID, for example from a read-only bot identity call)
- `credential_reference` (n8n credential/secret reference only; never the token value; exact column name in Migration 001)
- `enabled`, `created_at`, `updated_at`

Uniqueness: primary key (`business_id`, `channel`, `channel_account_id`) plus the schema-enforced unique constraint (`channel`, `provider_account_id`) in Migration 001. This prevents the same provider bot/account ID being assigned to two Business_IDs on the same channel.
The provisional value `bale-primary` must not be treated as the provider's actual bot ID until verified.

### B. `crm_identity.customer_channel_identities`
Purpose: explicit mapping from provider identity to canonical CRM customer.
Required attributes:
- `business_id`, `channel`, `channel_account_id`, `platform_user_id`
- `customer_id` (canonical ID, selected from the approved CRM identity source)
- `verification_status`, `verified_at`, `source`, `created_at`, `updated_at`

Unique key: (`business_id`, `channel`, `channel_account_id`, `platform_user_id`).
Unknown or ambiguous identities must be quarantined/reviewed before customer-specific state is loaded. Do not silently create or merge a Customer_ID.

### C. `crm_integration.inbound_events` (durable inbox)
Required attributes:
- generated `inbound_event_id`
- `business_id`, `channel`, `channel_account_id`
- `provider_update_id`, `provider_message_id`
- `conversation_id`, `platform_user_id`, optional resolved `customer_id`
- `idempotency_key`, `payload_hash_sha256`
- normalized/minimized `event_payload` (not an unrestricted raw webhook dump)
- `status`: `received`, `processing`, `processed`, `identity_review`, `review_required`, `failed_retryable`, `failed_terminal`, `ignored`
- `received_at`, `provider_timestamp`, `processed_at`
- `attempt_count`, `next_attempt_at`, `lease_owner`, `lease_expires_at`, `last_error_code`

Unique idempotency scope:
(`business_id`, `channel`, `channel_account_id`, `idempotency_key`).

Rules:
- Same scoped key + same trusted payload hash → `duplicate_noop`; preserve original event and never create a second CRM turn.
- Same scoped key + different hash → `review_required`; preserve the original event, do not advance customer state, and add one deduplicated conflict diagnostic.
- Same provider message ID under another update ID must not be blindly deduplicated unless the provider's semantics are confirmed; record both identifiers and use the approved key strategy.
- A hash is computed by the trusted adapter before LLM processing. Never accept a model-authored hash.
- Store only the normalized fields needed for replay. Apply a retention policy to any optional raw-payload reference.

### D. `crm_integration.inbound_conflicts`
Purpose: preserve evidence of changed payload/identity under a previously accepted scoped idempotency key.
Key: unique (`inbound_event_id`, `conflicting_payload_hash_sha256`).
Keep first-seen event immutable. A repeat of the same conflict must not add another duplicate conflict row.

### E. `crm_integration.conversation_leases`
Purpose: one active processing lease per scoped conversation.
Key: (`business_id`, `channel`, `channel_account_id`, `conversation_id`).
Attributes: `lease_owner`, `lease_expires_at`, `lease_generation`, `row_version`, `updated_at`.
Use a monotonically increasing lease generation/fencing value so an expired worker cannot commit after a newer worker acquired the lease. This is separate from CRM `state_version`.

### F. `crm_state.customer_state` and `crm_state.customer_state_events`
Purpose: current customer snapshot plus append-only event/delta journal.
- Snapshot version increments only when an approved state delta is committed.
- Journal event has unique (`customer_id`, `state_version`) and references the inbound event.
- Apply a state update and append its journal record in the same database transaction.
- Do not finalize the physical column map until C01/C02/C04 blockers (duplicate field writers, AD, BD/BE consent semantics and event contract) are resolved.

### G. `crm_integration.outbound_outbox`
Required attributes:
- `outbound_id`, `business_id`, `channel`, `channel_account_id`
- `conversation_id`, `platform_user_id`, optional `customer_id`
- `response_id`, `send_idempotency_key`
- `content_type`, normalized `content_payload`, optional `reply_to_provider_message_id`
- `status`: `pending`, `claimed`, `attempting`, `accepted`, `rejected`, `unknown`, `delivered`, `read`, `cancelled`
- `attempt_count`, `lease_owner`, `lease_expires_at`
- `provider_message_id`, `provider_accepted_at`, `delivered_at`, `read_at`
- `last_error_code`, `created_at`, `updated_at`

Unique key: (`business_id`, `channel`, `channel_account_id`, `send_idempotency_key`).
A response ID or stable send key must be created before provider I/O.

## 4. Transaction and processing boundaries

### Inbound acceptance transaction
1. Validate the normalized envelope and resolve the trusted channel-account configuration.
2. Insert one `inbound_events` row under the scoped unique key.
3. On uniqueness conflict, read the original hash and classify it as same-payload duplicate or changed-payload conflict.
4. Commit the transaction.
5. Only after commit, return HTTP 2xx to Bale.
6. A worker claims the committed `received` row, resolves the approved Customer_ID mapping, and processes the request.
7. Unknown identity moves to `identity_review`; changed payload moves to `review_required`; neither reaches customer-specific state loading.

The current `onReceived` Webhook setting acknowledges before step 2 and therefore is not acceptable for durable acceptance. Change to `responseMode=responseNode` (or a verified last-node response pattern) only when the database acceptance operation is connected and tested. The response node must be downstream of the successful commit; DB errors must return a non-2xx response.

### Conversation processing transaction
- Claim one conversation lease with database row locking/lease generation.
- Process one conversation's inbound events in provider order when order can be established; do not let parallel executions race the same customer state.
- Use separate `conversation_lease_generation` and `customer_state_version`.
- Commit the state snapshot and append-only state delta journal atomically.
- Release/expire the lease in a controlled way; stale workers must fail fencing checks.

### Outbound transaction and provider call
1. Insert a unique outbox command before sending.
2. Claim and mark the row `attempting` before HTTP provider I/O.
3. On confirmed Bale `ok=true`, persist `accepted`, provider message ID and acceptance timestamp.
4. On explicit rejection, persist `rejected` and retry only under a classified, bounded policy.
5. On timeout/connection loss where the provider may have accepted the message, persist `unknown`; **do not automatically send again** unless provider-side reconciliation proves it was not accepted or the provider supports an idempotency key.
6. Persist delivery/read receipts as later state transitions; never infer them from `accepted`.

There is no distributed atomic transaction across PostgreSQL and Bale. This design prevents automatic duplicate sends after ambiguous outcomes; it does not claim impossible exactly-once delivery.

## 5. n8n workflow shape after approval
- Webhook adapter: authenticate/validate provider envelope → normalize → calculate payload hash → one atomic database acceptance operation → respond after commit.
- Recovery/processor workflow: scheduled or queue-triggered worker → atomically claim inbound row/lease → canonical identity lookup → call shared Phase 1 core → state-delta transaction → create outbox command.
- Sender worker: claim outbox → call channel sender adapter → persist provider acceptance/rejection/unknown.
- Reconciliation worker: examine stale processing leases and `unknown` sends; never replay an ambiguous send by default.
- All Postgres calls must use parameterized queries. n8n Postgres `executeQuery` supports query parameters and a transaction batching mode; prefer a single SQL function/statement for each acceptance/claim boundary over loosely coupled multi-node check-then-insert sequences.

## 6. Least privilege
- Existing credential `CRM PostgreSQL - Local` uses bootstrap role `crm_app`; read-only checks showed it has superuser-level attributes. It must never be assigned to normal customer workflows.
- Proposed runtime role: `crm_runtime`, non-superuser, no CREATEDB/CREATEROLE, no schema ownership, no arbitrary DDL, and only the minimum SELECT/EXECUTE/INSERT/UPDATE rights required by approved API functions.
- Proposed migration/owner role is separate from `crm_runtime`; its credential is not used in customer executions.
- Credential creation/configuration and role grants happen only after the schema is approved.
- Never store the Bale bot token in PostgreSQL, GitHub, event payloads, or execution data.

## 7. Public webhook endpoint blocker
- The current URL hostname is Tailscale-style (`*.ts.net`); its public reachability has not been demonstrated. Treat it as private until proven otherwise.
- For a reverse-proxy deployment, current n8n documentation specifies `N8N_WEBHOOK_URL` (replacing deprecated `WEBHOOK_URL` from n8n 2.35), `N8N_PROXY_HOPS=1` for one trusted proxy hop, and forwarding `X-Forwarded-For`, `X-Forwarded-Host`, and `X-Forwarded-Proto` from the last proxy.
- A public HTTPS hostname can be supplied by an already-configured public reverse proxy/tunnel (for example Cloudflare Tunnel or Tailscale Funnel if explicitly configured). Do not add another ingress service or edit Docker Compose until the existing network/domain/tunnel setup is inspected.
- n8n production webhook URLs run when the workflow is published. Do not publish/activate the main workflow to test reachability; use a separate controlled test endpoint or wait until the full acceptance gates are passed.

## 8. Remaining decisions and registered tests
Blocked prerequisites:
1. Verify actual Bale bot account ID (read-only identity call) and replace provisional `bale-primary` with an approved stable account mapping.
2. Approve the trusted mapping source for Business_ID + Channel + Channel_Account_ID + Platform_User_ID → Customer_ID.
3. Resolve physical Customer_State duplicate-column writer precedence, AD meaning, BD/BE consent semantics and canonical event append shape.
4. Approve the exact application schema/DDL and a least-privilege `crm_runtime` role.
5. Approve an isolated synthetic persistence target and rollback/retention policy before any write test.
6. Verify a public HTTPS webhook route and provider-specific Bale webhook authentication/registration semantics.
7. Move the existing bot token out of the literal HTTP URL parameter into an approved secret-backed design before wider release. The current user-authorized draft reuses the existing token, but the parameter is still part of the saved workflow definition; it is not in this document or GitHub secrets.

Use the fixed 45-scenario Phase 1 register only. Do not create new test IDs or rerun green scenarios. D01/D06/D07, E06, F01/F02 and G01–G03 retain their existing register status/dependencies; this design document does not change test status.

## 9. References
- n8n reverse-proxy webhook URL configuration: https://docs.n8n.io/deploy/host-n8n/configure-n8n/basic-configuration/configuration-examples/configure-webhook-urls-with-reverse-proxy/
- n8n Webhook development and production behavior: https://docs.n8n.io/integrations/builtin/core-nodes/n8n-nodes-base.webhook/workflow-development/
- n8n Postgres node, parameterized queries and transactions: https://docs.n8n.io/integrations/builtin/app-nodes/n8n-nodes-base.postgres/
- n8n documentation was checked 2026-11-09. The n8n version in this Docker deployment is 2.45.7.


## Receive-mode correction — 2026-11-10

The earlier webhook-first acceptance sequence is conditional on a verified Bale webhook delivery contract. The official Bale docs currently document `setWebhook(url)` and an HTTPS POST but do not specify failed-POST retry behavior or a request secret/signature parameter. The docs do explicitly describe `getUpdates(offset)` confirmation: updates are confirmed by a later call with offset greater than their `update_id`. See `PHASE1_BALE_PROVIDER_RECEIVE_MODE_DECISION_2026-11-10.md`.

For the first POC, prefer `getUpdates` with a singleton account poller until the webhook retry/authentication contract is proven. The equivalent commit-before-ack rule is journal-commit-before-offset-advance. A separate durable poll offset and poller lease are required. Do not use Migration 003's `last_contiguous_update_id` for this; it advances only after all events in a processing batch have become terminal. Migration 003 remains frozen after its PostgreSQL CI PASS.
