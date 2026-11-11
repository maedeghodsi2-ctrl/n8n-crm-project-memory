# Phase 1 — Source Snapshot and Tenant-Aware Indexing Adapter Design

**Date:** 2026-11-10  
**Status:** Design only; no workflow, credential, Google Sheet, PostgreSQL object/row, Qdrant collection/point, or Apps Script code was changed.  
**Scope:** Phase 1 Product/Service source projection only. Phase 4 remains out of scope. Response Builder T-500 remains frozen.

## 1. Decision

Use one internal, read-only **Source Snapshot Worker** as the first safe source mode for Product and Service. It reads one verified source binding at a time, validates a complete snapshot, projects only normalized allowlisted fields to a versioned tenant-aware Qdrant collection, and performs non-destructive reconciliation on any incomplete read.

Do not use the current Product Indexer UUID webhook as the first source of truth. Its historical Apps Script → Funnel route wrote directly to Qdrant without n8n authentication; the exact n8n host currently has no Tailscale handler, but other ingress routes are not audited. The current active Product Indexer must remain unchanged until the replacement is verified and a rollback is approved.

The current Service Indexer is a separate inactive Manual Trigger that reads the full Services tab and has no saved run history. It must not be activated as-is; it lacks tenant binding and global point identity.

## 2. Workflow boundary

New internal worker: `Source Snapshot Worker — Internal`.

- Trigger: Execute Workflow Trigger with typed inputs; no HTTP/Webhook, MCP or chat trigger.
- Caller: owner-authorized Source Sync Controller workflow only. Catalog Search, the Answer Core and customer-controlled branches cannot enqueue, claim or invoke source synchronization.
- The controller enqueues only approved binding-scoped jobs through the separate `crm_source_scheduler` capability, then claims the next eligible job through `crm_source_reader`; the claim API derives worker identity from the authenticated database login. The controller passes the returned execution tuple to this worker.
- Input: `sync_job_id`, database-mapped `worker_id`, and `lease_generation` only. The database job—not the caller—owns `source_binding_id`, Business_ID, domain and `sync_mode`. No source locator, credential, row content, collection name or requested mode is accepted as authority. The worker resolver rechecks that `worker_id` maps to the same authenticated DB login.
- PostgreSQL resolves the exact Business_ID/source connection/domain binding and verifies the scheduled worker capability and sync job. The n8n static credential is attached to the adapter before execution.
- One job is one binding and one worker execution reads exactly that binding. Because the Google Sheets resource-locator implementation resolves document/sheet fields from item index 0, do not fan out multiple binding items into one Sheets operation. No per-item binding loop is needed inside the worker; the scheduler enqueues separate jobs.
- The Source Snapshot Worker returns bounded counts, schema/fingerprint summaries and a sync status. It does not return raw rows to the parent or LLM.

Do not expose this worker to Product Lookup, Service Lookup, the Answer Core, or a customer-controlled branch. Those components must only search the Qdrant projection through the separate Catalog Search worker.

## 3. Node sequence

1. **When Called by Approved Source Controller** — typed Execute Workflow Trigger.
2. **Validate Sync Envelope** — validate `sync_job_id`, fixed `worker_id` and positive `lease_generation`; reject additional fields that attempt to set source binding, Business_ID, domain, sync mode, source locators, credential references or Qdrant collection.
3. **Resolve Claimed Source Sync Job** — using the statically bound PostgreSQL credential for role `crm_source_reader`, call schema function `crm_runtime.resolve_source_sync_job(sync_job_id, worker_id, lease_generation)`. The database verifies the authenticated login→worker mapping and exact active job lease, then derives one enabled/verified source binding, Business_ID, domain, source connection and source locators. It returns non-secret resource/schema metadata only. (`crm_runtime` here is the SQL schema/function namespace, not the customer `crm_runtime` database role.)
4. **Assert Single Binding Scope** — require exactly one resolved binding/job and one matching Business_ID/domain/source connection. Do not loop over or accept an array of bindings. For the first A001 source the expected exact physical tabs are Product=`product` and Service=`Services`, but the workbook ownership, document ID and static Google credential must first be owner-verified.
5. **Read Exact Sheet** — Google Sheets node with one fixed service-account credential and resource-locator values from the resolved binding. Read header row and all bounded data pages. Do not infer tab IDs from case-insensitive names.
6. **Validate Complete Snapshot** — verify workbook/tab binding, header set/order or approved schema version, all pagination/pages completed, row count within bounds, each stable local ID nonblank and unique, and each row conforms to the allowlisted field map. Any error marks the sync failed/review_required and stops before embeddings/Qdrant writes/deletes.
7. **Normalize and Fingerprint** — normalize Persian/Arabic digits, text, nulls, numbers and canonical field order; compute SHA-256 from canonical JSON of allowlisted source fields + schema version. `row_number` is only a read locator and never record identity.
8. **Compare Existing Projection** — read only the points for the exact root-level `Business_ID` + `Source_Domain` + source connection/version. Compare stable IDs and source fingerprints. An incomplete read can never be interpreted as an empty source.
9. **Embed Changed Rows Only** — reuse the approved document embedding profile; do not embed unchanged fingerprints. A profile/model/dimension change requires a new versioned collection or explicit rebuild, never vector mixing.
10. **Build Tenant Points** — use deterministic global point ID from `Business_ID + domain + local record ID`; root-level `payload.Business_ID`; root-level `Source_Domain`, `Source_Record_ID`, projection schema/profile/fingerprint/provenance; source attributes under `payload.metadata` and technical attributes under their approved namespace.
11. **Upsert and Exact Readback** — upsert only changed/new points in the tenant-aware candidate collection. Read back the exact composite IDs and verify root-level Business_ID, domain, local record ID, fingerprint and embedding profile before recording success.
12. **Reconcile Tombstones** — only after the complete snapshot passes all checks, mark missing IDs as tenant-scoped tombstones and delete/retire only points belonging to that exact Business_ID/domain/source binding. Record counts and hashes before/after.
13. **Record Sync Outcome** — commit bounded source-sync summary, timestamps, source revision/fingerprint summary and diagnostic code. Do not persist raw Sheet rows in the sync ledger or n8n execution metadata.

## 4. Snapshot safety invariants

- A permission error, timeout, partial pagination, missing header, renamed tab, duplicate ID, invalid row, schema drift, empty unexpected response or Qdrant readback mismatch means **no delete and no final reconciliation**.
- A legitimate zero-row catalog must require explicit owner-approved empty-catalog policy or a separate human confirmation; do not infer it from a header-only response.
- The first snapshot for A001 must be compared against read-only census results (Product 20, Service 50) and the approved source record IDs before any candidate upsert.
- Every candidate point must have root-level `payload.Business_ID`; the Qdrant tenant index and filter key are root-level `Business_ID`. Do not copy Phase 4 `metadata.Business_ID` into Product/Service collections.
- Same local Product_ID or Service_ID in two businesses must produce different deterministic point IDs. Local IDs remain human-facing source keys only.
- Never perform an unscoped Qdrant scroll/delete or a collection-wide overwrite from a source row update.
- An incremental event is only a change hint. The worker authenticates the source principal, deduplicates the event, fetches the authoritative row/revision using the verified source connection, and then projects. A posted full row or `action=delete` alone cannot authorize mutation.
- Source deletion/Business offboarding/retention expiry must enqueue a tenant-scoped projection deletion/reconciliation job. M005 retention classes must account for Qdrant copies, source snapshots, fingerprints, tombstones and execution/log copies.

## 5. Initial source mode and Google credential

Recommended first mode: a scheduled full snapshot/reconciliation for one approved source binding at a time. It removes dependency on the currently inactive Service Indexer and the historical public Funnel Apps Script product-ingestion path.

Use one static, read-only Google service-account credential on the Source Reader adapter if the owner approves a central service principal with file-level access only to the registered workbooks. The source registry returns a spreadsheet ID and exact tab ID, not an arbitrary n8n credential ID. If each business requires independent Google OAuth, use separate fixed-credential adapters or a dedicated credential broker; do not choose a saved n8n credential dynamically from customer/source data.

Apps Script may later send an authenticated notification containing only a source record ID/revision and event ID. It must not post the authoritative product/service row as a write command. HMAC/signature, timestamp/nonce replay protection, source-principal mapping and a source-event retention class must be approved before that path is reintroduced.

## 6. Qdrant cutover

- Do not mutate existing `products` or `services` collections during design or candidate preparation.
- Create a new versioned collection per domain, with the approved vector size/distance and payload indexes. Create the root-level `Business_ID` keyword index with tenant semantics.
- Rebuild only after the source binding is verified. Compare per-tenant source row count, stable ID set, content fingerprints, point count and exact retrieval cases.
- Keep legacy untagged collections read-only/quarantined until all A/B isolation tests, readback and rollback approval pass.
- The two older Product test collections `products_t491_t492_gemini_20261108_1029` and `products_t491_t492_real_indexer_20261108` remain unexplained in the last observed inventory; do not delete them until their creator/run dependency is established.
- After the new collections are verified, point the Catalog Search worker at those versioned collection names. Collection selection is fixed by the validated domain and server configuration, never by LLM/request fields.

## 7. Existing evidence to reuse

- Product source census execution 4434: actual 20-row `product` tab, nine headers, no Business_ID.
- Product projection candidate execution 4491: 10/10 assertions PASS_CANDIDATE, but its 20 rows were hard-coded fixtures, not a live Sheet read. Reuse for projection logic only.
- Service source census execution 4503: actual 50-row `Services` tab, twelve headers, no Business_ID.
- Service projection candidate execution 4504: 10/10 assertions PASS_CANDIDATE and reads actual Services Sheet rows; reuses for tenant ID collision, same-ID separation, scoped search, idempotent replay and scoped delete.
- T-440 / T-446 accepted recent-turn adapter tests are unrelated and remain frozen.
- Do not rerun green T-491/T-492 candidates unless the source binding, point schema or projection dependency materially changes. Map the first full source-read-to-projection acceptance into the existing frozen 45-scenario register; do not add test IDs.

## 8. Gates before implementation

The source job/lease and resolver interface is specified in [PHASE1_SOURCE_SYNC_JOB_AND_RESOLVER_CONTRACT_2026-11-11.md](PHASE1_SOURCE_SYNC_JOB_AND_RESOLVER_CONTRACT_2026-11-11.md). Do not build against the earlier caller-supplied `source_binding_id/requested_mode` envelope or the tentative Business_ID-based resolver signature.

1. Owner approves source ownership: one workbook per Business_ID (recommended for current schemas) or shared workbook with authoritative row-level Business_ID.
2. Owner verifies the A001 workbook/document ownership, exact `product` and `Services` tab identities, and which static Google service principal is authorized to read it.
3. Additive source-registry migration/API is finalized after M005/M006 sequence approval; no DDL on the existing `crm_state` volume.
4. Fresh disposable PostgreSQL 17 rehearsal applies approved migrations and rollback; a least-privilege source-reader/source-ingestor role is provisioned. No `crm_app` superuser.
5. A new versioned Qdrant candidate collection and cleanup/rollback plan are approved; no old collection is mutated.
6. Verify the exact n8n instance's Execute Workflow caller policy for the Source Sync Controller → Source Snapshot Worker edge. Prefer an exact `workflowsFromAList` allowlist. If this instance supports only `workflowsFromSameOwner`, it is not a strict allowlist and may be used only with explicit single-owner pilot approval; never use `any`, Webhook, MCP or public HTTP as a fallback.
7. Candidate Source Snapshot Worker remains inactive/unpublished. No Apps Script, live ingestion, customer-facing read or real source mutation.

## 9. Explicit non-actions

No n8n workflow was created or modified. No Google Sheet rows were written. No Apps Script was called or changed. No Qdrant collection or point was written/deleted. No PostgreSQL schema/row was changed and no credential was read.