# Phase 1 — Source Sync Job and Resolver Contract

**Date:** 2026-11-11  
**Status:** Design reconciliation only; proposed contract, not owner-approved implementation. No SQL, workflow, credential, source binding, Sheet or Qdrant data changed.  
**Scope:** First scheduled read-only Product/Service snapshot mode. Authenticated incremental Apps Script notifications remain a later, separate capability.

## 1. Why this contract is needed

The Source Snapshot Worker design accepts `source_binding_id + sync_job_id + requested_mode`, while the Business Source Binding design still describes a tentative resolver signature accepting `Business_ID + domain + source_principal_id`. These are not the same authorization contract. The latter accepts a tenant identifier from the caller and does not prove that a specific scheduled sync job is currently authorized.

The snapshot worker also assumes a PostgreSQL sync-job record/lease, but the source-binding registry design had not yet specified that record or its lifecycle/retention class.

## 2. Canonical boundary for the first source mode

Use a **database-owned source sync job** as the only authority for which binding, tenant, domain and mode the worker may read.

- One job refers to exactly one verified `business_source_bindings` row.
- The job row stores `source_binding_id`, `sync_mode` (`snapshot` or `reconcile`), status and the lease/fencing metadata.
- The caller cannot set Business_ID, domain, source connection, workbook/tab, source-principal ID, credential, collection name or sync mode.
- The first source mode is scheduled only. No customer or LLM branch may create or claim source sync jobs.
- The Source Snapshot Worker receives only `sync_job_id`, `worker_id` and `lease_generation`. It does **not** receive `source_binding_id` or `requested_mode`; those are resolved from the claimed database job.
- `worker_id` is a fixed internal worker identity, not a provider/customer identifier. Database-role authorization and the active lease/generation are both required.

## 3. Proposed job record and bounded state

Add a source-sync job ledger in the later additive source-registry migration. The exact migration number is deliberately not assigned until the owner approves the M005/M006 sequence.

Minimum fields:

- `sync_job_id` UUID primary key.
- `source_binding_id` UUID FK to one Business_ID/domain binding.
- `sync_mode`: `snapshot | reconcile`.
- `status`: `queued | claimed | retryable | review_required | succeeded | cancelled`.
- `worker_id`, `lease_generation`, `lease_expires_at`, `attempt_count`.
- bounded request/approval reference and scheduled/created/claimed/started/completed timestamps.
- sanitized source schema fingerprint, snapshot fingerprint, row count, changed/upserted/read-back/tombstone counts, projection version and a bounded diagnostic code.
- no source rows, message text, credentials, tokens, full provider responses or raw Sheet payloads.

Only one nonterminal job per source binding should be eligible/claimed at a time. Claim/reclaim uses a row lock and monotonically increasing lease generation. A stale worker cannot resolve, complete or reconcile under an old generation. A transient read/transport failure is `retryable`; schema drift, duplicate/missing IDs, wrong binding or ambiguous readback is `review_required`. Neither state authorizes deletes.

## 4. Canonical database API

The proposed first-mode API is:

1. `crm_runtime.claim_source_sync_job(p_worker_id uuid, p_lease_seconds integer)`  
   Atomically claims one eligible job for the dedicated source-reader capability and returns only the job ID, worker ID and lease generation. It must not return arbitrary source locators before the job is claimed.

2. `crm_runtime.resolve_source_sync_job(p_sync_job_id uuid, p_worker_id uuid, p_lease_generation bigint)`  
   Verifies the dedicated database role, exact active lease owner/generation, unexpired lease, job mode/status, one enabled/verified source binding and one verified source connection with matching Business_ID. Business_ID/domain/source locators are derived from the locked job and joined registry rows, never accepted as arguments.

3. `crm_runtime.record_source_sync_result(...)` and `crm_runtime.finish_source_sync_job(...)`  
   Accept only bounded result fields and allowlisted diagnostic codes. Completion requires full-snapshot validation and exact Qdrant readback; tombstone/delete permission is only available after those checks and only for the binding/tenant/domain derived from the job.

4. `crm_runtime.fail_source_sync_job(...)`  
   Releases/fences the exact lease and records `retryable` or `review_required`. It cannot mark an incomplete snapshot successful or request deletion.

All functions use `SECURITY DEFINER` only where necessary, fixed safe `search_path`, strict NULL/range/enum validation and explicit grants. Direct table access is revoked. Use a dedicated least-privilege `crm_source_reader` database role/credential, separate from customer `crm_runtime`; do not use `crm_app` superuser/bootstrap credentials. The source worker credential may invoke only the source-sync APIs and cannot read customer state or claim provider inbox/outbox work.

The resolver returns server-derived Business_ID, domain, source_connection_id, spreadsheet/document ID, exact tab ID, schema version, record-ID field, allowlisted field-map version, maximum rows and snapshot/empty-catalog policy. It does not return an n8n credential ID, token, OAuth secret, source row, Qdrant collection name or arbitrary collection URL. The Google Sheets credential remains statically attached to the Source Reader adapter.

## 5. Separate future API for incremental source events

Do not overload the snapshot resolver with Apps Script authorization. If authenticated change hints are later approved, resolve them through a separate source-event path:

- verify HMAC/Header Auth, timestamp/nonce and replay policy before source lookup;
- resolve the verified source principal and accepted source-event receipt server-side;
- derive Business_ID/domain/source_connection/binding from those records;
- fetch the authoritative row using the fixed Google credential;
- treat the event body only as a row-ID/revision hint.

The future event resolver must not accept a caller-supplied Business_ID as tenant authority. No incremental event endpoint is part of the first snapshot implementation.

## 6. Snapshot and reconciliation invariants

- A job authorizes one source binding only; Google Sheets operations run one binding at a time (batch size 1).
- `sync_mode` and binding are read from the claimed job; no caller input selects a different workbook, tab or domain.
- An incomplete snapshot, permission failure, timeout, pagination gap, schema drift, duplicate/blank local ID or Qdrant readback mismatch never triggers tombstones/deletes.
- A zero-row source requires an explicit approved empty-catalog policy or separate human confirmation.
- Upserts are deterministic/idempotent and use composite point identity derived from server Business_ID + domain + local record ID.
- Deletion/reconciliation is tenant-scoped and follows full source validation plus exact point readback. Existing shared/untagged collections are never modified by this worker during candidate preparation.
- Job results contain counts, hashes, schema/profile identifiers and safe diagnostic codes only; no raw rows in job records or n8n execution metadata.

## 7. Retention and acceptance mapping

Add a distinct `source_sync_job` retention class to M005 for job state, lease metadata, counts, hashes, approval references and sanitized diagnostics. The owner must approve duration, clock start, post-expiry metadata, legal-hold scope and whether terminal job hashes/tombstones remain for replay or audit. This class is distinct from `source_binding_audit`, `source_event_receipt` and external `catalog_projection_content`.

This contract maps to the existing frozen Phase 1 B/D/F/G scenarios for source authority, durable job/lease behavior, trusted context and tenant-scoped projection. It does not create test IDs or change the 45-scenario register.

## 8. Owner gates and non-actions

Still required: source ownership model; A001 workbook/tab and read-only service principal approval; M005 policy values and M005/M006 order; approved disposable PostgreSQL 17 target; least-privilege source-reader role; versioned Qdrant candidate and rollback approval. No source binding is assumed approved.

No migration was authored/applied, no database role/table/function was created, no workflow was created/edited/executed, no source was read or written, no Qdrant collection/point was changed, and no provider or customer traffic occurred.
