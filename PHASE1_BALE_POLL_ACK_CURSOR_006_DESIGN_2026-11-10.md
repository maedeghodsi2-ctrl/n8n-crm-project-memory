# Phase 1 — Bale Poll Acknowledgement Cursor and Singleton Poller Design

**Date:** 2026-11-10  
**Status:** Architecture design only. No DDL, n8n workflow, credential or Bale API call was created/changed.  
**Migration number:** **006 is provisional only**. Migration 005 remains reserved for owner-approved retention policy/purge and is not yet authored. Do not apply or freeze 006 until the migration sequence is explicitly approved.

## 1. Why a second cursor is mandatory

The provider transport journal in Migration 003 and Bale's polling acknowledgement are two different watermarks:

- `provider_update_cursors.last_contiguous_update_id` advances after every ID in a frozen provider-processing batch is terminally `dispatched` or `ignored`. It represents CRM processing completion.
- The proposed `provider_poll_cursors.acknowledged_update_id` advances after the complete contiguous prefix of a fetched Bale page has a durable journal row in `provider_update_journal`. It represents safe provider acknowledgement.

The poll acknowledgement cursor is allowed to be ahead of Migration 003's processing cursor. It must never be behind an Update ID that Bale has already been told to forget. **Never reuse or alter Migration 003's processing cursor as the polling offset.**

The next Bale request uses `offset = acknowledged_update_id + 1`. The owner-approved `baseline_update_id` must match Migration 003's existing baseline for the same account. A genuinely new stream uses baseline `-1`; never auto-anchor to the first event observed.

## 2. Proposed account-scoped state

### 2.1 `crm_runtime.provider_poll_cursors` (proposed)

Primary key and account foreign key: `(business_id, channel, channel_account_id)` → `crm_control.channel_accounts`.

Proposed fields:

| Field | Purpose |
|---|---|
| `baseline_update_id numeric(20,0)` | Explicit owner-approved poll epoch baseline; must equal Migration 003's baseline |
| `acknowledged_update_id numeric(20,0)` | Highest provider Update ID confirmed safe to acknowledge |
| `poll_status` | `ready`, `gap_hold`, `review_hold`, `disabled` |
| `lease_owner` | One poller execution identity |
| `lease_expires_at`, `lease_heartbeat_at` | Bounded singleton lease |
| `lease_generation bigint` | Monotonic fencing generation |
| `last_poll_started_at`, `last_page_received_at`, `last_ack_at` | Operational observability |
| `last_page_first_update_id`, `last_page_last_update_id`, `last_page_count` | Last successfully examined page boundary |
| `row_version`, timestamps | CAS/audit metadata |

Constraints:
- `acknowledged_update_id >= baseline_update_id`.
- Lease owner, expiry and heartbeat are either all present or all absent.
- `lease_generation` and `row_version` are monotonic and never reset.
- One poll cursor exists per trusted provider account, not per chat/customer.
- This lease is independent of Migration 003's provider-processing batch lease and Migration 001/002 conversation leases.

### 2.2 `crm_runtime.provider_poll_operations` (proposed audit)

An append-only operator/transition ledger for initialization, explicit gap adjudication, pause/resume/disable, and any administrative baseline change. Store account scope, operation type, from/to Update IDs, authenticated database actor, explicit reason, approval reference, idempotency key and timestamp. No token, raw authorization header or credential material.

## 3. Proposed atomic API boundary

Names/signatures below are design placeholders, not SQL promises.

| API | Role | Responsibility |
|---|---|---|
| `initialize_provider_poll_cursor` | `crm_migrator` | Create the cursor from an explicit baseline; verify the same account exists, is verified, and the Migration 003 baseline matches exactly |
| `claim_provider_poll_lease` | `crm_runtime` | Atomically acquire/renew the singleton account lease; increment generation; return `acknowledged_update_id` and computed `next_offset` |
| `heartbeat_provider_poll_lease` | `crm_runtime` | Extend only the exact owner + generation lease |
| `advance_provider_poll_ack` | `crm_runtime` | Verify the exact owner + generation, verify the entire requested contiguous ID range is already journaled and conflict-free, then atomically advance the acknowledgement watermark |
| `release_provider_poll_lease` | `crm_runtime` | Release only the exact owner + generation lease |
| `resolve_provider_poll_gap` | `crm_migrator` | Explicit audited adjudication of a missing range, only after provider evidence and coordinated Migration 003 cursor disposition |

Every mutating API must reject NULL required inputs before mutation, use fixed `search_path`, be idempotent where replay is possible, and fence stale owners by generation. Runtime must receive EXECUTE only; no direct table DML/DDL.

## 4. Poll page state machine

1. **Acquire.** A scheduled poller claims the one account lease. If another unexpired owner holds it, return `poller_busy`; do not start another Bale request.
2. **Read offset.** Use only `acknowledged_update_id + 1` returned under that lease generation. Never use a negative offset.
3. **Fetch one bounded page.** Call `getUpdates` using the approved managed secret and a configured `limit` in 1–100. Keep the long-poll timeout shorter than the lease lifetime by an explicit safety margin; otherwise heartbeat/renewal must be designed and tested so two long polls cannot overlap.
4. **Normalize all updates.** Preserve exact `update_id` as decimal text and validated `numeric(20,0)`; keep `chat.id` separate from optional `from.id`; compute deterministic canonical JSON and SHA-256. Known unsupported event types are still journaled. Unknown well-formed event shapes are journaled for review, not silently discarded.
5. **Journal each item.** Call existing `record_provider_update` for every Update. Each call commits its own transaction. Acceptable per-item durable outcomes are `accepted_new` and exact `duplicate_noop`. A malformed ID, SQL/connection error, uncertain commit, changed-payload `review_required` conflict, or account/cursor hold stops the page and must not advance the poll offset.
6. **Advance only a contiguous prefix.** The atomic advance API verifies every numeric ID from the current acknowledged watermark + 1 through the proposed high watermark has a durable journal row, and no ID in that range has a payload conflict. A page containing a gap must not be acknowledged beyond the last fully contiguous ID. On a gap, set `gap_hold`; never jump the offset automatically.
7. **Release.** Release the exact lease generation after the page is safely committed/acknowledged or after a recoverable error. If the process crashes, the lease expires; the next poller starts from the unchanged durable offset and exact journal replays return `duplicate_noop`.

An empty page does not advance the offset. It updates poll telemetry and releases/renews the lease. If a conflict or gap is found, stop polling for that account until the audited review path resolves it; do not spin on the same provider page.

## 5. Crash and replay guarantees

| Failure point | Durable state | Recovery |
|---|---|---|
| Before provider request | No change | Lease expires/releases; next poller reuses same offset |
| During request / response lost | No page acknowledged | Retry same offset; provider may replay |
| After some page items are journaled, before all items | Partial journal rows, old ack offset | Retry same offset; rows replay as exact `duplicate_noop`; journal remaining rows |
| After all items journaled, before ack transaction | Full journal page, old ack offset | Retry same offset; all are exact duplicates; then advance once |
| Ack commit outcome uncertain | Database is source of truth | Re-read cursor under a fresh lease; never infer success from n8n node timeout |
| After ack committed, before next request | Full page journaled and ack watermark advanced | Next owner requests offset = ack + 1 |
| Changed payload under existing Update ID | Original journal plus immutable conflict evidence; processing account is held | Keep poll ack held at/before conflict until audited resolution; never overwrite original payload |
| Numeric gap | Later IDs may be journaled but ack cannot cross missing ID | Set `gap_hold`; obtain provider evidence and explicitly adjudicate with an audited operation |

A page-level manifest table is not currently required for the first design: the cursor's exact previous ack plus the unique account-scoped journal keys and a bounded contiguous-range check can reconstruct whether the page prefix is durable. Revisit a manifest only if the real provider response proves pages can be non-repeatable or not reconstructible.

## 6. Ordering and lock protocol

- Poll cursor/lease row serializes poller ownership and ack advancement.
- Each `record_provider_update` call continues to use Migration 003's provider processing cursor/journal semantics. Do not hold a poll-cursor row lock across a network request.
- Do not acquire the Migration 003 provider processing cursor lock and then later request the poll cursor row in a different code path. Define and test a single order for any transaction that must touch both.
- The poller never calls CRM LLM/Sheet/customer-state logic. It only transports the provider page durably into the journal.
- A separate ordered worker continues to use Migration 003 to claim and dispatch provider updates, then M001/002/004 for the CRM inbox and shared response pipeline.

## 7. Mode and account safety

- Polling and webhook are mutually exclusive for one actual Bale bot account. Before polling, owner-controlled `getWebhookInfo` evidence is required; do not call `deleteWebhook` or change provider state automatically.
- The real Bale Bot API ID from owner-approved `getMe` evidence must match `crm_control.channel_accounts.provider_account_id`. Internal key `bale-primary` belongs in `channel_account_id`; Business_ID `A001` must come from trusted server-side account configuration, never an untrusted body field.
- Token material stays in an approved managed secret path and out of workflow-visible URLs, execution data, logs and GitHub.
- Poller alerts should fire before Bale's documented update-retention window/backlog bound is approached. Monitor oldest unacknowledged update age, highest seen ID, poll cursor gap/review status, lease expiry/reclaims, duplicate replay counts, page size and ack lag.
- No real poll, webhook or message send/receive is permitted until the owner gates are cleared.

## 8. Migration sequence decision required before DDL

Migration 003 and 004 are frozen and CI-green. Migration 005 is reserved for retention policy/purge and remains blocked until the owner approves per-class durations, audit retention, legal holds, conflict disposition and identifier-erasure rules.

Therefore this document treats **Migration 006 as a provisional slot only** for poll acknowledgement state/API. The project must explicitly choose one of these sequence policies before implementation:
1. Keep 005 as retention and implement/apply it first, then 006 polling; or
2. Formally reschedule retention and poll-ack migration numbers together, updating the finite migration manifest and checkpoint before any DDL.

Do not silently use 005 for polling, renumber a frozen migration, or write a migration file until that decision is recorded. The current design can be reviewed without touching the DB or n8n.

## 9. Acceptance boundary (existing test IDs only)

Implementation rehearsal cases, mapped to existing Phase 1 persistence/ingress gates, should cover:
- first poll baseline and `offset=baseline+1`;
- single-winner poller lease, heartbeat, expiry and stale generation fencing;
- empty page;
- page with 1 and 100 updates;
- partial page journal failure followed by exact replay;
- crash after full journaling but before ack;
- ack transaction timeout and read-after-timeout recovery;
- duplicate Update ID exact replay and changed payload conflict;
- numeric gaps and audited poll gap resolution;
- unsupported known Update type journal-before-ack and unknown event review;
- polling/webhook mode mutual exclusion;
- two independent pollers racing for one bot/account.

Do not create new acceptance IDs or change the fixed 45-scenario register. All tests must use synthetic IDs on an isolated PostgreSQL 17 target; no live Bale bot call.

## 10. Current state

This is a design document only. Migration 006 does not exist. Migration 003/004, `bale_crm 2`, credentials, channel-account rows, `crm_state`, Sheets, Qdrant and provider configuration were not changed by this design. Owner-local Docker rehearsal, real bot/account verification, token rotation, receive-mode approval and Migration 005 policy approval remain release gates.
