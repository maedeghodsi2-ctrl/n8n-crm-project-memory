# Phase 1 — Source Sync Job and Resolver Contract

**Date:** 2026-11-11  
**Status:** Design reconciliation only; proposed contract, not owner-approved implementation. No SQL, workflow, credential, source binding, Sheet or Qdrant data changed.  
**Scope:** First scheduled read-only Product/Service snapshot mode. Authenticated incremental Apps Script notifications remain a later, separate capability.

## 1. Why this contract is needed

Earlier drafts had two incompatible contracts: one worker input included `source_binding_id + sync_job_id + requested_mode`, while a tentative resolver accepted `Business_ID + domain + source_principal_id`. Neither is the current implementation contract. The resolver shape also did not prove that a particular scheduled sync job was authorized or leased.

This addendum supersedes those earlier proposals. The canonical contract below is now reflected in the updated Source Snapshot and Business Source Binding designs: a DB-owned `source_sync_jobs` row determines one binding/mode; the worker receives only the claimed job ID, login-mapped worker ID and lease generation; PostgreSQL derives all tenant/source locators from that job.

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

### 3.1 Authenticated worker identity mapping

The registry must define a server-controlled `crm_control.source_reader_workers` mapping:

- `worker_id uuid PRIMARY KEY`;
- `db_login_name name UNIQUE NOT NULL` — the dedicated PostgreSQL login used by one n8n Source Reader credential;
- `status`: `enabled | disabled | revoked`;
- `credential_reference` — opaque administrative reference only, never a password/token;
- `approved_by`, `approved_at`, `approval_reference`, `created_at`, `updated_at`.

The group role `crm_source_reader` should be NOLOGIN; each active reader uses a separate LOGIN role that is a member of that group and has exactly one enabled worker mapping. Claim derives worker_id from `session_user`; resolver verifies the supplied worker_id against that same `session_user` mapping on every call. A shared login cannot impersonate multiple workers by changing workflow input. Revoke/disable must fence future claims and active leases.

The scheduler uses a separate NOLOGIN `crm_source_scheduler` group role and dedicated login/credential. It cannot inherit `crm_source_reader` or customer `crm_runtime` grants. Worker-login mapping lifecycle and revocation evidence belong in the approved source-binding/credential lifecycle audit.

## 4. Canonical database API

The proposed first-mode API is:

0. `crm_runtime.enqueue_source_sync_job(p_source_binding_id uuid, p_sync_mode text, p_request_key text, p_approval_reference text)`  
   Callable only by a separate owner-controlled `crm_source_scheduler` capability (or a tightly controlled migrator/operator path). The caller may identify the approved binding by opaque ID, but cannot choose Business_ID, domain, connection, workbook/tab, credential or Qdrant collection. PostgreSQL validates that the binding is enabled/verified, its source connection is verified for the same tenant, the mode is allowed, the request key is idempotent, and any required owner approval reference is present. It rejects a second nonterminal job for the same binding. The scheduler cannot resolve locators, read rows or write Qdrant.

1. `crm_runtime.claim_source_sync_job(p_lease_seconds integer)`  
   Callable only by `crm_source_reader`. It atomically claims one eligible job and returns `sync_job_id`, the registered `worker_id`, and lease generation. The function derives worker identity from the authenticated database login (`session_user`) through a server-controlled worker mapping; it must not accept an arbitrary worker_id supplied by workflow JSON. For the first pilot, one fixed database login maps to one worker identity. Any later separate worker requires its own registered login/worker mapping.

2. `crm_runtime.resolve_source_sync_job(p_sync_job_id uuid, p_worker_id uuid, p_lease_generation bigint)`  
   Verifies the `crm_source_reader` role, that the supplied worker_id maps to the authenticated database login, the exact active lease owner/generation, unexpired lease, job mode/status, one enabled/verified source binding and one verified source connection with matching Business_ID. Business_ID/domain/source locators are derived from the locked job and joined registry rows, never accepted as arguments. A worker cannot resolve another worker's job by changing p_worker_id.

3. `crm_runtime.record_source_sync_result(...)` and `crm_runtime.finish_source_sync_job(...)`  
   Callable only by the matching `crm_source_reader` worker lease. Accept only bounded result fields and allowlisted diagnostic codes. Completion requires full-snapshot validation and exact Qdrant readback; tombstone/delete permission is only available after those checks and only for the binding/tenant/domain derived from the job.

4. `crm_runtime.fail_source_sync_job(...)`  
   Callable only by the matching worker lease. Releases/fences the exact lease and records `retryable` or `review_required`. It cannot mark an incomplete snapshot successful or request deletion.

All functions use `SECURITY DEFINER` only where necessary, fixed safe `search_path`, strict NULL/range/enum validation and explicit grants. Direct table access is revoked. Use separate least-privilege `crm_source_scheduler` and `crm_source_reader` database capabilities, both distinct from customer `crm_runtime`; do not use `crm_app` superuser/bootstrap credentials. The scheduler can enqueue only approved binding-scoped jobs and cannot resolve source locators/read Sheets/write Qdrant. The reader can claim/resolve/finish only jobs fenced to the database login's registered worker identity; it cannot enqueue arbitrary jobs, read customer state or claim provider inbox/outbox work.

The resolver returns server-derived Business_ID, domain, source_connection_id, spreadsheet/document ID, exact tab ID, schema version, record-ID field, allowlisted field-map version, maximum rows and snapshot/empty-catalog policy. It does not return an n8n credential ID, token, OAuth secret, source row, Qdrant collection name or arbitrary collection URL. The Google Sheets credential remains statically attached to the Source Reader adapter.

## 4.1 Scheduler/reader capability split

The scheduler and source reader must not share a broadly privileged credential. The scheduler can enqueue a job only for an already enabled/verified binding and cannot obtain its workbook/tab locator. The reader credential is statically attached only to the Source Snapshot Worker and has function-only access to claim, resolve, record, finish and fail a job. Bind the returned worker_id to the authenticated PostgreSQL login; never treat worker_id as a bearer token or accept a caller-selected identity. For a single-owner pilot, one fixed login can map to one fixed worker ID; additional workers require separate registered logins.

## 5. Separate future API for incremental source events

Do not overload the snapshot resolver with Apps Script authorization. If authenticated change hints are later approved, resolve them through a separate source-event path:

- verify HMAC/Header Auth, timestamp/nonce and replay policy before source lookup;
- resolve the verified source principal and accepted source-event receipt server-side;
- derive Business_ID/domain/source_connection/binding from those records;
- fetch the authoritative row using the fixed Google credential;
- treat the event body only as a row-ID/revision hint.

The future event resolver must not accept a caller-supplied Business_ID as tenant authority. No incremental event endpoint is part of the first snapshot implementation.

## 6. Snapshot and reconciliation invariants

- A job authorizes exactly one source binding; one worker execution reads only that binding. Do not pass a multi-binding array or build an internal batch loop. Separate bindings are separate jobs and executions.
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
