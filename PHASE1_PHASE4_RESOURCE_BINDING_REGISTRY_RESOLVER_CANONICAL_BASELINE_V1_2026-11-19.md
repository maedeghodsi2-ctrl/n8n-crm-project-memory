# Phase 1 + Phase 4 — Resource Binding Registry and Source Resolver Baseline v1

**Date:** 2026-11-19  
**Status:** CONSOLIDATED ENGINEERING BASELINE — LOGICAL CONTRACT COMPLETE; PHYSICAL REGISTRY / PRINCIPALS / CREDENTIALS / PERMISSIONS / QDRANT CUTOVER REMAIN GATED  
**Scope:** Source Connection, Business Source Binding, source-principal authentication, server-side Resource Resolver, Source Sync Job/Scheduler/Reader, Qdrant tenant projection and fail-closed reconciliation.  
**Authority:** PHASE1_PHASE4_CANONICAL_SHARED_RUNTIME_CONTRACT_V1_FINAL_2026-11-18.md, Package A Business Registry/M005/M006 baseline, and the accepted Phase 1 source-boundary contracts.

> This document is the canonical Package C design baseline. It does not authorize any source read/write, credential assignment, source principal, PostgreSQL migration/role/grant, Sheet permission, Qdrant collection/point change, n8n workflow change or provider event ingress.

---

## 1. Executive decision

Keep four logically separate objects:

1. **Business Identity / Deployment Context** — canonical Business_ID from the Business Registry and trusted verified channel/deployment binding.
2. **Business Config Snapshot** — versioned business intent: enabled feature domains, domain behavior and logical source aliases. It is not a resource locator or permission grant.
3. **Source Connection** — one Business-scoped external source resource + connection/provider principal metadata, verified through a trusted operator process. It is not itself a grant to every domain/field.
4. **Business Source Binding** — exact Business_ID + logical domain + source connection + physical workbook/document/tab + record-ID field + schema/field-map version + allowlisted operations/fields/filters + verification/effective state.

The **Resource Resolver** is the only operation that turns a logical domain/operation request into one exact allowed source capability. It derives tenant and source resource from trusted server-side context and active Registry records; caller/LLM/Config values never choose a workbook, tab, credential, source principal, Qdrant collection or permission.

Use separate resolvers for:
- customer-triggered Catalog Search (trusted accepted inbound + response-batch/worker lease context);
- scheduled full-snapshot source ingestion (DB-owned one-binding Source Sync Job + registered Source Reader login/lease);
- optional future signed incremental-source events (authenticated source principal + event receipt). This third path is not needed for the first read-only snapshot mode.

Never reuse the Customer Identity resolver as a source locator resolver, and never use a Source Sync worker identity as proof of customer identity.

## 2. Authority planes and invariants

| Plane | Authority | Does not grant |
|---|---|---|
| Business Registry | Business_ID existence, immutability and Business_Status | Google/Qdrant access, channel verification, Config activation |
| Behavior Config | enabled domains, business preferences, logical aliases, declared field/relation mappings | workbook/tab, principal, credential, read/write, External-AI, Qdrant or provider permission |
| Source Connection | verified external resource/account connection for one Business scope | every domain/field read/write permission |
| Source Binding | exact resource + domain + operation/field/filter contract | tenant issuance, consent or provider/send entitlement |
| Source Principal | authenticated source-change caller for one bound source scope | customer identity, arbitrary Business_ID or resource selection |
| Source Sync Job | one approved binding/mode and one fenced reader execution | caller-selected binding/domain/resource/Qdrant collection |
| Deployment Manifest | dedicated per-Business workflow bundle/template context | resource permission merely by workflow ID/name |

Security controls are independent:
- Business enabled/active, connection verified, binding enabled, principal verified, operation allowed, field allowed, External-AI allowed, Qdrant permission and Provider/send permission are separate checks.
- A Crosswalk MAPPED label, Data_Dictionary ACTIVE label, non-empty Sheet cell, successful source read or Config enabled domain does not grant access.
- Default field permissions are denied; no blanket Read/Write/External-AI.
- Source data from one Business_ID must never be visible in another Business_ID's retrieval evidence, Qdrant projection or Answer Core context.
- Business_ID in a source row is only a consistency check where an approved shared-workbook row-tenant contract exists. Otherwise tenant identity comes from the trusted registered connection/binding scope.
- No source locator/credential or raw provider secret is exposed to the LLM.

## 3. Source Connection versus Business Source Binding

### 3.1 Source Connection — external resource and provider relationship

Candidate logical object: one verified connection record for a Business_ID and an external resource/principal boundary.

Minimum logical metadata:
- immutable Source_Connection_ID;
- canonical Business_ID FK to Business Registry;
- source system/provider key (for example Google Sheets);
- external resource ID (spreadsheet/document ID) and resource type;
- verified source account/principal reference and verification evidence reference;
- credential_binding_mode (for example centrally attached static integration credential, dedicated fixed adapter credential, or separately approved credential broker);
- opaque administrative secret/credential reference only when strictly needed for governance audit; never raw OAuth access/refresh token, password, HMAC secret or n8n credential ID selector;
- connection verification result, verifier/time, effective dates, status and revocation audit reference.

The Source Connection proves that a controlled integration principal can reach this external resource and that the platform has approved the resource relationship. It does not grant every domain or field in the workbook.

Do not use a generic Google service account as if it provided cryptographic per-tenant OAuth isolation. A centrally attached service credential can be a controlled integration identity that has access to multiple registered workbooks. Drive ACLs must constrain the account to approved resources, and server-side Business_ID/Binding authorization must still run on every operation. If independent tenant OAuth isolation is required, use a separate fixed-credential adapter/workflow for that principal or an owner-approved secret-manager credential broker exposing a narrow source-read API. Never dynamically select an arbitrary n8n credential ID from a row, JSON, caller or model output.

### 3.2 Business Source Binding — exact domain resource contract

Candidate logical object: one binding for a Business_ID + logical domain + operation/resource schema.

Minimum fields:
- Source_Binding_ID, Business_ID;
- logical domain key from the platform-owned domain catalogue (Product, Service, CRM, etc.);
- Source_Connection_ID, with a composite FK/constraint ensuring the connection belongs to the same Business_ID;
- external resource identity inherited from the verified Source Connection;
- exact tab/sheet/document child locator (stable tab ID preferred after verification; exact tab name allowed only if the contract explicitly requires it);
- record-ID field key and exact source schema version/fingerprint;
- canonical schema/domain version and allowlisted field-map version;
- allowed operation keys (initial V1 is read-only snapshot/read; writes are excluded until separately approved);
- allowed field keys and allowed filter keys, separately maintained;
- maximum page/row count, pagination mode and completeness policy;
- empty-source policy (not assumed allowed);
- source mode: snapshot/reconcile; optional incremental event mode remains disabled until its separate principal contract is approved;
- verification evidence, verified_by/at, effective interval, enabled/disabled/revoked state and lifecycle audit.

Uniqueness should ensure one active binding per Business_ID + logical domain + approved operation/resource scope for V1. Multiple connections, branches or per-item bindings require an explicit later schema design; do not build a speculative matrix now.

The physical field names, enum values and exact uniqueness shape remain OPEN pending approved PostgreSQL schema and current exact source inventory. The logical constraints above are the contract.

### 3.3 Source alias resolution

Data_Sources_JSON, where retained, carries only logical names/aliases required by the legacy/config consumer, e.g. logical product_primary → source label product. It cannot carry:
- spreadsheet/document ID;
- tab ID/name used as a physical locator;
- Drive URL;
- source principal ID;
- n8n credential name/ID;
- OAuth/HMAC secret reference;
- allowed-field or filter list;
- read/write mode;
- Qdrant collection name, URL or tenant filter;
- source permission/approval flags.

The alias is resolved by the Config Schema + Resource Resolver to a verified binding. Exact alias-to-binding mappings are approved data, not fuzzy runtime discovery. No case-insensitive/fuzzy matching of Product/product/Products or Service/Services is permitted unless the schema mapping explicitly records the physical resource and exact identity. A display label is not a tab locator.

## 4. Resolver input, trust derivation and result

### 4.1 Customer-triggered Catalog Search

The caller is a trusted internal Answer Core sidecar downstream from an accepted inbound message. Resolver input may contain only:
- accepted inbound / response batch / worker / lease generation references;
- logical domain key;
- approved operation key (search/read);
- normalized filters using allowlisted canonical filter keys;
- requested source/canonical field keys from the approved schema.

It does not accept a free Business_ID, source_binding_id, workbook/tab, credential, principal, collection, unrestricted query endpoint or permission claim from the request.

Tenant is derived from the accepted inbound and verified channel-account/deployment binding inside the trusted server/database boundary. The resolver independently validates:
1. accepted inbound belongs to the verified channel account and canonical Business_ID;
2. response batch/worker/lease generation is the exact active claim;
3. Business lifecycle permits the operation;
4. Config revision is current, pinned and effective; requested domain is enabled/configured;
5. exact Source Binding belongs to the same Business_ID/domain and is enabled/verified/effective;
6. connection/principal/resource is independently verified;
7. operation is explicitly allowed and all requested fields/filters are allowlisted;
8. any required External-AI/Qdrant projection permission is independently approved for the selected purpose.

The existing Phase 1 read_customer_state_for_inbound function is the customer/conversation identity resolver. It resolves canonical Business_ID/Customer_ID/state under an accepted inbound and active claim; it is not a Google Sheets locator resolver. Do not use it as a substitute for Source Binding authorization. The Resource Resolver uses trusted execution context from the parent sidecar; tenant selection never comes from body/LLM.

### 4.2 Scheduled source snapshot

The only approved first ingestion mode in the reviewed source design is scheduled, read-only snapshot/reconciliation. A PostgreSQL-owned Source Sync Job is the authority for which binding/tenant/domain/mode is read.

- Exactly one Source Sync Job references exactly one Source_Binding_ID.
- Job stores approved sync mode/status/lease/generation and bounded scheduling/approval references.
- Scheduler can enqueue only an already approved binding (by opaque binding reference), request key and approved mode; PostgreSQL validates the binding and derives Business_ID/domain/connection.
- Worker receives only sync_job_id, login-mapped worker_id and lease_generation.
- Resolver takes no Business_ID, domain, Source_Connection_ID, workbook/tab, source principal, credential, Qdrant collection or sync mode argument.
- Resolver locks the exact job/binding/connection rows, verifies login/lease generation/expiry/status, then derives Business_ID/domain/resource/schema/record-ID/field map and snapshot policies from trusted records.
- One job/one binding per worker execution. Do not pass a multi-binding list or run a cross-tenant loop inside one job.

### 4.3 Future authenticated incremental source events

This is a later, separate capability; no Apps Script/webhook path is enabled by this baseline.

Required sequence:
1. Capture canonical raw request bytes or an explicitly defined canonical serialization.
2. Verify HMAC-SHA256 (or an owner-approved signed scheme), timestamp window, nonce/replay policy and key ID before any source lookup.
3. Resolve source principal by authenticated key ID; caller cannot select Business_ID/domain/connection/binding.
4. Verify principal is bound to exactly one Business_ID + domain + connection.
5. Atomically deduplicate source event/nonce and validate request fingerprint.
6. Treat event body as a stable local record ID/source-revision hint only.
7. Fetch the authoritative current source row through the fixed reader credential and exact bound resource.
8. Compare source revision/fingerprint; stale/duplicate event must not overwrite newer projection.
9. Record bounded outcome/read-back metadata; no raw row, signature, token or full webhook body in the event ledger.

Source Principal is independent of customer/channel identity. Product permission does not imply Service permission.

### 4.4 Bounded result taxonomy

The resolver returns one of these bounded categories (exact physical enum/code remains subject to schema approval):

| Result | Meaning | Caller behavior |
|---|---|---|
| allowed | Exact active verified connection+binding+operation+fields resolved | Proceed with this exact capability only |
| denied | Binding exists but operation/field/filter/principal is not authorized | Do not retry with a different source |
| not_configured | No binding exists for trusted Business_ID + logical domain + operation | Do not treat enabled domain as available |
| invalid_binding | Binding/connection/schema/resource/tenant relationship is inconsistent | Fail closed; review |
| source_unavailable | Authorized source transport/permission/service is unavailable | Keep separate from empty successful search; retry only under bounded retry policy |
| review_required | Tenant/source/principal/schema/ownership is ambiguous or conflicting | Hold for operator review |

Missing binding is never returned as an empty successful search. A DNS error, timeout, 403, partial pagination, stale schema or failed read-back is not a zero-row source.

## 5. Authenticated worker, credential and least-privilege boundaries

### 5.1 Source Scheduler / Source Reader split

Use two distinct capabilities and credentials:

- **crm_source_scheduler**: may enqueue a sync job for an already verified binding with idempotency key and any required approval reference. It cannot resolve workbook/tab locators, read source rows, obtain credentials or write Qdrant.
- **crm_source_reader**: NOLOGIN group role with exact claim/resolve/record/finish/fail function grants. Dedicated LOGIN worker principal(s) belong to this group. Each active reader login maps to exactly one enabled worker_id in a server-controlled worker registry; resolver derives identity from PostgreSQL session_user and verifies every operation. Workflow JSON cannot choose another worker ID.

A source Reader is not crm_runtime or crm_migrator and cannot read customer state, claim customer conversations, provider inbox/outbox or administer Config/Business lifecycle. Scheduler and reader must not share a broadly privileged credential.

### 5.2 Google Sheets n8n credential boundary

n8n Google Sheets nodes hold a credential object statically in node/workflow configuration; a DB-returned credential ID is not a safe arbitrary runtime credential selector.

Recommended initial integration:
- one owner-approved, centrally managed, static, read-only Google service-account credential attached to a dedicated Source Snapshot Worker;
- Source Binding controls exact workbook/document ID, tab ID and field allowlist for that worker;
- Google Drive sharing grants the service principal only the approved registered source workbooks;
- no secret/token/credential ID appears in Business Config JSON, a Sheet row, webhook body, model prompt or workflow item;
- process one binding per execution iteration (batch size 1), then read that exact workbook/tab; do not feed multiple tenant resource IDs into one Google Sheets node and assume it selects one per item.

This central credential is a trusted integration identity, not cryptographic per-tenant OAuth isolation. If the business requires independent OAuth:
1. use a fixed-credential adapter/workflow for the approved principal; or
2. use an owner-approved secret-manager broker that exposes only a narrow source-read API scoped to a verified Source_Connection_ID.

Do not use crm_app superuser/bootstrap credentials. The Source Reader should use only the exact dedicated login/function capability after Package A database and role setup is approved.

### 5.3 Source Principal secret handling

For future incremental event mode:
- store only opaque key ID and non-secret secret reference in registry;
- HMAC key itself remains in approved secret manager / n8n credential boundary;
- verify signature/timestamp/nonce before source lookup;
- unique source principal + nonce/event key and record/revision/operation key enforce idempotency where the source revision guarantees support it;
- no raw signature, HMAC secret, access token or full webhook body in the registry/event ledger.

## 6. Qdrant tenant projection contract

The Resource Registry authorizes a source; the Qdrant projection adapter is a separate capability. It must not expose arbitrary collection names/URLs to Config, caller or LLM.

### 6.1 Tenant identity and point identity

For the long tail of small/similarly sized businesses, the reviewed Qdrant design recommends shared versioned products/services collections with strict payload tenant partitioning:
- every point carries root-level payload.Business_ID, injected from trusted registry/context, never nested only under source metadata;
- create a Qdrant keyword payload index on Business_ID with is_tenant=true where supported by the approved Qdrant version;
- every Search, Query, Scroll, recommendation lookup, update/upsert selection and Delete applies a mandatory server-side Business_ID must predicate;
- verify every returned point's root-level Business_ID again before passing evidence to Answer Core;
- tenant field omission or mismatch blocks read/write/delete; never issue unscoped shared-collection query;
- Qdrant tenant index improves isolation/performance but is not by itself application authorization.

Point identity is deterministic over composite Business_ID + Domain + Source_Record_ID (recommended UUIDv5 or equivalent stable collision-resistant mapping). Do not use raw Product_ID/Service_ID as shared point IDs. Same local ID in another tenant must resolve to a different point. Keep original source ID as payload for evidence and joins.

### 6.2 Source projection payload

A point may contain:
- root Business_ID and fixed Source_Domain (server derived);
- Source_Record_ID (exact source local record key);
- source schema/version and allowed-field fingerprint/provenance;
- metadata containing only allowlisted source fields;
- exact technical attributes and provenance as a separate bounded projection where a domain schema requires it.

Do not hard-code automotive-only fields globally. Business/domain configuration may select deterministic technical attribute specifications, but indexer/ingestion settings have their own technical owner/schema. Unknown or ambiguous extracted attributes remain unknown/ambiguous, not exact match. Explicit source values take priority over derived values; if multiple candidates conflict, no exact-attribute filter is applied. Service Specification remains a generic source field; do not relabel every specification as viscosity grade.

### 6.3 Search and evidence

- Search must use trusted Business_ID predicate plus exact allowed structured filters.
- Caller/LLM filters may only narrow results within a pre-approved field/operator allowlist; cannot remove tenant predicate or query another tenant.
- Verify every response root-level Business_ID and exact source_record_id/schema/binding evidence before constructing the Source Evidence Set.
- Exact technical-attribute request returns only exact indexed values; no silent semantic fallback when explicit exact match is absent. Unknown/ambiguous values are not exact.
- CRM lookup uses the separately authorized Business_ID + User_ID/Customer_ID scope; it is not the product/service source resolver.

## 7. Full-snapshot and tombstone/delete safety

The first accepted snapshot mode is read-only from the source. Qdrant writes are a separate platform projection operation.

For each Source Sync Job:
1. Resolve one exact approved binding and one tenant/domain.
2. Read only the registered workbook/tab using the static Source Reader credential.
3. Validate exact header/schema fingerprint, pagination completion, row limit, unique non-empty record IDs, field types, null policy and source-to-canonical field map.
4. Normalize only under the approved deterministic schema; calculate SHA-256 row fingerprints over canonical JSON of allowlisted fields. Row number is a locator, never identity.
5. If any page/read/permission/header/schema/type/duplicate-ID/timeout/zero-row policy check fails, mark retryable or review_required and retain prior Qdrant projection. No delete/tombstone.
6. For complete validated snapshot, create deterministic UUID point ID from Business_ID+domain+record ID; upsert changed/new records; exact unchanged fingerprint avoids re-embedding where approved.
7. Read back every changed point and verify tenant, source ID, schema version and projection fingerprint.
8. Only after full snapshot success and exact read-back may missing IDs become tenant-scoped tombstones/deletes for that binding. Never delete another tenant's identical local ID.
9. Store bounded counts/hashes/schema/profile identifiers and safe diagnostics in Source Sync Job; never raw sheet rows, customer content, credentials or full webhook bodies in job records or n8n execution metadata.

An empty source is not a successful empty catalog by default. Require an approved empty-catalog policy or separate operator confirmation. A header-only result, 403, timeout, partial page or schema mismatch is UNKNOWN/FAILED, never empty.

Incremental delete event, when separately approved, is only a hint. Fetch/verify authoritative current source state or signed delete revision and then remove the exact composite point ID under exact tenant predicate. A bare action=delete body is insufficient.

### 7.1 External projection deletion

PostgreSQL M005 cannot delete Qdrant content directly. Source-row deletion, source-connection revocation, Business offboarding or retention expiry must enqueue a bounded tenant-scoped projection-delete/reconcile job. Keep tombstone/hash/audit reference only for the policy-approved period; remove deleted text/vector payload at the required source-data lifecycle point. The class catalog already contains candidate Business scopes source_binding_audit, source_sync_job, source_event_receipt and catalog_projection_content; durations/clock/disposition remain M005 decisions. Do not invent a new Source-specific retention namespace unless the canonical catalog is formally extended.

## 8. Source ownership, existing Phase 1 evidence and safe cutover

### 8.1 A001 is a candidate, not an approved binding

Prior read-only evidence observed the A001 Business_Config_Master row with logical aliases Product/Service/CRM. Product tab is physically lowercase product; Service tab is physically Services. Product source had 20 rows and 9 headers, Service had 50 rows and 12 headers; neither source tab contained Business_ID. These are historical audits, not proof of current ownership or current live rows.

The proposed initial model is:
- one A001 Business_ID → one independently verified workbook/source connection;
- separate exact Product(product) and Service(Services) bindings;
- CRM remains separate/read-only until its own identity/source migration is approved.

Do not backfill untagged Qdrant points or current collection rows to A001 from the old hard-coded workflow constant. The source ownership model still must be approved: separate workbook per business (recommended and compatible with current sources), or shared workbook with authoritative Business_ID per row (not supported by current Product/Services schemas).

### 8.2 Current integration limitations

The existing Product Indexer webhook has no proven authenticated source-principal boundary and writes legacy untagged points using raw Product_ID. The existing Service Indexer was a separate inactive manual full-sheet candidate using raw Service_ID. Product and Service ingestion modes differ; both need a tenant-aware common projection contract but independently authorized source adapters.

Prior T491/T492 evidence:
- isolated Product projection candidate 4491 passed its candidate assertions but used source-shaped fixtures matching prior read-only census, not a full live Source-to-Qdrant read;
- Service candidate 4504 read the actual Services Sheet (50 rows plus synthetic duplicate tenant) and passed candidate assertions;
- temporary candidate collections were removed and read-back verified.
- T-491 tenant-safe production implementation remains FAIL/OPEN. T-492 exact-attribute candidate evidence is not proof of active main/indexer integration.

Historical read-only Qdrant audit found current products/services collections with 20/50 points, Qdrant 1.18.2, empty payload schema/no Business_ID tenant index. Do not treat this historical read as a fresh live audit and do not mutate existing shared collections while preparing this design.

### 8.3 Cutover requirements

- Verify exact source owner/principal, workbook ID, tab ID, headers, schema version, field map and allowed rows before activating binding.
- Keep binding disabled until verified evidence and M005 source_binding_audit policy exist.
- Create versioned tenant-aware Qdrant candidate collections only after the source bindings and per-tenant full source census are approved.
- Reindex every tenant with deterministic composite point IDs; compare tenant counts, source IDs, fingerprints, attributes and exact read-back.
- Run cross-tenant same-ID positive/negative tests, missing-tenant, spoofed-tenant, update/delete isolation, idempotent upsert/replay and incomplete-snapshot no-delete tests.
- Switch search/indexer route atomically only after candidate PASS and rollback route is verified.
- Keep old untagged collections/workflows read-only or quarantined until ownership is proven; do not delete them as part of this design.

## 9. Bounded acceptance plan after physical approval

These are Package C test scenarios, not new global T-series IDs and not existing PASS evidence.

1. Config enabled domain but no binding → not_configured, no source call.
2. Exact binding to Business A and wrong Business B context → denied/review; no cross-tenant read.
3. Caller/LLM attempts to set Business_ID/workbook/tab/credential/principal/collection → reject authority-bearing field.
4. Binding references a Source Connection for another Business_ID → composite FK/resolver rejection.
5. Connection verified but binding disabled/unverified/expired → no allowed result.
6. Operation allowed but requested field not allowlisted → denied.
7. Field allowlisted but read permission false / External-AI permission false → no external model exposure.
8. Product logical alias "Product" maps only to the explicitly approved exact physical tab identity; Service logical alias maps only to exact Services tab identity. No fuzzy case/name resolution.
9. Scheduler attempts arbitrary tenant/domain/sync mode outside allowed binding → rejected.
10. Source Reader login attempts another worker_id/lease_generation → rejected.
11. Reader login tries customer-state/Provider inbox/Config APIs or direct table SELECT/DML → denied.
12. Expired/stale/replayed source job lease cannot resolve/finish or write projection.
13. Incomplete/partial/403/timeout/schema drift/duplicate ID/zero-row-unapproved source snapshot → no Qdrant delete/tombstone.
14. Same local Product_ID/Service_ID in two businesses → distinct stable UUID point IDs, searches return only own tenant.
15. Missing tenant or caller-supplied tenant mismatch → block search/query/scroll/update/delete, no unscoped Qdrant query.
16. Qdrant result with wrong root Business_ID or wrong Source_Record_ID → filtered from evidence and review/error recorded.
17. Delete event without authenticated source principal and authoritative source verification → denied.
18. Source Binding revocation/Business offboarding enqueues tenant-scoped projection cleanup; cannot delete another tenant's same local ID.
19. Replaying the same source event/job/fingerprint is idempotent; stale source revision cannot overwrite newer projection.
20. Credential secret/token/credential ID appears in config/body/registry projection/log → rejected/redacted.

Run targeted tests only after source-registry/M005 schema, role grants and Qdrant candidate have approval in the disposable target. Reuse existing T491/T492 candidate evidence only for unchanged assertions; do not call them a production integration PASS and do not create new global test IDs casually.

## 10. Open gates and prohibited assumptions

| Open gate | Why it remains open | Blocked action |
|---|---|---|
| Business ownership model: dedicated workbook per Business or shared workbook with row-level tenant mapping | Existing Product/Service tabs have no Business_ID; A001 binding is proposal only | Source Connection creation, binding activation, Qdrant tenant backfill |
| Exact current source workbook/tab/headers/row count and source principal | Historical audits only; current Sheets DNS revalidation failed | Live Source Binding and snapshot worker |
| Static Google service account Drive ACL / credential mode | No per-tenant cryptographic OAuth isolation assumed | Reader credential/role activation |
| Physical Source Connection / Binding / principal schemas and FK / constraints | Only conceptual contracts exist | SQL migration and registration API |
| Field/filter/operation allowlists and External-AI purpose | 148 Crosswalk read/write false; target schemas OPEN | Source read, LLM projection, Qdrant indexing |
| Dedicated scheduler/reader roles and worker login mapping | Package A database/role implementation not yet approved | Sync job enqueue/claim/resolve |
| M005 durations/hold/disposition for source_binding_audit, source_event_receipt, source_sync_job, catalog_projection_content | Policy values remain open | Durable registry/job/projection writes and purge |
| Qdrant current version/collection payload schema/tenant index fresh read | Historical 1.18.2 snapshot only; current untagged collections lack proven tenant fence in recorded audit | Any mutation/reindex/cutover of products/services |
| Apps Script signed event principal and replay schema | First snapshot design deliberately omits incremental event mode | Webhook notification or row write ingestion |

Do not infer one tenant per workbook from a tab label. Do not use an enabled domain or alias as a source grant. Do not pass a dynamic n8n credential ID from PostgreSQL. Do not query Qdrant without trusted tenant predicate. Do not delete incomplete/empty source snapshots or untagged points.

## 11. Physical implementation plan boundary

Package C is split into two future physical layers:
1. Source Connection / Source Binding / Source Principal / field-operation authorization registry and Resource Resolver.
2. Source Sync Job / scheduler / Source Reader worker / Qdrant tenant projection and reconciliation.

Both depend on Package A Business Registry + M005 policy classes and the approved Config current revision. The first source mode remains scheduled read-only snapshot; authenticated incremental notifications are a later separate capability.

The minimal release sequence is:
1. approve Business_ID/source ownership and exact source resource manifest;
2. approve Source Connection/Binding/principal schema, field/operation allowlists and Source Reader credential model;
3. add M005 retention coverage and exact scheduler/reader roles/grants;
4. implement server-side Resource Resolver and bounded negative/positive tests;
5. implement single-binding Source Sync Jobs and worker login/lease mapping;
6. build isolated/versioned tenant-aware Qdrant projection and full-snapshot reconciliation;
7. run two-tenant same-ID/search/update/delete/concurrency and incomplete-snapshot no-delete tests;
8. verify read-back and rollback; only then plan a separate controlled source/indexer/gateway cutover.

This document does not authorize any step above by itself.

## 12. Source artifacts reconciled

- PHASE1_BUSINESS_SOURCE_BINDING_DESIGN_2026-11-10.md
- PHASE1_SOURCE_SYNC_JOB_AND_RESOLVER_CONTRACT_2026-11-11.md
- PHASE4_BUSINESS_SOURCE_GOVERNANCE_CONTRACT_V1_1_2026-11-13.md
- PHASE1_PHASE4_CONFIG_OWNERSHIP_RECONCILIATION_2026-11-17.md
- PHASE1_PHASE4_BUSINESS_REGISTRY_M005_M006_CANONICAL_IMPLEMENTATION_BASELINE_V1_2026-11-19.md
- PHASE1_PHASE4_BUSINESS_CONFIG_REVISION_ENGINE_CANONICAL_BASELINE_V1_2026-11-19.md
- T491_T492_QDRANT_TENANT_EXACT_ATTRIBUTE_CONTRACT_2026-11-07.md
- PHASE1_PHASE4_CANONICAL_SHARED_RUNTIME_CONTRACT_V1_FINAL_2026-11-18.md

**Classification:** Documentation-only consolidation. No source row, Sheet, DB object, registry, role/grant, n8n workflow/credential, Qdrant collection/point, provider, Docker or runtime state was changed.


## 14. Dependency clarification — staged Source Binding provisioning (2026-11-19)

The Resource Registry and operational source-use APIs must not be conflated. Package C may create and review Source Connection/Binding metadata after Package A/M005 and exact source-owner/read-permission approval even when no real Config revision is active. Such records remain PENDING_VERIFICATION/disabled and authorize no customer query, LLM disclosure, normal Source Sync or Qdrant projection.

A narrowly scoped platform-operator verification path may inspect only the exact approved headers/fields needed to verify source ownership/schema after separate source Read permission exists. It must use an authenticated platform verifier and must not reuse a normal customer-triggered resolver, source Scheduler/Reader job or LLM branch. If this restricted path is not approved/available, keep the Binding pending; do not bypass it.

Normal customer Resource Resolver and Package C2 Source Sync require:
- canonical Business Registry / M005;
- a pinned current valid Config revision whose domain is enabled;
- exact verified and active Source Binding/Connection;
- exact operation/field/filter and External-AI/Qdrant permissions;
- the dedicated runtime/reader identity and lease gates.

For the required Pilot_Business_Config.Price_Currency_Unit field, a real Config revision cannot be treated as valid/active using null or an unverified placeholder while the last-known required/non-nullable contract stands. Package D must verify and serialize the money-unit profile before the Config Engine activates the real revision. See PHASE1_PHASE4_MONEY_UNIT_PROFILE_PRICE_EVIDENCE_AND_GUARD_CANONICAL_BASELINE_V1_2026-11-19.md.
