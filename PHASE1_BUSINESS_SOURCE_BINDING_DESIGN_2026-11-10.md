# Phase 1 — Business Source Binding and Ingestion Boundary Design

**Date:** 2026-11-10  
**Status:** Design only; no workflow, PostgreSQL object/row, Sheet, Apps Script, Qdrant collection/point, credential or source binding was changed.  
**Scope:** Phase 1 Product/Service source tenancy and ingestion. Phase 4 is not being resumed; this design only uses current Phase 1 source evidence. Response Builder T-500 remains frozen.

## 1. Decision

A Business_ID must resolve to an explicitly verified source binding before any Product/Service index, update, delete or read operation. Do not infer tenant from a row's local Product_ID/Service_ID, a sheet tab name, a message, an LLM filter, or the hard-coded `A001` value in the current main workflow.

The current `Business_Config_Master.data_sources` object is only a **logical domain-to-source label**. It is not an operational source locator or authorization record. The actual main workflow hardcodes the Google Sheets document and tab IDs in individual nodes. This pattern is acceptable only for the current single-tenant demo and must not be copied into a shared multi-business worker.

Target control-plane chain:

```text
verified provider/account or source principal
  -> exact enabled Business_ID
  -> verified source connection for that Business_ID
  -> verified per-domain source binding
  -> server-side source read / change verification
  -> tenant-scoped Qdrant projection (composite point identity)
```

The tenant is always resolved server-side. The request body and LLM can supply only the domain-specific lookup query and narrowing filters.

## 2. Observed source facts — saved evidence, not assumptions

### 2.1 Actual Business_Config_Master row used by the main draft

Saved integrated execution **4412** (2026-11-07) read row 2 of `Bale_CRM_Test/Business_Config_Master` for Business_ID `A001`:

- Business: `اتو سرویس رضایی`.
- `config_status=active`, `config_version=1`.
- `data_sources.product = {source_type: "google_sheets", source_name: "Product"}`.
- `data_sources.service = {source_type: "google_sheets", source_name: "Service"}`.
- `data_sources.crm = {source_type: "google_sheets", source_name: "CRM_Final"}`.

Those objects contain no spreadsheet/document ID, physical sheet/tab ID, explicit schema version, source principal, or credential reference. `Build Business Profile` strictly parses these JSON objects, but does not turn them into dynamic Sheet bindings. The actual Google Sheets nodes hardcode the workbook and tab IDs.

The same saved execution shows `Identify Business` using the code constant `A001`; it is not currently resolved from PostgreSQL `channel_accounts`.

### 2.2 Product source

Read-only Product tab schema audit, execution **4434** (2026-11-07), read the actual `Bale_CRM_Test` workbook's `product` tab:

- 20 rows.
- 9 headers: `row_number, Product_ID, Name, Category, Price, Inventory, Brand, Car, Description`.
- No `Business_ID` column.
- No explicit `Specification` column; exact viscosity grade is only derivable from selected text fields when the evidence is unambiguous.

The logical config's `source_name=Product` is not an exact physical tab identifier: the actual tab is lowercase `product`. It may be an intentional alias, but no runtime alias-to-tab resolver is implemented in the inspected main path.

The active `Product Indexer` webhook ingestion body also has no Business_ID or authenticated source principal. Its Qdrant point ID is numeric Product_ID and its payload has no tenant tag.

### 2.3 Service source

Read-only Services tab schema audit, execution **4503** (2026-11-08), read the actual `Bale_CRM_Test` workbook's `Services` tab:

- 50 rows.
- 12 headers: `row_number, Service_ID, Name, Category, Car, Related_Product, Brand, Specification, Price, Duration, Availability, Description`.
- No `Business_ID` column.
- An explicit `Specification` column exists.

The logical config's `source_name=Service` is not the physical tab name `Services`. No generic alias-to-tab resolver was found in the inspected main workflow or current Service Indexer.

The current `Service Indexer` is inactive, has a Manual Trigger for full-sheet reads, and no saved execution history. It reads the fixed `Services` tab and writes directly to the shared `services` collection using Service_ID as the point ID, without Business_ID. It is not a live incremental Apps Script path.

### 2.4 Different current ingestion modes

- **Product:** active `Product Indexer` receives a Google Apps Script webhook for individual product changes. Historical saved executions 3437/3438 successfully wrote Qdrant points through Funnel on 2026-10-29. The current n8n host's Tailscale Funnel/Serve handler is now verified absent, but other ingress mechanisms have not been audited. The webhook itself has no n8n authentication.
- **Service:** inactive manual full-sheet indexer; no saved webhook executions. No current live incremental service source adapter was found.

Therefore Product and Service source ingestion must be normalized behind one tenant-aware projection contract, but their source adapters must remain independently authorized.

**Recommended first safe source mode:** a scheduled, read-only snapshot/reconciliation worker that reads each approved workbook/tab binding one at a time. This avoids reactivating the old unauthenticated Apps Script → Funnel write path. The exact n8n host currently has no Tailscale Serve/Funnel handler; no other reverse-proxy path has been audited. Keep Apps Script as an optional change-notification hint only after an authenticated source-principal boundary is implemented. A notification must trigger a trusted read of the bound source row; never trust the posted row as source of truth.

A snapshot is not a destructive instruction until it proves completeness. A read failure, permission error, missing header, duplicate local ID, partial page, wrong tab or schema drift marks the sync failed and performs **no deletes**. Only a complete validated snapshot may compute tombstones for that exact tenant/domain/source binding.

### 2.5 Separate Phase 4 business profile/config workbook is not a current source authority

The read-only Phase 4 source-readiness executions **5021** (2026-11-10) and **4980** (2026-11-10) inspected a separate 29-tab workbook containing `Business_Profile`, `Pilot_Business_Config`, `Data_Dictionary`, and pilot customer/purchase tabs. The two business master tabs each returned **0 data rows**; the audit emitted only headers/field metadata and explicitly did not read customer or purchase rows or write Qdrant. The Pilot Business Config range audit **4475** also returned headers only, with `dataRows=0` and `activeRows=0`.

Do not treat that separate empty Phase 4 workbook as an alternative operational tenant/source registry for current Phase 1 A001. Its presence supplies schema concepts, not an active Business_ID mapping, a verified source binding, or permission to read/index its customer/purchase tabs. The current Phase 1 configuration authority remains the active A001 row in `Bale_CRM_Test/Business_Config_Master`, which itself currently defines logical source aliases only.

## 3. Existing T-491/T-492 evidence — precise limits

Reuse these saved candidate results; do not repeat them without a changed dependency:

### Product

- Read-only actual source census: execution **4434** confirms 20 current product rows and physical schema.
- Tenant-aware Product projection candidate: execution **4491**, 10/10 assertions PASS_CANDIDATE, 5/5 exact search cases; 20 source-shaped Product fixtures plus one synthetic Business B duplicate point, 21 Gemini embeddings, tenant payload index, deterministic different point IDs for the same local Product_ID, idempotent replay and tenant-scoped delete semantics.
- Important limitation: the workflow's `Build Product Indexer Input` code contains a hard-coded 20-row fixture array; it does **not** read the live Google Sheet in that execution. Its records mirror the read-only census, but this is a projection-contract test, not a full live source-to-Qdrant test.
- Its temporary collection was deleted and read-back verified. Two older product test collections remained in Qdrant after cleanup: `products_t491_t492_gemini_20261108_1029` and `products_t491_t492_real_indexer_20261108`. Their ownership/dependency was not established here; do not delete them as part of this design.

### Service

- Read-only live source census: execution **4503**, 50 current Service rows and exact physical schema.
- Tenant-aware Service projection candidate: execution **4504**, 10/10 assertions PASS_CANDIDATE, 5/5 exact search cases. Unlike the Product candidate above, its `Read Services Rows for Candidate` node reads the actual Services Sheet. It projects 50 actual rows plus one synthetic Business B duplicate (51 points), verifies same local Service_ID across two tenants yields different deterministic point IDs, idempotent replay, exact tenant searches, and scoped delete preserves tenant B.
- Its temporary Service candidate collection was deleted and read-back verified. The final collection inventory contained only the pre-existing `products` and `services` collections plus existing unrelated Phase 4 test/knowledge collections; no new Service candidate collection remained.

These results prove that tenant-aware Qdrant projection is technically feasible. They do **not** establish who owns each current Sheet row or provide an approved source-principal → Business_ID mapping.

## 3.5 Important separation: customer identity resolver vs source-binding resolver

The canonical Migration 002 function `crm_runtime.read_customer_state_for_inbound(uuid, uuid, text, bigint)` is a **customer/conversation identity resolver**. Source review confirms it is `SECURITY DEFINER`, has a fixed safe search_path, validates the currently verified composite channel identity and the active conversation/batch/worker/lease_generation, and returns canonical Business_ID/Customer_ID/state version/document. Its EXECUTE grant is limited to the least-privilege `crm_runtime` role; direct table access is revoked.

This function is the correct authority for a **customer Catalog Search** request because that request originates from a claimed inbound message. It is not a source spreadsheet locator and must not be used to retrieve Google Sheets connection metadata.

The source-ingestion path has two distinct trust paths and must not collapse them into a Business_ID-based generic resolver:

- For the first **scheduled snapshot** mode, a PostgreSQL-owned source-sync job links to one source binding. `crm_runtime.resolve_source_sync_job(p_sync_job_id uuid, p_worker_id uuid, p_lease_generation bigint)` derives Business_ID/domain/source locators from the locked job and verified registry rows. It accepts no Business_ID, domain, source_binding_id or sync_mode argument from n8n. The exact job/lease contract is in [PHASE1_SOURCE_SYNC_JOB_AND_RESOLVER_CONTRACT_2026-11-11.md](PHASE1_SOURCE_SYNC_JOB_AND_RESOLVER_CONTRACT_2026-11-11.md).
- `read_customer_state_for_inbound` remains the customer/conversation identity and active-lease resolver for customer-triggered Catalog Search.
- Scheduled source snapshots require a dedicated `crm_source_reader` database capability/credential, an active claimed job and matching lease generation. They do not impersonate an Apps Script source principal.
- For a later incremental event path, authenticate HMAC/Header Auth first, resolve the verified source principal/event receipt server-side, and derive its Business_ID/domain/connection/binding from those records. Never accept a source principal or tenant claim directly from an untrusted event body.
- Both paths return only non-secret resource locators, exact tab binding, schema version, record-ID field and allowlisted field map. Never return raw OAuth tokens, HMAC secrets or n8n credential contents.
- Fetch the authoritative source row from the registered workbook and compare its stable source record ID/revision before projection. A webhook body is only a change hint, not the authoritative product/service row.

Do not use `read_customer_state_for_inbound` as a substitute for source authorization, or use a source-sync job/principal resolver as proof of a customer's current conversation identity.

## 3.6 n8n Google Sheets credential and resource-locator constraints

The source registry must not assume a credential ID returned by PostgreSQL can be assigned dynamically to a single Google Sheets node.

- n8n nodes reference a particular saved credential object. Current n8n credential-selection behavior does not provide a native expression that swaps the node's saved credential object to an arbitrary different credential ID at runtime. See the n8n community clarification (Jan 2026): [credential expression vs saved credential selection](https://community.n8n.io/t/clarification-n8n-expression-credential-evaluation/255820/4). Credential fields may be expression-backed; that is different from choosing a different stored credential object.
- Google Sheets Document and Sheet fields are resource locators supporting By ID / By URL / By Name. The current node implementation resolves these parameters with item index 0 for the operation. A live per-item source loop must therefore process **one source binding per execution iteration** (Split in Batches / Loop Over Items with batch size 1), then read the selected workbook/tab. Do not feed multiple tenants' workbook IDs into one node operation and assume it resolves a separate document for each item. See [Google Sheets node parameters](https://github.com/n8n-io/n8n-docs/blob/main/docs/integrations/builtin/app-nodes/n8n-nodes-base.googlesheets/sheet-operations.md) and the implementation behavior documented in [n8n issue #39784](https://github.com/n8n-io/n8n/issues/39784).
- Recommended scalable starting profile: one dedicated, static, read-only Google service-account credential attached to the source-reader worker, shared only with the exact registered source workbooks. Registry controls which spreadsheet ID/tab the worker may read; the source account should not have broad Drive access. This reduces workflow-per-business duplication while keeping the credential static. The trade-off is that this one source-reader principal has read capability across all workbooks shared with it; mitigate with Drive file-level sharing, database binding checks, no write scopes, and restricted workflow sharing.
- If businesses require different OAuth principals or stronger credential isolation, route each connection profile to a statically credential-bound adapter branch/workflow. Do not build a runtime credential-ID switch that assumes n8n supports it. This increases adapter/workflow count and should be chosen only when the tenant's security requirement justifies that operational overhead.
- Never let the LLM see spreadsheet IDs, tab IDs, credential names/references, source-principal IDs or source authorization results.

## 4. Recommended control-plane registry (additive migration; conceptual contract only)

Do not add source locators or credentials to LLM-visible Business_Profile content. Keep business profile/configuration (tone, domains, fields, relations) distinct from source authorization and connection metadata.

A later additive migration should introduce two control-plane entities, after the owner-approved M005/M006 sequence. Do not edit frozen M001–M004 and do not apply DDL to the existing `crm_state` database as part of this design.

### 4.1 `crm_control.source_connections`

One verified connection to a source resource, scoped to a Business_ID and a statically configured n8n credential profile (not a runtime-selectable saved credential ID):

- `source_connection_id` UUID primary key.
- `business_id` text, immutable after activation.
- `source_system` enum/value such as `google_sheets`.
- `external_resource_id` (e.g. spreadsheet ID); identifier only, not a secret.
- `credential_reference` opaque reference to a managed n8n credential/vault entry; never a token or secret.
- `verification_status`: `pending | verified | rejected | disabled`.
- `verified_at`, `verified_by`, `created_at`, `updated_at`.
- Unique resource binding policy to be owner-approved; a single source workbook must not silently be shared between two tenants.

### 4.2 `crm_control.business_source_bindings`

One binding per Business_ID and logical domain:

- `business_id`.
- `domain`: `product | service | crm` (other domains require their own explicit acceptance).
- `source_connection_id` with a composite FK that prevents crossing tenant boundaries.
- `tab_id` or an exact `tab_name`; prefer stable sheet/tab ID after verifying the resource. Never infer by case-insensitive fuzzy matching.
- `record_id_field`: e.g. `Product_ID` or `Service_ID`.
- `schema_version` and an allowlisted field map/version.
- `ingestion_mode`: snapshot/reconcile and/or authenticated incremental event.
- `source_principal_id` for any external change notifier; nullable when the source is read-only/polled.
- `enabled`, `verification_status`, `verified_at`, `created_at`, `updated_at`.
- Primary/unique key `(business_id, domain)`; enforce that the referenced source connection belongs to the same Business_ID.

### 4.3 n8n Google credential execution boundary

Do not treat `credential_reference` as a freely dynamic credential selector passed from PostgreSQL into a Google Sheets node.

In the normal n8n node configuration, the Google Sheets integration credential is selected on the node/workflow. Therefore the base multi-tenant design should use:

- one centrally managed Google service credential attached statically to a dedicated Source Reader adapter;
- per-tenant `external_resource_id` (Spreadsheet ID) and exact `tab_id` resolved from the verified source binding;
- Google Drive/Sheets sharing that grants the service principal access only to the explicitly registered source workbooks;
- no OAuth token or credential ID in a Sheet row, webhook body, model prompt or workflow item;
- the Source Reader accepts only an internal, authenticated source-binding reference, resolves it through PostgreSQL, and fetches the bound spreadsheet/tab using the fixed node credential.

This model keeps one shared adapter rather than cloning a workflow for every business, while the source registry controls which workbook belongs to which Business_ID. It does **not** provide cryptographic per-tenant OAuth isolation at Google; the service principal is a trusted integration identity that can access all registered workbooks. Drive ACLs, registry approvals and the tenant-bound PostgreSQL/Qdrant projection remain mandatory.

If an enterprise tenant requires its own independent Google OAuth principal, do not dynamically choose a credential from a caller/database field. Use either:
1. a dedicated fixed-credential adapter/workflow for that approved principal (with explicit source-binding ownership); or
2. an owner-approved credential broker that holds OAuth refresh tokens in a separate secret manager and exposes only a narrow source-read API scoped to a verified source_connection_id.

The registry may store a non-secret `credential_binding_mode` and opaque administrative reference for audit, but runtime resolution must not accept arbitrary n8n credential IDs from customer data. The initial A001 pilot should use the existing, owner-approved Google Sheets credential already configured on the fixed adapter only after its principal and exact workbook access are reviewed.

### 4.3 Source principal mapping for Apps Script

For external incremental events, create a separate source-principal registry (or equivalent binding fields) that maps an authenticated caller to exactly one `business_id + domain + source_connection_id`.

- A source principal is verified independently of a customer/channel identity.
- Use HMAC-SHA256 over timestamp + nonce + canonical raw body, or another owner-approved signed request scheme with replay protection.
- Keep the HMAC secret in a managed secret store/n8n credential boundary; store only an opaque secret reference and key ID.
- The body cannot choose Business_ID, collection, domain permission, spreadsheet ID, tab ID or credential.
- Prefer events that identify a stable local record ID and source revision; then n8n reads the authoritative row from Google Sheets with the bound credential and validates it before indexing. Do not trust a full product/service row posted by Apps Script as the source of truth.
- Deduplicate a signed source event/nonce in PostgreSQL before changing the projection. A retry must not create a second write; a stale source revision must not overwrite a newer projection.

### 4.4 Database resolution and privilege boundary

Migration 002 already defines `crm_runtime.read_customer_state_for_inbound(uuid, uuid, text, bigint)` and grants its EXECUTE privilege to the `crm_runtime` role. The function is `SECURITY DEFINER` with a fixed schema search path. It verifies the inbound's currently verified composite customer/channel identity, validates the exact unexpired conversation lease and claimed/processing response batch using shared row locks, rechecks the identity mapping, and returns the canonical Business_ID/Customer_ID plus the current customer state/version. Missing customer state returns an empty version-0 projection for the verified identity. Direct table SELECT is revoked from PUBLIC and the runtime role; the runtime API is function-only.

This is the right tenant authority for **customer-triggered Catalog Search**: Catalog Search receives the accepted Inbound_Message_ID + Response_Batch_ID + Worker_ID + Lease_Generation references from the trusted parent sidecar, calls this function, then builds its Qdrant tenant filter from the returned Business_ID. It does not need a caller-supplied tenant ID, and it must not run under the current `crm_app` superuser/bootstrap credential.

However, this function does **not** resolve Google Sheets connections or external source principals. The additive source-registry migration needs a separate, mode-specific resolver:

**First-mode scheduled snapshot resolver:**

`crm_runtime.resolve_source_sync_job(p_sync_job_id uuid, p_worker_id uuid, p_lease_generation bigint)`

It must:
- require the dedicated `crm_source_reader` database role;
- verify one currently claimed `source_sync_jobs` row, matching worker ID, unexpired lease and exact lease generation;
- join the job's stored source_binding_id to exactly one enabled/verified Business_ID + domain binding and matching verified source connection;
- derive Business_ID/domain/resource locators/schema/record-ID field/allowlisted field-map from those rows, never from caller arguments;
- return only non-secret workbook/document ID, exact tab ID, schema/record metadata and bounded sync policy; no raw credential, n8n credential ID, HMAC secret, raw Sheet row or caller-selected Qdrant collection;
- be granted only to the dedicated source-reader role, not the customer retrieval/runtime role. Direct table access remains revoked.

**Future authenticated incremental-event resolver:** resolve an already authenticated source-event receipt/principal, then derive Business_ID/domain/connection/binding from the verified principal registry. This API is not needed for the first scheduled snapshot mode and must not accept caller-supplied Business_ID as authority. Its exact signature should be fixed only when the optional signed notification adapter is approved.

The source-sync job table, claim/lease APIs and state contract are specified in [PHASE1_SOURCE_SYNC_JOB_AND_RESOLVER_CONTRACT_2026-11-11.md](PHASE1_SOURCE_SYNC_JOB_AND_RESOLVER_CONTRACT_2026-11-11.md). The customer-state resolver and source-sync resolver have intentionally different scopes: the former proves who owns a claimed customer conversation; the latter proves which approved source resource a leased sync job may read.

Deployment note: Migration 002's grant is only part of the proposed design until migrations 001–004 are applied to an explicitly approved disposable database and a non-superuser login/member of `crm_runtime` is provisioned. The owner's existing `crm_state` has not yet been migrated. Passing ephemeral CI is not local transaction rehearsal or live runtime-role proof.

### 4.5 Source principal and event-idempotency records

The additive source-registry migration should define a source-principal table separate from customer/channel identities. A minimal conceptual contract:

`crm_control.source_principals`
- `source_principal_id` UUID primary key.
- `business_id`, `domain`, `source_connection_id`; composite foreign key ensures the principal cannot point to another business's connection.
- `principal_type` (e.g. `apps_script` or `scheduled_reader`), immutable `key_id`, non-secret `secret_reference` only.
- `status`: `pending | verified | disabled | revoked`, plus `verified_at`, `created_at`, `updated_at`.
- unique active key binding; one principal authorizes exactly one Business_ID + domain + source connection. Product permission does not imply Service permission.

A separate source-event idempotency table (or equivalent retention-managed event journal) should store only bounded metadata:
- source_principal_id, nonce/event ID, canonical request hash, source record ID, source revision, operation type, acceptance status, first/last seen timestamps and a safe diagnostic code;
- unique `(source_principal_id, nonce)` and `(source_principal_id, source_record_id, source_revision, operation_type)` as appropriate to the source's revision guarantees;
- no raw row, token, signature or full webhook body;
- retain/reconcile its retention class with M005 before implementation.

For an authenticated incremental event, processing order is:

1. The ingress adapter captures the canonical raw request bytes (or a strictly defined canonical serialization), validates the signature against a managed secret reference and a bounded timestamp window, and rejects missing/invalid signatures before any source lookup.
2. The verifier resolves the authenticated principal by key ID on the server; request fields cannot choose Business_ID/domain/source_connection_id.
3. PostgreSQL atomically deduplicates the nonce/event ID and validates the principal is enabled and matches the exact source binding.
4. The worker fetches the authoritative source row/revision via the fixed Google credential and the verified workbook/tab. Posted values are hints only.
5. The worker applies the canonical source projection and records read-back fingerprint/outcome. A stale revision or duplicate nonce cannot overwrite the current point.

Scheduled snapshots use a separate owner-authorized scheduler/reader capability and the same exact source-binding checks; they must not impersonate an Apps Script principal or bypass tenant ownership validation.

### 4.6 Source sync job ledger and scheduler/reader split

The snapshot worker must not invent a `sync_job_id` or accept a caller-selected source binding. The additive registry must define `crm_control.source_sync_jobs` with one job-bound source_binding_id, server-stored mode, bounded status, worker lease, fencing generation, attempts, timestamps and sanitized result summary. Only one nonterminal job per binding may be claimed at a time.

Use two separate database capabilities:
- `crm_source_scheduler` may enqueue a job only against an enabled/verified binding ID, with idempotent request key and required approval reference. It cannot resolve workbook/tab locators, read Sheets or write Qdrant. The database derives tenant/domain from the binding.
- `crm_source_reader` may claim, resolve, record, finish and fail a job only under the exact worker lease. Its worker identity is bound to the authenticated database login; workflow JSON cannot choose another worker ID. A first pilot may use one fixed login mapped to one worker ID; separate workers require separate registered logins.

The Source Snapshot Worker receives only `sync_job_id + worker_id + lease_generation`; the database derives tenant/domain/binding/locators and fails closed on stale or missing leases. The registry also defines `crm_control.source_reader_workers`, mapping one dedicated PostgreSQL LOGIN role (`session_user`) to one enabled worker_id; the `crm_source_reader` group role is NOLOGIN, and the resolver checks the mapping on every claim/read/finish call. Scheduler and reader use separate LOGIN credentials and NOLOGIN group capabilities. See the 2026-11-11 [Source Sync Job and Resolver Contract](PHASE1_SOURCE_SYNC_JOB_AND_RESOLVER_CONTRACT_2026-11-11.md) for the state machine and function boundaries. Add a separate `source_sync_job` retention class to M005; do not treat operational job records as source-binding lifecycle audit.

## 5. Projection and indexing contract

For each accepted source row:

1. Authenticate the source principal (or perform an approved snapshot read).
2. Resolve exactly one active source binding and Business_ID in PostgreSQL.
3. Validate domain, source schema version, stable local record ID and field types against the registered binding.
4. Build a tenant-scoped canonical point:
   - root-level `payload.Business_ID`: server-derived (the passing T-491/T-492 candidates use this exact field path and create the Qdrant `is_tenant=true` index on `Business_ID`; do not nest it inside the source-field `metadata` object).
   - `Source_Domain`: server-derived fixed enum.
   - `Source_Record_ID`: original Product_ID/Service_ID.
   - `metadata`: allowlisted source fields, never raw unapproved columns.
   - explicit technical attribute provenance where a value is derived/ambiguous/unknown.
5. Derive deterministic Qdrant point ID from `Business_ID + domain + Source_Record_ID` (UUIDv5 or an equivalent collision-resistant deterministic scheme).
6. Upsert/delete only the exact composite point ID and exact tenant predicate.
7. Read back the point and verify exact tenant, record ID, schema version and canonical projection fingerprint before acknowledging source processing. Store a stable source fingerprint derived only from the normalized allowlisted fields; do not log the raw row.
8. For snapshot reconciliation, first validate the entire source read: exact workbook/tab binding, headers/schema version, successful pagination/completion, unique non-empty Product_ID/Service_ID values and bounded row count. Compare the complete set of source IDs with existing points for the same Business_ID + Source_Domain + source connection. Only then may points absent from that completed snapshot become tenant-scoped tombstones/deletes. If any read, schema, permission, count, duplicate-ID or integrity check fails, do not delete or partially reconcile anything; retain the prior projection and mark the sync failed/review_required.
9. For incremental delete notifications, authenticate the source principal, validate its domain/Business_ID/source binding and event idempotency, then fetch/verify the authoritative source record state or signed delete revision before deleting the exact composite point ID. A bare `action=delete` body is not sufficient.
10. Search always applies server-side `Business_ID=<verified tenant>` as a mandatory Qdrant `must` predicate; caller/LLM filters may only narrow the result. Verify every returned root-level `payload.Business_ID` again before passing evidence to Answer Core.

The existing source tabs lack a Business_ID column; this is acceptable only when the entire source workbook is registered to exactly one tenant. If one workbook is shared by multiple businesses, a row-level Business_ID or an equally authoritative row-to-tenant mapping is mandatory. The current workbook cannot be treated as shared multi-tenant data with its existing schemas.

## 6. Current A001 pilot binding — proposal, not yet approved

The current evidence is consistent with a single-business workbook:

- Main workflow's saved config row resolves `A001` → `اتو سرویس رضایی`.
- Product schema audit saw 20 rows in tab `product`.
- Services schema audit saw 50 rows in tab `Services`.
- Existing Service Indexer hardcodes the same workbook and `Services` tab; main config only contains logical source labels, not physical resource IDs.
- Neither current Product nor Service source tab has a Business_ID column.

The proposed first verified source connection is therefore: one Business_ID (`A001`) → one approved workbook resource → separate exact bindings for Product (`product`) and Service (`Services`), with CRM remaining separate/read-only until its identity migration. This must be verified/approved by the owner; the current source code/config is not itself proof of source ownership. Do not backfill untagged Qdrant records to A001 until that mapping is approved and reconciled.

## 6.1 Source snapshot, fingerprint and tombstone safety

The current source schemas do not contain a durable `updated_at` or source revision field. For the first A001 source, use a canonical row fingerprint over the allowlisted normalized fields and schema version; row numbers are locators only, never record identity.

For each verified binding:
- Require exactly one row per stable local record ID; duplicates fail the full snapshot.
- Normalize types, Persian/Arabic digits and empty/null values consistently according to the registered schema version.
- Calculate a SHA-256 fingerprint from canonical JSON of the allowed fields; store it with the Qdrant projection as provenance.
- For a complete snapshot, compare stable record-ID sets and fingerprints. Upsert changed/new records; unchanged fingerprints require no embedding call.
- A missing record can be deleted only after the entire snapshot is proven complete and belongs to the same verified workbook/tab/Business_ID. Do not interpret an empty response, 403, timeout, partial page, header-only response or schema mismatch as an empty catalog.
- For incremental events, an event is a notification, not an authority. Validate event idempotency and source revision, fetch the exact row from the registered workbook using the source-reader credential, then project. If no source revision exists, use a fresh row fingerprint and prevent duplicate/stale notifications from applying a second mutation.

The Qdrant projection is an external content copy. PostgreSQL M005 purge cannot erase it directly. Source-row deletion, source-connection revocation, tenant offboarding and any approved retention expiry must create a bounded tenant-scoped projection-delete/reconcile task. Keep a tombstone/hash/audit reference for the policy-approved period, but do not retain deleted text/vector payloads beyond the approved source-data lifecycle.

## 7. Cutover rules

- Do not write to current shared `products` / `services` collections during a design review.
- Build versioned tenant-aware collections only after source binding approval and full source census/reconciliation.
- Reindex all source rows using the registry-derived Business_ID and composite point ID.
- Compare per-tenant row counts, stable IDs, content fingerprints and source schema versions.
- Verify A/B same-ID isolation and tenant-scoped update/delete using the already existing T-491/T-492 acceptance evidence where applicable.
- Keep old untagged collections read-only/quarantined until rollback is approved; do not infer ownership from A001's prior deployment constant.
- Only delete points from a fully validated snapshot or authenticated exact delete event; an incomplete source sync is non-destructive.
- Maintain source deletion/tombstone state so Qdrant is reconciled after source-row deletion, source-connection revocation or approved offboarding.
- Move Product and Service ingestion behind separate capabilities with separate domain permissions.
- Search should move to the internal caller-restricted Catalog Search subworkflow; the external ingestion adapter remains separate.
- The current Product Indexer must not be edited/deactivated until the inactive candidate is verified and the owner approves a safe cutover.

## 8. Acceptance mapping — no test-register expansion

Use the existing frozen 45-scenario register only:
- B01–B05: trusted business/channel/account/customer identity and per-tenant account scope.
- C01/C02/C04: physical field/schema and source event compatibility only where those registered contracts apply.
- D01/D02/D06/D07: durable source-event/inbox idempotency, concurrency and read-back.
- F01/F02/F03/F04: trusted context and tenant source-boundary integration; no fail-open or active main change.
- G01–G03: isolated synthetic projection write/readback/retry/rollback on an explicitly approved disposable target.

Do not add a new test ID or rerun the already green T-491/T-492 candidates. The T-491/T-492 Product candidate is a fixture-based projection check; the Service candidate is actual Sheet-read projection. A future full Product source-read-to-tenant-projection check belongs inside the existing approved integration acceptance, not a new exploratory suite.

## 9. Owner input eventually required

Before the source registry is implemented or any tenant-aware reindex starts, the owner must approve the actual source ownership model:

- one separate Google spreadsheet/workbook per business (recommended and compatible with current sheets); or
- a shared workbook with an authoritative Business_ID on each source row (not supported by current Product/Services tabs).

No choice is inferred by this design. The registry contract can support either, but the physical schema and reconciliation differ.

## 10. Explicit non-actions

No new n8n workflow was created/modified. No source spreadsheet rows were written. No Google Apps Script was changed or invoked. No Qdrant collection/point was read or written by a new execution. The two existing product leftover test collections were observed only; they were not deleted. No SQL was applied to the owner's database, and no credentials were read or changed.
