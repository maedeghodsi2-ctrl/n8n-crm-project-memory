# Resource Binding / Resolver / Source Sync — Physical Release Plan

> **For agentic workers:** Implement only after Task 0's business/source/credential/M005 gates are satisfied. Use synthetic tenants, a disposable PostgreSQL target and isolated/versioned Qdrant candidate collections. Never modify the existing production products/services collections in this plan.

**Goal:** Implement exact Business-scoped Source Connections and Source Bindings, a server-side Resource Resolver, authenticated worker/source-principal boundaries, one-binding Source Sync Jobs, and tenant-safe Qdrant projection/reconciliation.

**Architecture:** Business Registry provides canonical Business_ID; current approved Behavior Config supplies only domain enablement and logical aliases; Source Connection and Business Source Binding authorize exact resources/operations/fields; Resource Resolver derives tenant/resource only from trusted server context. Scheduled full-snapshot is V1; signed incremental source events remain a separate future mode. Qdrant projection uses mandatory server-derived Business_ID partitioning and deterministic composite point identity.

**Spec:** PHASE1_PHASE4_RESOURCE_BINDING_REGISTRY_RESOLVER_CANONICAL_BASELINE_V1_2026-11-19.md

## Global Constraints

- Package A Business Registry and M005 retention foundation must be approved/implemented in the disposable target before Resource Registry migrations.
- Config current-pointer and enabled-domain contract must be available; Config does not grant source access.
- No use of Business_Config JSON, webhook/body, LLM output, Qdrant filter or workflow name to choose Business_ID, workbook, tab, credential, source principal or collection.
- Source read/write, field read, external-AI, Qdrant projection and provider permission are distinct capabilities.
- Initial source ingestion is scheduled read-only snapshot only. Do not reactivate old unauthenticated Apps Script/Funnel product write path.
- The reader credential is statically attached to its dedicated n8n adapter. No dynamic credential selector or secret/credential ID passed from DB or caller.
- A source sync worker processes one binding per job/execution. Batch size one if a loop is required for resource-locator resolution.
- Incomplete/partial/timeout/403/schema drift/duplicate record ID/failed readback/unknown empty result never triggers Qdrant tombstones/deletes.
- Existing untagged products/services collections and existing indexer/main workflows remain untouched until a separate cutover is approved.
- Do not infer A001 ownership or backfill legacy untagged points to A001 from the hard-coded old workflow constant.
- No live Sheet/customer/price/source row reads, Qdrant writes, credentials/permissions, provider calls, Docker/runtime/workflow changes during this documentation stage.
- No new global T-series test IDs unless an approved acceptance register explicitly adds them.

## Review Focus

1. Config says Product is enabled and source alias exists, but no approved Source Binding exists — result must be not_configured and no source call.
2. A Source Connection or Binding for Business B is referenced under Business A — composite FK/resolver rejects it before I/O.
3. Customer/body/LLM supplies another Business_ID, workbook, tab, principal, credential or Qdrant collection — server ignores/rejects all authority-bearing selections.
4. A valid Source Reader login tries another worker_id/lease_generation or a job's binding/domain/mode differs from the registry — resolver rejects it.
5. A partial snapshot or ambiguous empty result arrives after an earlier full projection — prior projection stays intact; no tombstones/deletes.
6. Two businesses have the same Product_ID/Service_ID — deterministic UUID point identities remain distinct and searches cannot cross tenants.

---

## Task 0: Close source-ownership, connection, credential, schema and policy gates

**Files:**
- Review: Package C canonical Resource Binding baseline.
- Review: Package A Business Registry/M005/M006 canonical baseline.
- Review: Package B Config Revision Engine baseline.
- Review: approved source ownership manifest and exact workbook/tab/schema evidence supplied through the platform's trusted operator process.

**Interfaces:**
- Consumes: canonical Business_IDs, one approved source ownership model, exact resource/headers, field/operation allowlists, static credential/service principal approval, M005 classes/policy values and Qdrant rollout permission.
- Produces: source manifest and implementation gate packet.

- [ ] **Step 1: Verify Package A.** Business Registry and M005 policy namespaces must exist and pass their own isolated release gates. Never build source registry against unregistered tenant strings.
- [ ] **Step 2: Verify Package B.** Config current pointer and versioned Enabled_Domains/Data_Sources logical alias contracts must be approved, even if the Sheet mirror is not yet enabled.
- [ ] **Step 3: Approve source ownership model.** Choose separate workbook per Business (recommended/current source-compatible) or shared workbook with authoritative row-level Business_ID. Existing Product/Services schemas do not have a Business_ID column; no shared-workbook tenant assumption is allowed.
- [ ] **Step 4: Provide exact source resource manifest.** For every source: canonical Business_ID, external workbook/document ID, exact tab ID/name, header/schema fingerprint, stable record-ID field, source account/principal, domain and proposed allowlisted fields/filters.
- [ ] **Step 5: Verify static credential model.** Approve the exact read-only Google service account, Drive ACL for only registered workbooks, n8n node credential owner and operational revocation process. If separate OAuth per business is required, approve fixed-credential adapters or a credential broker; do not accept runtime credential ID selection.
- [ ] **Step 6: Approve M005 classes.** Confirm positive duration, clock start, expiry/disposition, retained metadata and holds for source_binding_audit, source_event_receipt, source_sync_job and catalog_projection_content.
- [ ] **Step 7: Approve Qdrant candidate design.** Confirm current live version/collection/payload/index configuration through a separately approved read-only audit, target collection names/versions, stable UUID strategy, payload index capability and rollback. Historical 1.18.2/20/50 point counts are not a fresh live audit.
- [ ] **Step 8: Freeze capability matrix.** Exact roles/functions, field/filter/operation read allowlists, source-principal authentication and External-AI/Qdrant policy. If any gate is missing, keep bindings disabled and stop before DDL/I/O.

## Task 1: Author Source Connection, Source Binding and principal metadata schema

**Files:**
- Create: approved additive Source Registry migration after Package A/M005 (exact migration ID/file name OPEN).
- Create: matching guarded rollback.
- Test: connection/binding tenant FK and allowlist fixtures.

**Interfaces:**
- Consumes: Business Registry, approved source/resource manifest, source account verification and M005 policy.
- Produces: source_connections, business_source_bindings, source_principals (for later signed event mode) and bounded audit records.

- [ ] **Step 1: Write failing synthetic SQL fixtures first.** Cover missing Business_ID, binding to another Business's connection, duplicate active domain/operation binding, invalid schema version, unknown source field and principal mismatch.
- [ ] **Step 2: Create Source Connection record.** Bind exact Business_ID, provider/source type, external resource ID, verified principal reference, static credential-binding mode, verifier/evidence/effective time and status. No raw secrets, tokens or n8n credential IDs.
- [ ] **Step 3: Create Source Binding record.** Link by composite tenant-safe FK to the same Business_ID connection; store logical domain, exact physical tab, record-ID field, source schema/version/fingerprint, field-map version, operation allowlist, field/filter allowlists, max rows/pagination and empty-source policy.
- [ ] **Step 4: Add exact uniqueness/state rules.** V1 supports one active binding per Business_ID + logical domain + approved operation/resource scope. Multiple branches/per-item matrices require a later explicit schema.
- [ ] **Step 5: Keep read/write/external-AI separate.** V1 scheduled source adapter is read-only. Any source write or field disclosure to external AI needs separate exact approval and cannot be inherited from the Binding.
- [ ] **Step 6: Create source-principal registry only for authenticated future event mode.** Bind a principal to exact Business_ID + domain + Source_Connection_ID; opaque key ID and secret reference only. No HMAC secret itself.
- [ ] **Step 7: Apply fixed table-to-class M005 assignments** (source_binding_audit and any source-principal/event audit class as approved) with same Business_ID composite FK.
- [ ] **Step 8: Add revocation/suspension history.** Disable/revoke exact connection/binding and fence future operations; retain audit according to approved policy.
- [ ] **Step 9: Run FK/uniqueness/least-privilege tests** and guarded rollback in the disposable PostgreSQL target.

## Task 2: Implement customer-triggered Resource Resolver and bounded API

**Files:**
- Add exact reviewed database API signatures to the approved source-registry migration.
- Test: tenant/domain/operation/field/filter negative and positive fixtures.

**Interfaces:**
- Consumes: trusted accepted inbound/response batch/worker/lease context, pinned Config revision and a logical domain/operation request.
- Produces: allowed / denied / not_configured / invalid_binding / source_unavailable / review_required + bounded non-secret resource capability.

- [ ] **Step 1: Write failing tests** for caller Business_ID spoofing, caller workbook/tab/credential/principal/collection input and missing binding.
- [ ] **Step 2: Validate trusted context.** Verify inbound belongs to verified channel-account/deployment Business_ID; response batch/worker/lease generation is active. Never accept tenant authority from request body.
- [ ] **Step 3: Resolve pinned Config.** Domain must be enabled in the approved Config revision; Data_Sources alias, if present, is used only as a logical mapping hint.
- [ ] **Step 4: Resolve exact Source Binding.** Must match trusted Business_ID + logical domain + operation, active validity, verified connection, exact schema and field/filter allowlist.
- [ ] **Step 5: Return bounded non-secret locator metadata only** to the trusted Source Reader/Search adapter. Do not return credential ID/token/OAuth/HMAC secret/secret manager material.
- [ ] **Step 6: Keep customer identity and source resolver separate.** Existing read_customer_state_for_inbound remains the customer conversation identity resolver; Source Binding resolver does not create or replace customer identity.
- [ ] **Step 7: Verify status distinctions.** Missing binding = not_configured; denied field = denied; inconsistent tenant/connection = invalid_binding or review_required; transport error = source_unavailable; no empty-success fallback.
- [ ] **Step 8: Verify exact runtime grants.** Catalog Search and Source Reader can call only the approved resolver functions; no direct registry/source table SELECT/DML.

## Task 3: Implement Source Sync Job, Scheduler/Reader identity and snapshot worker

**Files:**
- Add source_sync_jobs, source_reader_workers and exact function API to the approved additive migration.
- Test: one-binding claim/reclaim/lease fencing and job idempotency fixtures.

**Interfaces:**
- Consumes: approved Source_Binding_ID, approved sync mode, scheduler idempotency/approval reference, registered Reader login.
- Produces: one binding-scoped Source Sync Job, leased Resource Resolver output and bounded source snapshot result.

- [ ] **Step 1: Write failing worker security tests** for missing login mapping, shared login impersonation, stale worker ID, stale lease generation, expired lease and second nonterminal job for same binding.
- [ ] **Step 2: Create Source Sync Job.** One source_binding_id, server-stored snapshot/reconcile mode, state, attempt count, worker lease/generation, timestamps, approval refs, schema/source/snapshot hashes, counts and sanitized diagnostic code only.
- [ ] **Step 3: Create crm_source_scheduler NOLOGIN group + dedicated login.** Scheduler can enqueue only an already verified binding with idempotency and required approval. It cannot resolve workbook/tab or read source.
- [ ] **Step 4: Create crm_source_reader NOLOGIN group + separate dedicated login(s).** Map each login through session_user to exactly one enabled worker_id; function checks mapping on every claim/resolve/finish/fail.
- [ ] **Step 5: Implement claim/resolve/record/finish/fail API.** Reader receives sync_job_id + mapped worker_id + lease_generation; server derives Business_ID/domain/binding/resource/schema/record-ID/field allowlist.
- [ ] **Step 6: Ensure one binding per execution.** No multi-binding job list. If workflow loops over jobs, process batch size 1; resource-locator resolution must bind one workbook/tab per execution operation.
- [ ] **Step 7: Attach Google credential statically** to dedicated Source Snapshot Worker; verify the Drive ACL contains only approved registered resources. Do not dynamically switch credentials by item.
- [ ] **Step 8: Implement bounded snapshot read/validation.** Exact headers/schema/pagination/row limit/types/unique non-empty record IDs/fingerprints; zero rows require approved empty policy or human confirmation.
- [ ] **Step 9: Store result metadata only.** No raw Sheet row, customer content, credential, token, full HTTP response or arbitrary source diagnostic.
- [ ] **Step 10: Verify retry/reclaim semantics.** Transient read error retryable; schema drift, duplicate IDs, wrong binding or ambiguous readback review_required; neither allows deletes.

## Task 4: Implement tenant-safe Qdrant projection candidate in isolated/versioned collections

**Files:**
- Create/update only isolated candidate n8n workflows after the registry and Qdrant gates.
- Create isolated versioned candidate collections (exact target names approved at Task 0).
- Test: same-source-ID tenant isolation, exact search, read-back, idempotent upsert and scoped delete.

**Interfaces:**
- Consumes: one complete, validated, binding-scoped source snapshot plus trusted Business_ID/domain.
- Produces: deterministic tenant point IDs and candidate payload projection in a versioned Qdrant collection.

- [ ] **Step 1: Write failing tenant tests first.** Business A and B share local ID; missing tenant; caller tenant spoof; cross-tenant upsert/update/delete; missing payload tenant on response.
- [ ] **Step 2: Build isolated candidate collection(s).** Verify actual Qdrant version, vector dimensions/distance and payload index support. Add root Business_ID keyword tenant index with is_tenant=true if supported.
- [ ] **Step 3: Define point identity.** Deterministic UUID over Business_ID + Domain + Source_Record_ID; raw Product_ID/Service_ID remains payload only.
- [ ] **Step 4: Construct payload.** Root Business_ID and Source_Domain are server-derived; Source_Record_ID exact; metadata fields are allowlisted; provenance/schema version/fingerprint are bounded.
- [ ] **Step 5: Enforce tenant predicate on every operation.** Search/Query/Scroll/recommendation/upsert selection/update/delete require trusted Business_ID in mandatory server-side condition; caller/model filters may only narrow.
- [ ] **Step 6: Verify read-back.** Every new/changed point matches exact Business_ID, Domain, Source_Record_ID, schema version and projection fingerprint before job completion.
- [ ] **Step 7: Keep exact technical attributes domain-configured.** Product extraction can use deterministic configured fields/rules; Service Specification remains exact generic source field. Unknown/ambiguous never count as exact matches. No model guess at indexing time.
- [ ] **Step 8: Prove same-ID cross-tenant separation, replay upsert idempotency, exact filter and tenant-scoped deletion** in temporary collections only.
- [ ] **Step 9: Remove only the exact temporary candidate collection created by this plan** and read back removal. Do not delete old/orphan candidate collections with unknown ownership.

## Task 5: Full snapshot reconcile / source revocation / external projection delete

**Files:**
- Test: snapshot complete/incomplete/empty/duplicate/schema-drift fixtures.
- Test: exact tenant scoped external projection deletion/reconcile task.
- Retention class references: source_sync_job, source_binding_audit, source_event_receipt, catalog_projection_content.

**Interfaces:**
- Consumes: complete source manifest + prior tenant/domain point census + approved empty-source/retention policy.
- Produces: idempotent changed/new upsert list and safe tombstone/delete plan for that exact tenant/domain/binding.

- [ ] **Step 1: Prove entire source snapshot completion** including pagination/read status/header/schema/row limit and unique stable IDs.
- [ ] **Step 2: Compute fingerprints** over canonical normalized allowlisted fields and schema version; row numbers never used as identity.
- [ ] **Step 3: Compare only against points for the same Business_ID + Domain + Source Connection/Binding.**
- [ ] **Step 4: If any incompleteness/error/duplicate/schema drift/unknown zero-row condition occurs, retain existing projection and mark retryable/review_required. No tombstones or partial deletion.**
- [ ] **Step 5: Only after complete snapshot and exact point read-back, create bounded tenant-scoped tombstones/deletes** for confirmed missing source IDs.
- [ ] **Step 6: Source revocation/offboarding/retention expiry enqueues an external projection-delete/reconcile job.** PostgreSQL M005 purge does not directly erase Qdrant content.
- [ ] **Step 7: Enforce M005 catalog_projection_content policy** for projection payload; do not infer Qdrant retention or delete rights from source-binding state.
- [ ] **Step 8: Keep incremental signed events disabled.** Do not enable Apps Script/webhook ingress until principal signature/replay/source revision contract has its own approved physical tests.

## Task 6: Release rehearsal, cutover and checkpoint

**Files:**
- Update: migration manifest/rollback/CI only as a coherent package.
- Update: Source Reader and Catalog Search candidate adapters only after integrated tests.
- Update: CURRENT_STATE.md / NEXT_ACTION.md / release report.

- [ ] **Step 1: Run all database schema/role/FK/API tests** on disposable PostgreSQL after Package A and M005 are installed.
- [ ] **Step 2: Run two-tenant isolated Qdrant tests** with same source IDs and exact readback.
- [ ] **Step 3: Run Source Sync Job lease/concurrency/replay tests** with two registered reader sessions.
- [ ] **Step 4: Verify no credential IDs/secrets/source row data enter workflow execution outputs/logs.**
- [ ] **Step 5: Reconcile per-tenant source counts, stable IDs, fingerprints and candidate point counts.**
- [ ] **Step 6: Produce a rollback-ready cutover plan.** Old untagged collections remain unchanged until Business ownership/reindex counts/route switch/rollback are approved.
- [ ] **Step 7: Switch the actual search/indexer path only in a separately approved deployment task** after candidate PASS, route atomicity and rollback are proven. This plan does not activate production workflows.
- [ ] **Step 8: Record results separately:** schema, role/permission, source read, Qdrant candidate, concurrency, rollback and actual runtime integration. Do not combine into one PASS badge.
- [ ] **Step 9: Stop.** No Provider/Bale/SMS send path is part of this package.

---

## Out of scope

- Business Registry/M005/M006 physical implementation (Package A plan).
- Business Config Revision Engine (Package B plan).
- Real source-row/customer/price reads until fresh resource ownership, connectivity and permissions are separately approved.
- Production Product/Service Indexer or main Gateway workflow modification/activation.
- Existing production products/services Qdrant collection mutation, untagged-point migration or deletion.
- Authenticated Apps Script/HMAC incremental event mode; separate future package.
- External-AI/source row disclosure, provider/Bale/SMS send/receive, credential rotation, Docker/deployment changes or live runtime release.

**Execution gate:** Task 0 is not yet satisfied. No Resource Registry DDL, Source Reader credential, source binding, Qdrant collection or runtime integration should start based on this plan alone.


## Dependency correction — C1 provisioning versus C2 runtime

Separate Resource Registry provisioning from source-runtime enablement:

- C1 may create Source Connection/Binding rows in PENDING_VERIFICATION/disabled state after Package A/M005, an approved exact source-owner manifest and explicit source Read permission. A restricted authenticated platform-verifier path may confirm the exact resource/schema/price field. It is not a customer resolver, normal Scheduler/Reader job, LLM path or Qdrant projection.
- The customer Resource Resolver and C2 Source Sync Job/Reader require a valid pinned current Config revision with the relevant domain enabled, exact verified/active Binding, and all field/operation/External-AI/Qdrant permissions.
- Because Price_Currency_Unit was last verified required/non-nullable, no real Config revision should be treated as active/price-ready with a placeholder/null value. Complete Package D money-unit profile/evidence/price-aware Guard before real Config activation. See PHASE1_PHASE4_MONEY_UNIT_PROFILE_PRICE_EVIDENCE_AND_GUARD_CANONICAL_BASELINE_V1_2026-11-19.md and docs/superpowers/plans/2026-11-19-money-unit-profile-price-evidence-guard-release-plan.md.

If restricted operator verification is not approved, C1 remains pending; do not bypass the gate through a normal Source Reader execution.
