
# Conversation Coordinator PostgreSQL Contract v1 — 2026-11-06

Status: LOGICAL SCHEMA/TRANSACTION CONTRACT REMAINS DESIGN-ONLY. Docker PostgreSQL runtime is now deployed and its n8n credential passed a read-only connection test on 2026-11-08; no application DDL, least-privilege runtime role, or transactional acceptance has been deployed/tested.

Project scope: Phase 1 response coordination for bale_crm 2.
Architecture parent: CONVERSATION_COORDINATOR_SCALING_DESIGN_2026-11-06.md
Test register: T-478 through T-499.

## 1. Database boundary

Use a dedicated application database or a separately owned schema such as crm_runtime on PostgreSQL. Do not write application tables into n8n's internal schema. If the current Docker stack already contains PostgreSQL, inspect version, backup policy, storage volume, max_connections, connection pool and available disk before deciding whether it can host the application schema. Otherwise plan a separate PostgreSQL service/volume.

A dedicated least-privilege database role should own only crm_runtime objects. n8n's internal database user should not automatically receive broad access to customer-message content. The DB connection credential belongs in n8n credentials and must not be placed in workflow JSON, Code nodes, or this repository.

The PostgreSQL application store is mandatory for durable inbox + atomic conversation coordination whether n8n runs in regular Docker mode or Queue Mode. Redis is not the source of truth for messages, batch state or conversation leases.

## 1A. Verified runtime update — 2026-11-08

The previous “inspect current Docker / determine PostgreSQL availability” prerequisite is resolved:
- Self-hosted n8n image: `docker.n8n.io/n8nio/n8n:2.45.7`; existing n8n storage remains on its original named volume.
- Dedicated app database service/container: `crm-postgres`, image `postgres:17-alpine`, observed PostgreSQL server `17.11`.
- Database `crm_state`; bootstrap role `crm_app`; internal port 5432 only (not published on the host).
- Shared Docker network: `automation_project_local_automation_net`.
- Persistent named volume: `automation_project_crm_postgres_data`; the owner chose not to relocate it to a Windows folder.
- n8n credential `CRM PostgreSQL - Local` passed a read-only SELECT via isolated workflow `aZzUXoe9lZBk77sQ`, execution 4664 SUCCESS.
- No application schema, table, function or row has been created. The test proves network/auth/query connectivity only, not D01/D06/D07 transaction semantics.
- Read-only capacity/role inspection execution 4665: `max_connections=100`, `shared_buffers=128MB`, current DB size 7518 kB. Connected `crm_app` reports `rolsuper=true`, `rolcreatedb=true`, `rolcreaterole=true`; it is a bootstrap superuser, not the normal workflow role.

**Privilege warning:** `crm_app` is the initial image bootstrap role created from `POSTGRES_USER`, not the intended least-privilege runtime role. Create a separate schema-owner/migration role and a narrowly privileged workflow runtime role after the schema is finalized. Do not use the bootstrap credential in the main customer workflow.

## 2. Canonical identities

All identifiers must be normalized by a channel-specific adapter before persistence.

- business_id: tenant resolved from trusted channel account/configuration, never from the message body.
- channel: stable normalized channel name, e.g. bale.
- provider_account_id: bot/page/phone/account identity receiving the event; use a stable configured value even when a provider has only one account.
- provider_conversation_id: stable chat/thread key from the provider. For group/topic channels include the topic/thread component where needed. Only fall back to canonical customer_id when the provider has no stable conversation identifier.
- customer_id: canonical participant identity, distinct from conversation_id.
- provider_event_key: stable provider event/update ID where available; otherwise a stable message ID or documented adapter-generated fingerprint. A random per-delivery UUID is not a valid idempotency key.
- provider_message_id: stable provider message ID, retained separately from provider_event_key.
- provider_order_key: provider-native monotonic sequence/order key where available. Never assume timestamps alone are a total order.

Logical uniqueness:
- message idempotency = business_id + channel + provider_account_id + provider_event_key.
- conversation uniqueness = business_id + channel + provider_account_id + provider_conversation_id.
- customer key = business_id + channel + canonical customer_id.
- batch identity = conversation_id + first_received_sequence + last_received_sequence.

If the adapter cannot produce a stable provider event/message identity, the event must be marked for reconciliation or explicitly use a deterministic documented fingerprint. Do not silently accept an unstable key and claim exactly-once processing.

## 3. Application tables

The following is the logical contract. Final SQL types and indexes must be reconciled with the actual PostgreSQL version and host settings during T-478.

### crm_runtime.conversation_state

One row per conversation.

Required columns:
- conversation_id: BIGINT identity primary key.
- business_id, channel, provider_account_id, provider_conversation_id: NOT NULL.
- customer_id: canonical participant identifier; nullable only when provider does not expose it.
- last_received_sequence BIGINT NOT NULL DEFAULT 0.
- last_processed_sequence BIGINT NOT NULL DEFAULT 0.
- pending_count INTEGER NOT NULL DEFAULT 0.
- first_pending_at, last_pending_at, next_run_at: TIMESTAMPTZ.
- active_batch_id: BIGINT nullable.
- lease_owner: TEXT nullable.
- lease_generation BIGINT NOT NULL DEFAULT 0 (monotonically incremented fencing value).
- lease_expires_at, lease_heartbeat_at: TIMESTAMPTZ.
- row_version BIGINT NOT NULL DEFAULT 0.
- created_at, updated_at: TIMESTAMPTZ NOT NULL.

Constraint:
UNIQUE (business_id, channel, provider_account_id, provider_conversation_id).

### crm_runtime.inbound_messages

One durable row per accepted provider event/message.

Required columns:
- inbound_message_id BIGINT identity primary key.
- conversation_id BIGINT NOT NULL REFERENCES crm_runtime.conversation_state.
- business_id, channel, provider_account_id, provider_event_key: NOT NULL.
- provider_message_id, provider_order_key, provider_event_at: nullable provider evidence.
- received_at TIMESTAMPTZ NOT NULL.
- received_sequence BIGINT NOT NULL, assigned by locking the conversation_state row.
- customer_id, normalized_message, payload_reference: fields required by the response adapter.
- event_type: normalized provider event category.
- event_status: received, pending, batched, processing, processed, retry_pending, dead_letter.
- batch_id BIGINT nullable.
- attempt_count INTEGER NOT NULL DEFAULT 0.
- last_error_code, last_error_at: nullable.
- expires_at / retention metadata as required by the project's privacy policy.

Constraint:
UNIQUE (business_id, channel, provider_account_id, provider_event_key).

Do not persist authentication headers, provider tokens, raw secrets or unrelated provider metadata. Prefer normalized message content plus a minimal payload reference. Set and enforce a retention policy for message content and execution logs.

### crm_runtime.response_batches

One immutable record per frozen sequence range.

Required columns:
- batch_id BIGINT identity primary key.
- conversation_id BIGINT NOT NULL REFERENCES crm_runtime.conversation_state.
- first_received_sequence, last_received_sequence, watermark_sequence BIGINT NOT NULL.
- batch_status: claimed, processing, completed, retry_pending, dead_letter.
- lease_generation BIGINT NOT NULL.
- claimed_by TEXT NOT NULL.
- attempt_count INTEGER NOT NULL DEFAULT 0.
- claimed_at, started_at, completed_at, next_attempt_at: TIMESTAMPTZ.
- error_code, error_detail: nullable.
- created_at TIMESTAMPTZ NOT NULL.

Constraint:
UNIQUE (conversation_id, first_received_sequence, last_received_sequence).

The sequence range and watermark never change after the batch is claimed.

### crm_runtime.response_results

One result per immutable batch, before any provider sender is connected.

Required columns:
- response_result_id BIGINT identity primary key.
- batch_id BIGINT NOT NULL UNIQUE REFERENCES crm_runtime.response_batches.
- response_text TEXT NOT NULL.
- evidence_manifest JSONB NOT NULL.
- response_status: ready_for_downstream, review_required, rejected, superseded.
- model_usage JSONB nullable (role, model, safe credential label, prompt/completion/total tokens, latency and retry counts only).
- created_at, validated_at: TIMESTAMPTZ.

This table is deliberately not a sender queue. Real sending remains outside the present no-live-send scope.

### crm_runtime.coordinator_events (optional but recommended)

An operational append-only event log for claim, heartbeat, retry, reclaim, completion, dead-letter and manual reconciliation. It must contain IDs, timestamps, status transitions and safe error codes, not raw customer messages or secrets.

## 3A. Customer-state and event persistence boundary

The conversation coordinator tables above do not, by themselves, complete Phase 1 CRM persistence. They manage inbound queueing, conversation sequence watermarks, batch leases and response results. The Phase 1 extractor/merge path also needs a separate canonical customer-state projection with `state_version` and an append-only customer-state event/delta journal.

Do not interpret `conversation_state.row_version` or `lease_generation` as the customer CRM `State_Version`. Distinct logical records and one atomic customer-state commit/replay operation are required. The identity scope, canonical Customer_ID binding, duplicate-column write map, BD/BE semantics and event append contract remain unresolved, so final DDL must not be generated from coordinator tables alone.

See the companion design checkpoint [PHASE1_POSTGRES_PERSISTENCE_BOUNDARY_ALIGNMENT_2026-11-08.md](PHASE1_POSTGRES_PERSISTENCE_BOUNDARY_ALIGNMENT_2026-11-08.md) for the four-layer boundary, payload-hash replay rules, customer-state commit contract and remaining approval gates. This is a design note only; no DDL has been applied.

## 4. Required indexes

- inbound_messages (conversation_id, event_status, received_sequence).
- inbound_messages (batch_id).
- inbound_messages (business_id, channel, provider_account_id, provider_event_key) UNIQUE.
- conversation_state (next_run_at) WHERE pending_count > 0.
- conversation_state (lease_expires_at) WHERE active_batch_id IS NOT NULL.
- response_batches (batch_status, next_attempt_at).
- response_batches (conversation_id, first_received_sequence, last_received_sequence) UNIQUE.
- response_results (batch_id) UNIQUE.

Index design should be verified using EXPLAIN ANALYZE against synthetic data at the T-497 load range.

## 5. Atomic operations — implement as database functions or one atomic SQL statement

Do not spread BEGIN and COMMIT across multiple n8n Postgres nodes; node calls may use different pooled connections. Expose each atomic transition as a PostgreSQL function or one statement, and call it as one database operation.

### 5.1 Receive event

Within one database transaction/function:
1. Validate trusted business_id, channel, provider_account_id, provider_event_key and provider_conversation_id.
2. Ensure conversation_state exists, using the composite conversation uniqueness constraint.
3. Lock the conversation row FOR UPDATE.
4. Attempt to insert inbound_messages with the unique provider-event key.
5. On conflict, return duplicate=true and the existing message reference. Do not increment pending_count or schedule another batch.
6. On a new event, atomically increment last_received_sequence and assign it to the event row. The sequence is monotonic; gaps are acceptable, duplicates are not.
7. Increment pending_count. If this is the first pending event, set first_pending_at. Set last_pending_at and next_run_at to the earlier of (received_at + quiet_window) and (first_pending_at + max_wait).
8. Commit. Only after commit may the webhook acknowledge durable receipt to the provider.

The implementation must handle concurrent deliveries of the same provider event that race across transactions. The unique constraint is the final deduplication authority.

### 5.2 Claim due conversation and freeze batch

Within one transaction/function:
1. Select one due conversation with pending_count > 0, next_run_at <= now(), and no unexpired lease.
2. Use SELECT ... FOR UPDATE SKIP LOCKED so another dispatcher skips rows already claimed by a peer.
3. If an active batch exists with an expired lease, reclaim that same batch and its frozen watermark; do not create a second batch for the same events.
4. Otherwise find the maximum pending received_sequence, freeze it as watermark_sequence, select all pending events through that watermark, assign them one batch_id and immutable sequence range.
5. Increment lease_generation, set lease_owner, lease heartbeat and lease expiry, and set active_batch_id.
6. Update message statuses and pending_count in the same transaction. Events received after commit get a higher sequence and remain pending for the next batch.
7. Commit and return batch_id, lease_generation, watermark and event IDs.

The dispatcher must use a bounded claim batch size. It should not start an unbounded number of Worker executions in a single poll.

### 5.3 Lease heartbeat

A worker periodically renews only the lease it owns:
UPDATE conversation_state
SET lease_heartbeat_at = now(),
    lease_expires_at = now() + configured_lease_interval
WHERE conversation_id = :conversation_id
  AND active_batch_id = :batch_id
  AND lease_owner = :worker_id
  AND lease_generation = :lease_generation
  AND lease_expires_at > now();

If exactly one row is not updated, the worker has lost its lease and must stop. It may not commit a response result.

### 5.4 Complete batch

Within one transaction/function:
1. Lock conversation_state and response_batches.
2. Verify active_batch_id, lease_owner, lease_generation and unexpired lease.
3. Insert exactly one response_results row using UNIQUE(batch_id).
4. Mark batch completed and its inbound messages processed.
5. Advance last_processed_sequence to the completed watermark.
6. Release the lease and clear active_batch_id.
7. If pending_count > 0, retain/schedule next_run_at for the next batch; otherwise clear pending timing.
8. Commit.

A stale worker that returns after lease expiry or reclaim must fail the lease check and cannot create/overwrite the result.

### 5.5 Failure, retry and dead-letter

- Transient provider/network errors: bounded exponential backoff with jitter; preserve the same batch_id and watermark.
- Required retrieval failure: response_status must be review_required/rejected according to the existing response gate; never equate retrieval failure with no match.
- A failed batch remains visible as retry_pending or dead_letter with a reason.
- Reclaim of an expired worker lease increments lease_generation. The former owner is fenced out.
- After a configured maximum number of attempts, require manual review. Never silently delete accepted events.
- Retry must be idempotent by batch_id and must not create a second response result.

## 6. Debounce and message batching

Candidate simulation values:
- quiet_window = 1.5 seconds.
- max_wait = 4 seconds from the first unbatched event.

These are not production constants until tested on the real channel adapter. T-482/T-483 must compare 0.5, 1.0, 1.5 and 2.0 seconds, with a bounded max_wait, and measure how often the four-message example groups naturally.

A batch is frozen by sequence watermark, not by the clock alone. Continuous message arrival must not starve a conversation. A message after the watermark belongs to the next batch even if the current worker is still generating a response.

The worker must receive a structured message array with per-message provider ID, received sequence, provider order evidence, event time, text and batch relationship. Do not simply concatenate all text into one untraceable string.

## 7. Google Sheets and Qdrant boundaries

Google Sheets remains a business/customer source, not an Inbox, scheduler, distributed lock or transaction manager. Cache Business_Config by Business_ID + Config_Version/Updated_At. Read Customer_State once at the start of a frozen conversation batch. Any future write service is separate from this Phase 1 inbox.

Qdrant remains a read/index service. Before more than one Business_ID shares a collection, Qdrant points must include Business_ID in payload, point IDs must be namespaced or collections separated, and every search/upsert must enforce the tenant filter. CRM Lookup must apply Business_ID + Customer_ID when a workbook contains more than one business.

## 8. n8n topology decision

### Initial operation
- One inbound n8n main process.
- One dispatcher workflow/process with bounded polling.
- One shared Response Core execution.
- Initially one response Worker execution at a time per conversation; distinct conversations can execute concurrently up to the measured global cap.
- Regular Docker mode is acceptable if production-trigger concurrency, resource use, recovery and throughput tests meet the target.

### Conditional horizontal scaling
Queue Mode is used only if single-main regular mode is insufficient or if worker isolation is needed:
- one main/webhook process;
- Redis as n8n's job broker;
- a shared persistent database (PostgreSQL; not SQLite);
- one worker initially, then measured replicas;
- same n8n image version and N8N_ENCRYPTION_KEY across all instances;
- binary storage mode must be compatible with Queue Mode; filesystem mode is not supported, use compatible shared storage such as S3 where required.

Queue Mode does not replace the application inbox, batch watermark, idempotency or fencing lease.

Do not enable multi-main as part of the first rollout.

## 9. Preconditions still missing

- Actual Bale inbound workflow ID and exact provider payload fields.
- Exact provider account/bot identity field.
- Exact provider conversation ID and thread/topic semantics.
- Provider message/event idempotency field and ordering key.
- Sanitized Docker Compose, image tag and n8n version.
- Current n8n database engine/version and whether PostgreSQL is available.
- Redis service/version and whether current binary mode uses memory, filesystem or external storage.
- CPU/RAM, disk and Postgres connection pool limits.
- Confirmation whether the active aliagha workflow is related to Bale CRM. Do not infer this from its name.

The n8n MCP read calls for active workflow details timed out during the 2026-11-06 continuation. This is a tooling read failure, not evidence that the workflow is absent.

## 9A. Updated prerequisite status — 2026-11-08

Resolved: Docker Compose file/runtime inspection, n8n image tag, PostgreSQL runtime availability/version, named-volume persistence, Docker network reachability, and saved n8n PostgreSQL credential connectivity.

Still unresolved:
- Actual live Bale caller/source for `bale_crm 2` and exact provider payload fields.
- Trusted provider account identity, conversation/thread/topic key, event/message idempotency key, ordering key, and canonical Customer_ID/Identity_Map binding.
- n8n/PostgreSQL capacity settings and resource budgets (connection pool, max_connections, CPU/RAM/disk) have not yet been measured.
- Application DDL/functions, least-privilege runtime role, migration/rollback, and D01/D06/D07 tests have not yet been implemented.
- No synthetic persistence write has been performed. G01–G03 still require an approved isolated target and explicit write authorization.

Read-only graph check: main `bale_crm 2` (70 nodes, version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`) accepts a passthrough Execute Workflow envelope, still hardcodes Business_ID `A001`, and loads Customer_State by `User_ID` with first-match behavior. Active `aliagha` has Bale Webhook nodes but no Execute Workflow reference to `bale_crm 2`; no link between the two is established. Do not infer that `aliagha` is the production caller.

## 10. Acceptance gates

- SQL migration can be applied and rolled back in an isolated database.
- Two concurrent duplicate receives produce exactly one inbound row and one sequence assignment.
- Concurrent unique receives to one conversation produce unique, monotonic sequences.
- Concurrent claims by two dispatchers return at most one active lease for a conversation.
- Different conversations can be claimed concurrently.
- Expired lease reclaim increments generation and rejects the previous worker.
- A late event beyond the batch watermark appears only in the next batch.
- Worker crash leaves batch recoverable; no event disappears.
- Unique(batch_id) enforces at most one response result.
- Load ramp and 30/60-minute restart tests pass at the selected operating concurrency.

No production schema, Docker service, n8n workflow or customer record was changed while preparing this contract.
