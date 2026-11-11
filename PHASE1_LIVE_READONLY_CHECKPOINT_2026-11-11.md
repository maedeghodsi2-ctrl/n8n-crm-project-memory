# Phase 1 — Live Read-Only Checkpoint

**Date:** 2026-11-11  
**Scope:** Read-only verification of the canonical Phase 1 CRM workflows and architecture checkpoint.  
**Result:** n8n and canonical GitHub access are available. No test status changed.

## 1. Main workflow — `bale_crm 2`

Live `get_workflow_details` read for workflow `5JoiNHqrA5YFLnYS`:

- Current version: `29891f5a-6702-43e5-a485-e6567da7a465`.
- Updated: `2026-11-08T22:21:06.086Z`.
- 79 nodes; inactive; no active/published version; triggerCount reported as 0.
- Draft contains the `Bale Inbound Webhook` node, configured `POST` with immediate `onReceived` response. n8n reports no authentication required for that webhook.
- No PostgreSQL node is present.
- The direct Bale sender node remains connected downstream of `Response Guard`; its URL configuration contains a secret. Secret value intentionally omitted from this report.
- Product/Service child workflow calls remain in the graph. Trusted context still must be restored after the LLM query-builder boundary; use the saved paired-item evidence from execution 4412 and the Catalog Search design.
- This confirms the workflow remains a draft, not a durable production ingress/outbox implementation.

## 2. Product Indexer — active workflow

Live `get_workflow_details` read for workflow `HWl3w4iMas70Owsq`:

- Current and active version: `9c2e7a59-cdc4-4436-a174-5b5c33d69055`.
- Updated: `2026-10-29T03:09:52.260Z`.
- 13 nodes; active; three trigger nodes.
- Product ingestion, Product Search, and Service Search webhook nodes have no n8n authentication configured in the current draft/active graph.
- The 2026-11-10 live Gateway audit remains authoritative for the remaining behavior: no mandatory trusted root-level `Business_ID` filter and no tenant tag in the existing indexed payload. Do not route multi-tenant traffic through it.
- Preserve the active workflow unchanged until a versioned tenant-aware replacement, cutover, and rollback are approved. Do not delete or mutate the existing shared collections.

## 3. Architecture checkpoint

The documents below are design-only and remain separate boundaries:

1. **Bale receive adapter:** a separate scheduled, database-fenced `getUpdates` poller, with Migration 006 safe-ack state distinct from Migration 003 processing order. It only journals provider updates; the ordered worker dispatches accepted events to the canonical CRM inbox.
2. **Shared CRM/Answer Core:** one channel-neutral core behind separate receive/send adapters, with PostgreSQL as identity, inbox, customer-state/event, lease, and outbox authority. The current 79-node draft is not the implementation of this target.
3. **Catalog Search:** a private internal worker. It derives tenant and active lease from PostgreSQL; the model may provide only a validated domain query/filter. Root-level Qdrant `Business_ID` is mandatory.
4. **Source Snapshot Worker:** scheduled read-only snapshots, one verified source binding at a time. It uses a fixed read-only Google service credential, validates the full snapshot before reconciliation, and never treats an incomplete read as deletion authority. It is separate from Catalog Search.
5. **Qdrant:** derived tenant-aware projection, versioned candidate collections, deterministic composite point IDs, exact readback, and tenant-scoped tombstones only after a complete snapshot. Existing untagged collections remain unchanged.

### 3.1 Source Snapshot resolver contract reconciliation

The static cross-review found that the first snapshot design's caller envelope (`source_binding_id + sync_job_id + requested_mode`) did not match the tentative source-binding resolver (`Business_ID + domain + source_principal_id`). This was corrected in design documents only.

The canonical first-mode worker input is now `sync_job_id + worker_id + lease_generation`. A PostgreSQL-owned `source_sync_jobs` row stores the source binding and mode; the resolver derives Business_ID, domain, source connection and exact workbook/tab from that claimed job. The dedicated `crm_source_reader` capability is separate from customer `crm_runtime`. There is no caller-supplied Business_ID or source binding authority.

See [Source Sync Job and Resolver Contract](PHASE1_SOURCE_SYNC_JOB_AND_RESOLVER_CONTRACT_2026-11-11.md). The M005 matrix now has 20 record classes, including `source_sync_job`; no retention duration, clock start or disposition has been approved. No migration, DB role, table, function or workflow was created.

### 3.2 Migration and source capability consistency review

- The runtime architecture now references `crm_runtime.resolve_source_sync_job(sync_job_id, worker_id, lease_generation)` rather than the obsolete Business_ID-based resolver.
- `crm_source_scheduler` and `crm_source_reader` are separate capabilities. The scheduler enqueues only against a verified binding; the reader is a NOLOGIN group with dedicated LOGIN roles mapped one-to-one in `crm_control.source_reader_workers`, and identity is rechecked against `session_user`. Workflow JSON cannot choose a different worker.
- One `source_sync_job` authorizes exactly one binding and one worker execution; there is no internal multi-binding loop. Source Sync Controller → Worker must use an approved internal Execute Workflow caller policy (`workflowsFromAList` preferred; `workflowsFromSameOwner` only for an explicitly approved single-owner pilot; never `any`/Webhook/MCP fallback).
- The M006 API table now contains one `resolve_provider_poll_failure` contract. It resolves the exact failure, preserves `safe_ack_update_id`, and clears the offset-level hold only when all failures at that offset are resolved.
- Dependency-safe sequence recommendation: M005 retention policy/purge → M006 poll acknowledgement → later source registry/source-sync ledger. This remains **not owner-approved**. M005 policy class keys are logical identifiers, not foreign keys to future operational tables.
- Spec 119 remains frozen; these source-sync and poller implementation details map to the existing B/D/F/G gates and do not add test IDs.

## 4. Current blockers — no owner decision inferred

- Approve source ownership: one workbook per Business_ID (recommended for current schemas) or a shared workbook with authoritative row-level Business_ID.
- Verify the A001 workbook owner, exact physical Product tab `product` and Service tab `Services`, and approve the fixed read-only Google service principal.
- Verify the real Bale bot ID/account and canonical `A001 / bale-primary` mapping; approve existing-stream cursor baseline and receive-mode transition.
- Approve the M005 retention policy record classes, durations, expiry actions, audit metadata, legal-hold and external-copy rules; explicitly approve the M005/M006 sequence.
- Approve the separate disposable PostgreSQL 17 rehearsal target, run the prepared bounded migration/smoke/concurrency/rollback rehearsal there, then provision the least-privilege runtime role/credential. Do not apply migrations to the existing `crm_state` volume.
- Approve the managed-secret/token-proxy boundary and later rotate the embedded Bale token before any release.
- Re-scope F01/F03 only by explicit owner-approved acceptance criteria; do not silently waive them.

## 5. Acceptance and non-actions

- Frozen register: **45 scenarios = 32 PASS_CANDIDATE / 11 BLOCKED / 2 NOT RUN**. T-500 remains frozen. No test IDs or statuses changed.
- Reuse Product source census 4434 and projection fixture 4491 (not a live Sheet projection); reuse Service census 4503 and actual-source projection 4504. Do not rerun the green T-491/T-492 candidates unless a dependency changes.
- No workflow was created, edited, activated, published, or executed during this checkpoint.
- No PostgreSQL, Docker, Google Sheets, Apps Script, Qdrant, Bale API, or real customer data was changed or accessed by a new write.
- No token value or webhook path secret is recorded here.

## 6. Next bounded action

Continue with a final static consistency review of the source-binding, source-snapshot, Catalog Search, and runtime integration contracts. After that, stop at the owner gates above; do not create executable workflow shells, apply database migrations, mutate existing Qdrant collections, or run further tests until the required target and authority decisions are approved.
