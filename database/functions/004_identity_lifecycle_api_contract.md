# Phase 1 — Identity Lifecycle API Contract (Migration 004)

**Status:** Draft source contract. Migration 004 is not applied or PostgreSQL-validated.  
**Migration:** `database/migrations/004_phase1_identity_lifecycle.sql`  
**Rollback:** `database/migrations/004_phase1_identity_lifecycle.rollback.sql`  
**Smoke fixture:** `database/tests/004_phase1_identity_lifecycle_smoke.sql`  
**Normalized checksum:** `83a58cebe7205ac691da98c8520396426517fdfbf2ef34e881b8ec652d9d8059`

## Design invariants

1. The identity key is scoped by `business_id + channel + channel_account_id + platform_user_id`. Platform IDs are never globally unique customer IDs.
2. At most one mapping can be `verified` for a scoped provider participant, enforced by a partial unique index.
3. At most one `unverified/review_required` candidate can be open for the same participant, also enforced by a partial unique index.
4. Unknown participants stay in `identity_review`; no customer is automatically created. Provisioning requires an explicitly supplied canonical `customer_id` and evidence/approval references.
5. Cross-channel reuse or rebind to another canonical Customer_ID requires an explicit migrator-authorized operation. No legacy Sheet `User_ID` inference is allowed.
6. Existing inbound rows retain the identity/customer binding captured at acceptance. Rebind creates a new `identity_id`; it never rewrites historical inbound rows.
7. Operator actions are idempotent by `business_id + idempotency_key`. Reusing a key with a changed request returns `idempotency_conflict`.
8. Runtime cannot directly read/write the identity map or identity-operation audit table. It receives only the bounded review-ID listing and the existing resolution API.
9. Revocation/rebind are fail-closed while related pending messages or an active frozen response batch exists. The active batch check includes messages already marked `completed` until `active_batch_id` is cleared.

## API functions

### Migrator-only operations

All five state-changing operations require non-empty reason, evidence reference, approval reference and idempotency key. The `crm_migrator` database role receives EXECUTE; `crm_runtime` and PUBLIC do not.

| Function | Required inputs | Successful result | Other outcomes |
|---|---|---|---|
| `provision_customer_identity(text,text,text,text,text,text,text,text,text,text)` | Business_ID, channel, channel_account_id, platform_user_id, existing canonical customer_id, source_reference, reason, evidence_reference, approval_reference, idempotency_key | `provisioned` + new identity_id; status is `unverified` | `channel_account_unverified`, `already_verified`, `candidate_already_exists`, `review_required`, `duplicate_noop`, `idempotency_conflict` |
| `verify_customer_identity(uuid,text,text,text,text)` | identity_id, reason, evidence_reference, approval_reference, idempotency_key | `verified` | `identity_not_found`, `channel_account_unverified`, `already_verified`, `not_verifiable`, `review_required`, `duplicate_noop`, `idempotency_conflict` |
| `reject_customer_identity(uuid,text,text,text,text)` | identity_id, reason, evidence_reference, approval_reference, idempotency_key | `rejected` | `identity_not_found`, `channel_account_unverified`, `not_rejectable`, `duplicate_noop`, `idempotency_conflict` |
| `revoke_customer_identity(uuid,text,text,text,text)` | identity_id, reason, evidence_reference, approval_reference, idempotency_key | `revoked`; history remains | `identity_not_found`, `channel_account_unverified`, `pending_work`, `not_currently_verified`, `duplicate_noop`, `idempotency_conflict` |
| `rebind_customer_identity(uuid,text,text,text,text,text)` | identity_id, new_customer_id, reason, evidence_reference, approval_reference, idempotency_key | `rebound` + new identity_id; old row becomes `superseded` | `identity_not_found`, `channel_account_unverified`, `pending_work`, `same_customer_noop`, `not_currently_verified`, `duplicate_noop`, `idempotency_conflict` |

`pending_work` includes:
- inbound messages linked to the identity in accepted/queued/claimed/processing/retry/dead_letter/review_required status;
- pre-verification `identity_review` events whose `identity_id` is still NULL for the same platform participant;
- frozen sequence ranges belonging to the conversation's active response batch, even when those message rows are already marked completed;
- a missing/mismatched active-batch row when that conversation contains messages for this identity (fail-closed integrity behavior).

The lock protocol has two layers:

- **Participant serialization:** both ingress and operator APIs acquire the same transaction-scoped advisory lock for `business_id + channel + channel_account_id + platform_user_id`, seed 41, before their row-lock work. Ingress takes it before its delivery-idempotency advisory lock; operator APIs take it before their operation-idempotency advisory lock. This closes the race where a first message in a new conversation could arrive after a rebind's conversation scan but before its identity-row update.
- **Row-lock ordering:** new-event ingress locks the verified account, then the conversation row, then the current identity row, then inserts the new inbound row. Revoke/rebind lock relevant conversation rows, then relevant inbound rows (including frozen active-batch messages), then the identity row. Worker paths start with the conversation row and then lock batch/inbound/identity as required. The existing duplicate-inbound fast path locks the delivery-idempotency key and an existing inbound row, returns without requesting a conversation row lock, and remains behind the participant advisory lock.

The two-session race cases are specified in `database/tests/004_phase1_identity_lifecycle_concurrency_runbook.md`; that runbook is NOT EXECUTED.

### Bounded review listing

`list_identity_review_inbounds(uuid,integer)` is executable by `crm_runtime` and `crm_migrator`. Inputs are a currently verified identity_id and max_messages from 1 to 100. It returns only IDs for unresolved pre-verification `identity_review` rows in conversations without an active batch. The function does not attach identities or change inbox state.

The workflow/operator must then call the existing `resolve_inbound_identity(uuid)` for each returned ID. That function rechecks current verified mapping, account status, conversation fencing and inbound status before assigning `identity_id/customer_id` and queueing the event.

## Important disposition behavior

`reject_customer_identity` rejects a candidate mapping, not its prior inbound messages. Existing events remain `identity_review` and continue to block later sequence processing. This is intentional fail-closed behavior: Migration 004 does not invent a skip/discard policy or advance a conversation watermark past unresolved events. A future inbound-review disposition API needs its own explicit owner-approved semantics and audit contract before implementation.

Likewise, the bounded listing does not resolve rejected/ambiguous identities and does not expose raw payload bodies to the workflow.

## Audit model

`crm_identity.identity_operations` stores operation type, identity references, previous/new customer IDs, reason, evidence reference, approval reference, idempotency key, request/result payload and timestamp. The `actor` column records PostgreSQL `session_user` (the authenticated database login principal), not a verified human identity. The approval reference must identify the owner/operator authorization record; do not treat a service login name as a human approver.

Direct SELECT/INSERT/UPDATE/DELETE on the identity and audit tables is revoked from PUBLIC, `crm_runtime` and `crm_migrator`. The SECURITY DEFINER functions use a fixed `search_path`; operator state changes are limited to `crm_migrator`.

## Explicitly out of scope

- Automatic creation of canonical Customer_ID records.
- Inferring customer identity from Sheet User_ID, username, chat ID or a cross-channel match.
- Automatic message rejection/discard or sequence skipping after a mapping candidate is rejected.
- Retention durations, legal holds, content redaction or purge; these are reserved for Migration 005 after owner approval.
- Any migration apply, live database write, provider webhook, real message send/receive, or n8n workflow activation.

## Validation gate

The rollback-only identity smoke fixture currently contains 35 source-level `RAISE EXCEPTION` checks, including unresolved NULL-identity review, completed-message/open-batch, outbound-attempt/unknown blocking and pending-intent cancellation. It is NOT EXECUTED. A PostgreSQL 17 parser/apply/smoke/concurrency/rollback rehearsal on the separately approved disposable sandbox is still required. The production `crm_state` database is not a test target.
