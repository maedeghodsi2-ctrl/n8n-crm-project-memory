# Phase 1 — Live Retrieval Gateway Read-only Audit

**Date:** 2026-11-10  
**Status:** Read-only source and execution audit. No webhook was called, no workflow/node/credential was changed, no Qdrant write/read-back was initiated, no Sheet was modified, and no tenant was assigned to legacy records.  
**Scope:** Phase 1 Product/Service retrieval boundary only. Do not enter Phase 4 work.

## 1. Executive finding

The previously unidentified `product-search` and `service-search` receivers are hosted by the active n8n workflow **Product Indexer** (`HWl3w4iMas70Owsq`).

The live draft is the active version (`activeVersion.sameAsDraft=true`), with 13 nodes and three POST Webhook nodes. The two search webhooks and the product-ingestion webhook have no n8n authentication configured (the node configuration omits an authentication mode, so n8n's default is none).

The workflow does validate search mode, fixed product/service domain, non-empty query and field-filter shape. It does **not** bind a trusted tenant identity, require `Business_ID`, attach a server-mandatory tenant predicate, or verify tenant scope on returned points.

This is no longer an unknown receiver. The current Product/Service path is confirmed **not multi-tenant isolated at the n8n/Qdrant contract**. The user has since matched the host DNS name to the exact n8n device and confirmed `tailscale funnel status` returns `No serve config`; the current Tailscale Serve/Funnel handler gate is closed on this host. The old search executions carried Serve identity headers, while the separate 2026-10-29 product-ingestion executions 3437/3438 prove historical public Funnel exposure. Other reverse proxies or port-forward paths have not been audited. That outer boundary does not provide per-business data isolation inside a shared Qdrant collection.

## 2. Exact live workflow topology

### 2.1 Caller endpoints

The current n8n child caller drafts use:

- Product Lookup (`Sos2bwKzNFh1Bnoq`) → `POST https://desktop-60tp8ff.tail10f800.ts.net/webhook/product-search`
- Service Lookup (`gONgzHHGqdCHDDge`) → `POST https://desktop-60tp8ff.tail10f800.ts.net/webhook/service-search`

The Product caller sends `mode`, `query`, LLM-produced `filters`, bare `user_id` and `lookup_type`. The Service caller sends `mode`, `domain=service`, `query`, `filters`, bare `user_id` and `lookup_type`. Neither sends a trusted `business_id`, `channel`, `channel_account_id`, canonical `customer_id` or verified account reference. Neither request node shows an attached Header Auth credential.

### 2.2 Active receiver

Live workflow read on 2026-11-10:

- Name: `Product Indexer`
- ID: `HWl3w4iMas70Owsq`
- Current version: `9c2e7a59-cdc4-4436-a174-5b5c33d69055`
- Active: true
- Node count: 13
- Active version: same as current draft

Webhook nodes:

| Node | Path | Method | n8n authentication |
|---|---|---|---|
| Product Search Webhook | `product-search` | POST | none (default) |
| Service Search Webhook | `service-search` | POST | none (default) |
| Webhook (product ingestion) | UUID path | POST | none (default) |

The two search validators enforce only:
- `mode=search`;
- fixed domain (`product` or `service`);
- non-empty query.

They do not authenticate caller identity, derive a tenant or validate any tenant field.

### 2.3 Search loader and Qdrant query

The `Default Data Loader1` Code node's search branch returns only:

- `operation`, `domain`, `collection`, `query`, `text`;
- normalized domain-specific `filters`;
- `qdrant_filter`;
- bare `user_id`.

It never adds `Business_ID` to the filter. The accepted product filter fields are Product_ID, brand, car, category, price and inventory ranges. The service equivalents are Service_ID, category, car, related_product, brand, specification and availability. `Business_ID` is not part of either allowlist.

The live `HTTP Qdrant Product Search` node sends the Qdrant request with `filter: $json.qdrant_filter`. Therefore the only Qdrant `must` predicates are caller/LLM-derived product or service attributes. There is no mandatory root-level `Business_ID` predicate.

The response parser extracts records from returned points and does not reject a point whose tenant is absent or mismatched.

### 2.4 Index/ingest path and point identity

The same active workflow has a separate unauthenticated product-ingestion webhook. Its validator builds a narrow product payload from Product_ID, Name, Category, Price, Inventory, Brand, Car and Description; it does not require or preserve Business_ID. The active Qdrant PUT node writes:

- Qdrant point ID = numeric `Product_ID`;
- metadata containing product fields only;
- no root-level `payload.Business_ID`.

The currently inactive `Service Indexer` (`mEad1xwhDxR63Mmg`) writes point ID = `Service_ID`, with service metadata only and no Business_ID. The active search workflow nevertheless searches the shared `services` collection.

Consequences for multi-business scaling:

1. Product/Service queries are global within their collection, not tenant-scoped.
2. The same Product_ID used by two businesses maps to the same Qdrant point ID and can overwrite the other business's record. The same collision risk exists for Service_ID in the services collection.
3. A body-supplied Business_ID alone would not fix this: the current receiver accepts body fields and the loader/ingest allowlists drop tenant scope.
4. The product ingestion route is also unauthenticated at the n8n Webhook layer. Its UUID path is not an authentication contract.
5. Existing unscoped points must not be silently assigned to A001 merely because the old CRM workflow used that deployment constant. A tenant assignment requires authoritative source-row/account mapping evidence and owner approval.

## 3. Actual stored execution evidence

The read-only execution history of the active Product Indexer contained prior production-mode webhook executions. Two exact runs demonstrate the real route and query behavior. They were read from saved execution data; no new webhook was called.

### Service search — execution 4416

- Workflow: `HWl3w4iMas70Owsq`
- Started: 2026-11-07 03:13:39Z
- Mode/status: webhook / success
- Input included `mode=search`, `domain=service`, query for Peugeot 206 5W30 oil-change duration, field filters and a synthetic `user_id`.
- Loader output Qdrant filter contained only `metadata.Category`, `metadata.Car` and `metadata.Related_Product`.
- Qdrant returned Service_ID 2001 and 2002. Their payload metadata contained service attributes and no Business_ID.

### Product search — execution 4414

- Workflow: `HWl3w4iMas70Owsq`
- Started: 2026-11-07 03:13:15Z
- Mode/status: webhook / success
- Input included `mode=search`, a 5W30/Peugeot 206 product query, field filters and a synthetic `user_id`.
- Loader output Qdrant filter contained only `metadata.Car` and `metadata.Category`.
- Qdrant returned Product_ID 1001, 1006, 1005 and 1004. Their payload metadata contained product attributes and no Business_ID.

Both inbound execution records included Tailscale identity headers, indicating an outer Tailscale path. The n8n webhook itself did not require Header Auth and neither the validation Code nodes nor the loader checked those headers. This audit does not decide whether the Tailnet ACL/Funnel setup excludes all untrusted callers; verify it separately before changing network exposure. Even a restricted Tailnet is not a substitute for tenant isolation in the data model.

### 3.3 Product ingestion — historical Funnel exposure

Read-only saved execution inspection also found:

**Execution 3438**
- Workflow: `Product Indexer`; started 2026-10-29 04:07:08Z; webhook / success.
- Trigger node: `Webhook` (the UUID product-ingestion path).
- Incoming request user-agent identifies Google Apps Script.
- Saved headers include `tailscale-funnel-request: ?1` and an external `x-forwarded-for` address. The request contains no `tailscale-user-login` / `tailscale-user-name` Serve identity headers.
- The body contains Product_ID 1001, product fields, `action=update`, `sheet=product`, row number and timestamp; it contains no Business_ID and no signature/token field.
- The validator accepted the body, converted it to `operation=index`, and the Qdrant PUT returned `status=ok` / `acknowledged`.

**Execution 3437** shows the same Funnel header/user-agent pattern and the same unauthenticated product-ingestion route; it also completed a Qdrant PUT successfully.

Tailscale's official docs distinguish the two paths: Funnel lets anyone on the broader internet reach the shared local service, while Serve is tailnet-only and supplies identity headers. The saved headers identify these ingestion requests as Funnel traffic at the time. The user subsequently ran `(tailscale status --json | ConvertFrom-Json).Self.DNSName` on that same Windows device and it returned `desktop-60tp8ff.tail10f800.ts.net.`, exactly matching the hostname in the historical n8n executions. Together with `tailscale funnel status` returning `No serve config`, this closes the current Tailscale Funnel/Serve handler check for this specific n8n host: no Tailscale Serve/Funnel handler is configured as of 2026-11-10. This does not audit other reverse proxies, direct port-forwarding or alternate ingress mechanisms. No new webhook call was issued.

**Security implication:** the UUID webhook path was functioning as an obscurity-only barrier, not an authenticated principal. At those execution times, a caller who knew the URL could invoke an unauthenticated Qdrant write path. This is evidence of exposure, not evidence that an unauthorized party actually used it. Do not reveal or reprint the UUID path in logs or diagnostics.

### 3.4 Trusted context is also dropped by the main Query Builder handoff

Inspection of the current `bale_crm 2` live draft confirms that `Identify Business` assigns a constant `A001` and `Build Final Tasks` retains it, but the Product/Service Query Builder agents return only `user_id`, `domain`, `task_role`, `task_type`, `query` and `filters`. Their Execute Workflow calls pass those model outputs directly to the Lookup workflows. The child workflows' Prepare nodes also return only query, filters, bare user_id and lookup_type.

Thus tenant context and the PostgreSQL batch/lease identity are lost before the current HTTP search Gateway. The repair must not add Business_ID to the LLM prompt/output as an authority. Retain a separate trusted envelope in the parent, reattach it after the LLM using deterministic paired task correlation, and pass only trusted inbound/batch/worker/lease references plus the generated query/domain/filters to an internal caller-restricted Catalog Search worker. That worker must derive Business_ID from the PostgreSQL identity/context API. Apply the same rule to CRM-assisted Product/Service resolution calls.

### 3.5 Business source binding — current configuration is only a logical alias

The saved integrated execution **4412** (2026-11-07) read the active `A001` row from `Bale_CRM_Test/Business_Config_Master`. Its `data_sources` values were only logical labels:

- Product: `source_type=google_sheets`, `source_name=Product`.
- Service: `source_type=google_sheets`, `source_name=Service`.
- CRM: `source_type=google_sheets`, `source_name=CRM_Final`.

No spreadsheet/document ID, exact physical tab ID, schema version, source principal or credential reference was present in those `data_sources` objects. The main workflow instead hardcodes the workbook and tab IDs in each Google Sheets node. The actual Product tab is lowercase `product`, while the Service tab is plural `Services`; the logical aliases `Product` / `Service` are not currently resolved by a general runtime source locator.

Read-only source evidence:
- Product Schema Audit execution **4434** read 20 rows from the actual `product` tab, with nine headers and no Business_ID or Specification field.
- Services Source Audit execution **4503** read 50 rows from the actual `Services` tab, with twelve headers and no Business_ID field; Specification exists.
- The actual Product and Service sheets therefore contain local IDs only. A whole-workbook-to-one-tenant binding is possible, but the current schema cannot safely share a workbook between multiple businesses without an authoritative row-level Business_ID mapping.

The successful T-491/T-492 Product and Service projection candidates establish the exact Qdrant contract: `payload.Business_ID` is a root-level payload property and the Qdrant tenant index/filter key is `Business_ID`. Do not nest this field under `payload.metadata`; keep source-record attributes in `payload.metadata`.

The ingestion modes also differ: active Product Indexer is a webhook-driven row update path, while inactive Service Indexer performs a manual full-sheet read and has no saved executions. Do not treat them as one existing live source pipeline.

Candidate evidence is not equivalent across domains:
- Product candidate execution **4491** passed 10/10 assertions and its collection cleanup, but its `Build Product Indexer Input` node contains a hard-coded 20-row fixture array; it did not read the live Sheet in that execution. Product execution 4434 is the separate live read-only source census.
- Service candidate execution **4504** passed 10/10 assertions using its actual `Read Services Rows for Candidate` Google Sheets node, projecting 50 source rows plus one synthetic Business-B duplicate; its collection cleanup was verified.
- The product candidate cleanup left two older collections visible at the time: `products_t491_t492_gemini_20261108_1029` and `products_t491_t492_real_indexer_20261108`. Their owner/dependency was not established. They were not deleted.

Detailed control-plane design: [PHASE1_BUSINESS_SOURCE_BINDING_DESIGN_2026-11-10.md](PHASE1_BUSINESS_SOURCE_BINDING_DESIGN_2026-11-10.md). These findings do not add test IDs or change the frozen 45-scenario register.

## 4. Separate CRM lookup finding

The current `CRM Lookup` child workflow (`gYngKOS3UiiGj9l2`) reads `Bale_CRM_Test/CRM_Final` using a single `User_ID` filter. It does not include Business_ID in the lookup key or reject an ambiguous cross-business match. The main `bale_crm 2` Customer_State lookup similarly uses legacy first-match `User_ID` behavior and a workflow constant `A001`.

This remains a separate persistence/identity blocker. Product/Service Qdrant isolation must not be treated as solving CRM identity, and the PostgreSQL identity API must not be bypassed with a bare user ID.

## 5. Required target design before any live workflow change

### 5.1 Trusted tenant binding

- Resolve the business through an authenticated server-side integration identity mapped to one enabled/verified `business_id`, or through the verified `channel + channel_account_id` mapping for an inbound customer conversation.
- Do not trust Business_ID/Customer_ID supplied by an LLM, a request body, a Sheet row with unapproved read permission, or a bare platform/user/conversation ID.
- Search: prefer the internal caller-restricted Execute Workflow Catalog Search path. Ingestion: replace UUID-only Funnel access with a verified HMAC/signature or owner-approved Header Auth credential, enforce timestamp/replay protection, and map the authenticated source principal to one Business_ID server-side. Tailscale ACL may be an additional network boundary, not the only tenant/authorization mechanism.
- CLOSED 2026-11-10 for the Tailscale handler only: the checked device's DNS name matched the n8n host and `tailscale funnel status` returned `No serve config`. Other reverse proxies/port-forward ingress paths remain outside this check.
- Fail closed for absent, invalid, disabled, ambiguous or revoked caller-to-business mapping.

### 5.2 Tenant-scoped Qdrant index

For both product and service records:
- require a trusted Business_ID during indexing;
- store it as root-level `payload.Business_ID` (the candidate payload keeps the business scope separate from the nested source-field `metadata` object);
- derive a deterministic globally unique Qdrant point ID from `Business_ID + record type + Product_ID/Service_ID` (UUIDv5 or another collision-resistant deterministic encoding), rather than using the local record ID as the global point ID;
- preserve local Product_ID/Service_ID as metadata and as the user-facing catalog key;
- ensure update/delete use the exact composite point ID and exact tenant scope.

For search:
- add Qdrant filter key `Business_ID = <server-resolved business_id>` as a mandatory `must` predicate in the receiver/loader, independent of caller filters;
- allow LLM filters only to narrow the already tenant-scoped query; reject attempts to override tenant scope or collection;
- after retrieval, verify every returned point has exact root-level `payload.Business_ID`; fail closed on a missing/mismatched tenant tag rather than passing it to Answer Core.

### 5.3 Legacy data cutover

- Do not globally query untagged legacy points after enabling tenant scoping.
- Do not assume every existing point belongs to A001 from old workflow constants.
- Establish an owner-approved source-row → Business_ID map first. Rebuild/reindex to a tenant-aware versioned collection using composite point IDs, then exact-readback per tenant.
- Keep old collections read-only/quarantined for rollback until the approved cutover and all source-row counts/hashes reconcile. Do not delete legacy points as part of the design-only step.

### 5.4 Existing integrations

Because Product Lookup, Service Lookup and Product Indexer are all visible in the same n8n instance, the preferred Phase 1 design is **internal Execute Workflow, not a search HTTP Webhook**:

- Create a dedicated internal Catalog Search worker (or equivalent shared subworkflow) with a typed Execute Workflow Trigger. Use workflow-level settings `callerPolicy=workflowsFromAList` and `callerIds=Sos2bwKzNFh1Bnoq,gONgzHHGqdCHDDge` (Product Lookup and Service Lookup only). This is a Workflow setting, not a node parameter; the current n8n node schema exposes typed `workflowInputs` on Execute Workflow Trigger v1.3, while `callerPolicy` is stored on workflow settings. Avoid unrestricted passthrough for this internal contract.
- Restrict its `callerPolicy` to an allowlist of the Product Lookup and Service Lookup workflows (and an explicitly approved parent worker if required). Do not use `any` or same-owner access by default.
- Have the internal worker validate/derive the Business_ID via the PostgreSQL claimed-inbound/batch identity API. The worker must not trust `Business_ID`, `Customer_ID`, `user_id` or tenant scope supplied only by an LLM or request body.
- Pass the mandatory Business_ID predicate into Qdrant server-side and check each returned point's tenant tag before results leave the worker.
- Keep the existing HTTP webhook routes only as a temporary compatibility boundary until a parallel inactive candidate passes and all callers are migrated; then remove/unpublish them only under an approved rollback plan.

This avoids an unnecessary cross-workflow HTTP boundary and its shared secret while keeping the search core modular and caller-restricted. It does not remove the need for tenant-aware Qdrant points or a separately authenticated ingestion path.

- Product Lookup / Service Lookup must pass a reference to trusted account/integration context; they must not create tenant authority from LLM filters.
- CRM Lookup and Customer_State should be replaced by the verified PostgreSQL identity + state read APIs as the main Phase 1 integration is built. Keep original Customer_State/CRM_Final sheets read-only.
- The ingestion endpoint must use separate authenticated source authorization and a source-to-business mapping. Product and Service indexing are separate data classes; one product route must not implicitly authorize arbitrary Service writes.

## 6. Acceptance criteria within the frozen Phase 1 register

Do not add test IDs and do not rerun green T-415/T-416/T-417/T-420 no-I/O contracts. Map these requirements into the already registered integration/persistence closure:

1. Business A and B can use the same Product_ID and Service_ID without Qdrant point overwrite or cross-return.
2. Missing/invalid/disabled caller identity is rejected before any product/service/CRM read.
3. A request for Business A cannot see Business B records even when caller filters are empty, forged or adversarial.
4. An LLM-supplied Business_ID cannot replace the server-resolved tenant predicate.
5. A legacy untagged/mismatched point cannot enter any tenant's answer evidence.
6. Product/service ingestion and delete are tenant-bound and idempotent; one tenant's update cannot alter another tenant's point.
7. CRM lookup resolves only through the current verified identity and canonical Customer_ID, not bare User_ID.
8. A read-only evidence trace shows the authenticated principal, resolved tenant, mandatory Qdrant predicate, tenant tag on each returned point and accepted retrieval count without logging secrets or raw customer content.

The existing register remains **45 scenarios: 32 PASS_CANDIDATE / 11 BLOCKED / 2 NOT RUN**. This audit changes no registered status. Any F01/F02/F03 re-scope requires explicit acceptance-criterion revision; do not silently waive the frozen criterion.

## 7. Immediate safe next actions

1. Match the checked Windows device's `Self.DNSName` from `tailscale status --json` to `desktop-60tp8ff.tail10f800.ts.net`. The checked device's `tailscale funnel status` currently returns `No serve config`; if the DNS name matches, the historical Funnel exposure is no longer active on this host. If it does not match, run the same status check on the actual n8n host.
2. Keep the current route unchanged only until the owner has a safe replacement; do not issue a probe or another request to the write-capable webhook. Before further use, require a verified HMAC/Header Auth identity and source-to-business mapping, or move ingestion to a private/internal worker.
3. Read the authoritative source permissions and current indexer projection contract. Determine the approved Business_ID source for product/service rows.
4. Build an inactive internal caller-restricted Catalog Search worker, plus a separately authenticated ingestion adapter. Keep the active Product Indexer untouched until a complete migration/rollback plan is approved.
5. Design a versioned tenant-aware Qdrant projection and deterministic composite point identity; do not mutate or migrate current collections in place without a reconciliation/rollback plan.
6. Update the shared Phase 1 architecture and frozen acceptance trace; only then build candidate synthetic Qdrant tests.

## 8. Explicit non-actions

No new webhook/HTTP request was sent. No active Product Indexer workflow, Webhook node, route, credential or setting was edited, activated/deactivated or published. No Qdrant point or collection was read/modified by a new run. No Sheet or PostgreSQL row/schema was changed. Prior saved executions 4414/4416 were inspected read-only only.
