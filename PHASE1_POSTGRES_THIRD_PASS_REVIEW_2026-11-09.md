# Phase 1 PostgreSQL — third-pass provider ordering review

Date: 2026-11-09  
Status: **GitHub design/static review only. Not PostgreSQL-execution validated.**

## Scope and outcome

This pass reconciled the official Bale Bot API update stream with the Phase 1 PostgreSQL inbox/outbox architecture and reviewed migration 003. No PostgreSQL connection or parser was available. No SQL migration, rollback, smoke test, runtime function or concurrency test was executed. No live database, n8n workflow, credential, Bale webhook, Google Sheets, Qdrant or real message was changed.

## Bale ordering boundary

Bale's documented `update_id` is unique and sequential at the bot update-stream level and is specifically useful for duplicate suppression and reconstructing order when webhook deliveries arrive out of order. It is distinct from the CRM's per-conversation `received_sequence`, which records local commit-arrival order. Bale documents a bounded backlog of up to 2,000 updates retained for up to 24 hours; it does not document Telegram-style secret-token webhook headers or an end-to-end webhook retry/backoff guarantee in the reviewed contract. See `PHASE1_BALE_PROVIDER_CONTRACT_REVIEW_2026-11-09.md` and official reference https://docs.bale.ai/.

## Migration 003 package

- `database/migrations/003_phase1_provider_update_ordering.sql`
- `database/migrations/003_phase1_provider_update_ordering.rollback.sql`
- `database/tests/003_phase1_provider_update_ordering_smoke.sql`
- `database/functions/003_provider_update_ordering_api_contract.md`

Migration 003 adds five provider transport tables: update cursors, frozen provider batches, provider update journal, provider update conflict evidence, and audited provider operations. It defines nine API functions: seven runtime EXECUTE functions and two migration/operator-only functions.

Normalized migration SHA-256 (replace the migration ledger digest with 64 zeroes before hashing the full UTF-8 file):

`e7879be11192fd1e21c5d112b3d8d0c67027c78e43fe7be8eb1098a939b9440e`

The SHA-256 routine was tested against the standard `SHA256("test")` vector `9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08`; the stored migration hash was re-fetched and matched after normalization.

## Third-pass defects found and corrected

1. **Conflicting replay after terminal dispatch:** a different payload reusing a provider update ID could place the account in review hold while an already-running batch worker retained the ability to process later updates. The conflict path now fences the active batch even if the original event was already `dispatched` or `ignored`, clears the lease, schedules the exact same frozen batch for retry/review, and increments the fencing generation.
2. **Explicit review-required result:** the worker could continue after finalizing one update as `review_required`. That outcome now sets the account hold, clears the batch worker lease, schedules the frozen range for controlled recovery, and increments generation.
3. **Held-cursor API calls:** provider read, heartbeat, finalize and complete functions now require cursor status `ready`; a worker cannot continue on a cursor in `review_hold`.
4. **Provider-to-CRM identity linkage:** `dispatched` now requires event type `private_text_message`, and the exact inbox row must match business, channel, channel account, update ID, conversation ID, platform user ID, provider message ID and provider event timestamp from the journal.
5. **Dead-letter hold safety:** an operator's one-event decision no longer changes an active dead-lettered/inconsistent provider batch to `ready`. It returns `resolved_batch_still_held`; a separate explicit audited dead-letter release operation/runbook remains a hard gate.

The rollback-only fixture was expanded to check: a changed payload for already-dispatched update 101 fences the old worker before update 102; the same frozen 101..102 batch is reclaimed after audited original-payload resolution; an old worker cannot finalize 102; and a worker is fenced immediately after marking update 103 `review_required`. Test event timestamps use `transaction_timestamp()` so journal/inbox exact timestamp equality remains deterministic within the fixture transaction.

## Static crosswalk after edits

| Check | Result |
|---|---:|
| New table definitions | 5 |
| Matching reverse-order rollback drops | 5 / 5 |
| Function definitions | 9 |
| Matching rollback function signatures | 9 / 9 |
| Explicit EXECUTE grants | 9 / 9 (7 runtime, 2 migrator) |
| SECURITY DEFINER + fixed search_path | 9 / 9 |
| Lexical parentheses/quotes/comments/dollar tags | Balanced in migration, rollback and smoke |
| Smoke transaction structure | One rolled-back fixture transaction + one read-only cleanup transaction |
| Smoke assertion statements | 38+ |

This is a lexical and structural crosswalk, not PostgreSQL parser evidence. It does not prove PL/pgSQL compilation, privileges on a real role graph, FK semantics under PostgreSQL, migration reversibility, runtime function correctness, deadlock freedom, or concurrent race behavior.

## Live architecture state and gates

Main n8n workflow `bale_crm 2` (ID `5JoiNHqrA5YFLnYS`) remains a 79-node inactive/unpublished draft. Its webhook still uses immediate acknowledgement (`onReceived`), there is no PostgreSQL node, unsupported/group/edited updates are dropped before durable provider cursor capture, `bale-primary` remains provisional, and the bot token is still embedded in the inactive sender URL. Do not call `setWebhook`, activate/publish, send a real message, or treat the existing bootstrap `crm_app` PostgreSQL credential as a runtime credential.

Hard gates remaining:
1. Explicitly approved isolated PostgreSQL 17 test target plus controlled DDL/write authorization; run 001→002→003, smoke/concurrency, then 003→002→001 rollback and verify clean state.
2. Owner-controlled `getMe` and verified bot account ID; provider authentication and retry behavior must be established without assuming Telegram compatibility.
3. Durable ingress: journal commit before HTTP 2xx; DB failure must not acknowledge success. Preserve every update ID including intentionally ignored event types.
4. Approved baseline/cutover and controlled gap recovery; no automatic first-event anchor or silent gap skip.
5. Trusted server-side business/account binding and a dedicated least-privilege `crm_runtime` PostgreSQL credential; do not use `crm_app` bootstrap.
6. Automated retention/purge for payloads/conflicts and a privileged dead-letter release/review process.
7. Only after these gates: owner-only webhook/send tests and existing registered acceptance tests, without adding test IDs or rerunning green suites.

No test register IDs or statuses were changed. Existing `crm_state` remains untouched.
