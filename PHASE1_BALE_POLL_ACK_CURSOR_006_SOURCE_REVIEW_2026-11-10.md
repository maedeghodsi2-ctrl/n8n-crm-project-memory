# Phase 1 — Provisional Bale Poll Cursor 006 Design Review

**Date:** 2026-11-10  
**Status:** Design review completed with required corrections recorded. Migration 006 remains provisional; no DDL, n8n workflow, credential or provider API call was created/changed.  
**Reviewed documents:** `PHASE1_BALE_POLL_ACK_CURSOR_006_DESIGN_2026-11-10.md`, `PHASE1_BALE_PROVIDER_RECEIVE_MODE_DECISION_2026-11-10.md`, Migration 003 API/schema and current aggregate CI evidence.

## Executive result

The proposed separation between provider receive acknowledgement and CRM processing completion is correct and necessary. Migration 003's `last_contiguous_update_id` cannot be reused as the Bale getUpdates offset. The design now makes this distinction explicit and closes three important ambiguities before DDL:

1. The durable local watermark means **safe to acknowledge on the next request**, not that Bale has already confirmed the updates.
2. A payload conflict whose original journal row and immutable conflict record have committed is durable enough to be acknowledged by the poller. Migration 003 remains in `review_hold`; the poller does not convert the conflict into an approved CRM event.
3. A missing numeric Update ID affects both the poller's safe-to-ack watermark and Migration 003's processing cursor. A gap skip must be one audited transaction across both cursors, not a poll-only or processing-only action.

The design was amended in `PHASE1_BALE_POLL_ACK_CURSOR_006_DESIGN_2026-11-10.md` with a source-review addendum. No Migration 006 file exists and no implementation is authorized yet.

## Findings and required behavior

### 1. Cursor naming and acknowledgement semantics

The former name `acknowledged_update_id` was ambiguous because the database advances its local value after journaling a page, but Bale only confirms those IDs when it receives the **next** getUpdates request with a higher offset.

The design now uses `safe_ack_update_id`: the highest contiguous Update ID with durable journal/conflict evidence, safe to confirm by the next request. If that request times out or the response is lost, the poller repeats the same offset. It never assumes a provider acknowledgement based only on a local timeout or node success state.

### 2. Conflict persistence is different from processing approval

Migration 003's `record_provider_update` records the original payload plus a separate immutable `provider_update_conflicts` row and returns `review_required`. Once both records commit, the event is durably represented. The poller may confirm it and continue receiving later IDs; Migration 003's processing cursor stays held until an operator resolves the conflict. This avoids repeatedly receiving the same conflicting update and pinning the provider receive queue.

A conflict is not safe to acknowledge if the database result is uncertain or its conflict evidence row cannot be verified. It is never safe to dispatch a review-held event as if it had been approved.

### 3. Gap resolution must coordinate both cursors

Migration 003 has an audited `advance_gap` action that moves the processing-completion cursor only when the cursor is in `gap_hold`, no active batch remains, and all known journal rows in the skipped range are terminal. A new poll-only gap advancement would let Bale forget an Update ID while the processing worker remained blocked at it.

Migration 006 therefore needs a single migrator-only wrapper (provisionally `resolve_provider_ingress_gap`) which, in one transaction:
- checks the verified account and exact poll/M003 gap state;
- locks both cursor rows in a documented order;
- requires evidence, reason and approval;
- requires every known journal row in the proposed range to be terminal;
- invokes the existing M003 gap-advance logic inside the same transaction;
- advances the poll safe-ack watermark to the same boundary and writes the poll audit row;
- commits both changes or neither.

The migration design must also prevent an operator from bypassing this coordination by directly invoking M003's existing `advance_gap` action after polling is enabled. The M003 migration itself remains frozen; any permission/wrapper adjustment belongs in the new additive migration and must preserve other M003 review actions.

### 4. Bootstrap and webhook-to-polling cutover

A new, never-consumed provider stream may start at baseline `-1` and offset `0`. An existing bot or webhook-to-polling transition must not silently assume `-1` and must not automatically choose the first event seen as the baseline.

The owner must approve a cutover boundary using existing M003 journal/cursor evidence and the prior receive mode. The reviewed Bale documentation describes `getWebhookInfo` as returning the current webhook URL; it does not document a pending-update count or an acknowledged Update ID. It cannot independently reconstruct the next polling offset.

A diagnostic getUpdates call without an offset does not itself acknowledge its returned page; acknowledgement occurs only after a later request uses an offset greater than an Update ID. If the owner approves using the first still-unconfirmed Update ID as a transition boundary, both M003 and poll cursors must be initialized to the same explicit baseline before the page is journaled or processed. If the provider returns no pending page or the previous acknowledgement state cannot be established, stop and require an owner-selected baseline. An initialized M003 cursor cannot be silently rebased.

### 5. Page ordering and stale poller fencing

The adapter must preserve exact decimal Update ID text, validate its numeric value, and calculate the contiguous prefix after sorting numerically; it must not use array position as ordering evidence.

A stale poller may finish writing an already-fetched page after losing its lease. These writes are acceptable only because M003 journal insertion is account-scoped and idempotent. The stale generation must never advance `safe_ack_update_id`. The next owner re-fetches at the unchanged offset and receives exact duplicates as `duplicate_noop`. One bounded provider page per lease generation; no second fetch after lease loss.

## Official Bale documentation facts rechecked

Reviewed official reference: [Bale Bot API](https://docs.bale.ai/).

- Receive modes are getUpdates and webhook; the docs describe them as separate methods.
- An update is confirmed when a later getUpdates call uses an offset greater than its update_id; getUpdates returns updates from the requested offset.
- Polling limit is 1–100; a negative offset forgets earlier updates and is prohibited for CRM use.
- Update IDs start from zero and increase sequentially; the docs note their use for duplicate detection and recovering correct order when delivery is out of order.
- The published page says the latest 2000 updates are retained for 24 hours.
- The reviewed WebhookInfo schema documents the URL field and does not provide a pending-update count or a next acknowledged Update ID.

No provider request was made. These facts are from the published documentation reviewed on 2026-11-10; they do not establish webhook retry behavior or webhook authentication support.

## Additional rehearsal requirements before Migration 006 freeze

Add synthetic cases for:
- durable review_required conflict (conflict row present) advances poll safe-ack while M003 remains review_hold;
- uncertain/missing conflict evidence blocks poll safe-ack;
- out-of-order page returns advance only the sorted contiguous prefix;
- stale poll generation can write idempotent journal duplicates but cannot advance the cursor;
- combined poll/M003 gap resolution commits both or neither;
- new-stream baseline -1 and owner-approved existing-stream cutover baseline;
- getUpdates request timeout after sending offset; retry the same offset and re-read the database cursor;
- a poll lease expiring during a long poll; the stale owner performs no further provider request and cannot ack.

These are implementation-rehearsal cases, not new acceptance IDs. The 45-scenario acceptance register remains frozen.

## Current decision and gates

- Keep Migration 003 and Migration 004 frozen and CI-green.
- Keep Migration 006 provisional only; no SQL migration, sandbox apply or n8n poller implementation yet.
- Owner must explicitly approve whether Migration 005 remains retention and Migration 006 is polling, or formally reschedule both before DDL.
- Owner must verify the actual Bale bot/account ID and canonical `A001 / bale-primary` channel-account row, approve receive-mode cutover and credential rotation, and choose the baseline.
- Retention durations, legal holds, audit retention, conflict disposition and identifier-erasure rules remain owner-approved prerequisites for Migration 005.

No database, n8n, credential, Sheets, Qdrant, webhook or live provider state was changed during this review. Main `bale_crm 2` remains inactive/unpublished.


## Migration 003 classification path cross-check — 2026-11-10

A targeted read of Migration 003 confirmed that the existing finalize_provider_update API already accepts terminal outcomes dispatched, ignored and review_required. Therefore the future ordered worker can explicitly finalize known unsupported event types as ignored and unknown-but-well-formed event shapes as review_required without direct table DML or a new classification API. claim_provider_update_batch returns review_hold once this occurs, while record_provider_update continues to accept/journal new account-scoped Update IDs unless the cursor is disabled. The poll safe-ack validator must distinguish review_required caused by provider_update_id_payload_conflict (requires a matching provider_update_conflicts row) from review_required caused by worker classification (the canonical journal payload itself is durable). Both keep M003 processing held; neither is silently dispatched.



## Protected poll failures, stale-owner fencing and M003 permission boundary — 2026-11-10

The poll design now specifies a payload-free `provider_poll_failures` ledger for failures that occur before an Update ID can be journaled. It records account scope, lease generation, request offset, exact-response page hash, item ordinal, allowlisted failure stage/code, an optional hash of the malformed token, bounded sanitized detail and occurrence timestamps/count. It never stores raw response JSON, message text, URL, headers or token. Failure rows are replay-keyed by account + lease generation + offset + page hash + item ordinal + stage.

For a new failure key, `record_provider_poll_failure` requires the exact unexpired lease owner/generation and request offset = safe_ack_update_id + 1. In one transaction it writes/increments the failure, sets poll_status=review_hold, clears lease fields and increments the cursor generation. This immediately fences the failing execution from later provider requests or safe-ack. If the DB commit outcome is uncertain, a retry of the exact same failure call checks the existing replay key before lease validation and returns duplicate_noop; it cannot create a second failure row or advance the cursor. A later attempt in a new lease generation has a distinct failure key.

The only initial operator disposition is migrator-only `resolve_provider_poll_failure(..., 'retry_same_offset', ...)`. It requires no active poll lease, exact failure row, request_offset = safe_ack_update_id + 1, a reason and approval/evidence reference. It clears the cursor hold only when no unresolved failure remains at that offset; it leaves safe_ack_update_id unchanged. This authorizes retry of the same page after a parser/adapter correction, not an ID skip. An actual numeric skip requires exact provider evidence and the combined M003+poll ingress-gap operation.

A final permission-boundary review found that Migration 003 currently grants `crm_migrator` EXECUTE on `resolve_provider_update_hold`, which includes the `advance_gap` action. Migration 006 must revoke that direct grant and expose only two controlled operator paths: (1) a new `resolve_provider_poll_review_event` wrapper for the existing M003 `ignore_review_event` / `accept_original_conflict` actions; and (2) `resolve_provider_ingress_gap`, the only allowed path for `advance_gap`. The combined resolver locks account → poll cursor → M003 processing cursor, verifies both gap states/no active leases/batches/all known rows terminal, invokes the original M003 gap action inside the same transaction, advances the poll safe-ack to the same boundary, writes the poll operation audit, and commits or rolls back both cursors together. No runtime role receives operator or gap-resolution EXECUTE.

These are design amendments only. Migration 006 is not authored, no grants were changed, and no provider API or local database was touched. The explicit M005 retention / M006 polling order and existing-bot cutover baseline remain owner decisions.


## Owner retention-policy dependency — 2026-11-10

The companion `PHASE1_M005_RETENTION_OWNER_DECISION_MATRIX_2026-11-10.md` now enumerates the content and audit classes that Migration 005 must govern, including the proposed M006 `provider_poll_failures` and `provider_poll_operations`. It deliberately supplies no duration values. M005 remains blocked until the owner approves duration, clock-start, post-expiry action, legal hold and external-copy controls for every class.

The separate receive-only workflow topology is documented in `PHASE1_BALE_POLL_ADAPTER_N8N_WORKFLOW_DESIGN_2026-11-10.md`; no n8n workflow has been created.


## Installed n8n HTTP node and token path boundary — 2026-11-10

A read-only node schema check on the linked n8n instance shows HTTP Request v4.5 supports text response format, full response status/headers and neverError routing. Code v2 is an import-free sandbox with no network. The HTTP Request credential schema has header/query/body custom auth but no dedicated URL-path secret field. A separate design now specifies the preferred private Docker token-injecting proxy: `PHASE1_BALE_TOKEN_PATH_PROXY_DESIGN_2026-11-10.md`. No Docker service/network, token file, proxy or workflow was created. The existing Docker Compose project must be inspected read-only before any separately approved change.
