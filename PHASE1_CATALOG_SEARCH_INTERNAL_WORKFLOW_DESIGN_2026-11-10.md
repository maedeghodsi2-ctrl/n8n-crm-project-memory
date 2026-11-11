# Phase 1 — Internal Catalog Search Workflow Design

**Date:** 2026-11-10  
**Status:** Design only; not implemented. No n8n workflow/node, Qdrant point/collection, PostgreSQL object/row, Google Sheet, Apps Script or credential was changed.  
**Scope:** Phase 1 Product/Service retrieval integration. Phase 4 indexing redesign is excluded except for the minimum tenant-safe indexing contract required by the shared catalog. Response Builder T-500 remains frozen.

## 1. Decision

Do not reuse the existing Phase 4 Business Knowledge Retrieval subworkflow `83sE08vRyxU28A8n` as this Catalog Search worker. That module targets `phase4_business_knowledge`, accepts passthrough input and uses its separate Phase 4 `Business_ID` payload convention. Phase 1 Product/Service Catalog Search requires a caller-restricted internal workflow, a PostgreSQL-derived tenant and the root-level Qdrant `Business_ID` field proven by T-491/T-492. Keep the Phase 4 module separate and unchanged.

Replace customer-facing Product/Service HTTP search webhooks with one private internal n8n subworkflow:

- New worker name: `Catalog Search — Internal`.
- Trigger: `Execute Workflow Trigger` v1.3 with typed `workflowInputs`, not unrestricted passthrough.
- Workflow settings must never use `callerPolicy=any`.
- **Strict/shared deployment profile:** when this exact n8n instance has licensed Workflow Sharing, set workflow-level `callerPolicy=workflowsFromAList` and exact `callerIds=Sos2bwKzNFh1Bnoq,gONgzHHGqdCHDDge` (Product Lookup and Service Lookup only).
- **Current instance profile:** n8n project discovery returned only one personal project and `teamProjectsEnabled=false`. If Workflow Sharing/allowlist is not licensed on this Docker instance, the only supported internal policy may be `workflowsFromSameOwner` (for a personal project, workflows created by the same user). That is a single-owner execution boundary, **not** a strict two-caller allowlist. It is acceptable only for this single-owner pilot when the worker remains Execute-Workflow-only (no Webhook, no MCP exposure) and PostgreSQL independently validates every trusted inbound/batch/lease context. Re-evaluate before any multi-user/team deployment.
- Do not silently claim same-owner policy is an allowlist. Verify the actual saved setting and caller behavior before acceptance. If neither the strict allowlist nor the explicitly approved single-owner profile is enforceable, do not create/enable the worker.
- Product and Service are two domains of the same worker; the worker selects the fixed collection from a validated domain enum. The caller/LLM cannot choose arbitrary Qdrant collection names or HTTP URLs.
- Existing `Product Indexer` stays active/unchanged while this candidate is prepared. Existing search Webhooks are retired only after every caller is migrated, a safe cutover and rollback exist, and the owner approves it.
- Catalog ingestion remains a separate capability and authorization boundary. The product-ingestion webhook must not become an implicit service-ingestion permission.

The `callerPolicy` and `callerIds` fields are workflow-level settings, not Execute Workflow Trigger node parameters. The installed n8n schema confirms that Execute Workflow Trigger v1.3 supports `workflowInputs`; Execute Workflow v1.4 accepts the corresponding declared input mapping.

The official n8n workflow-settings schema lists `callerPolicy` values `any`, `none`, `workflowsFromAList` and `workflowsFromSameOwner`; `callerIds` is a comma-separated list used with `workflowsFromAList`. The `any` option is deprecated/removed in newer n8n versions. n8n's hosting documentation says the default is `workflowsFromSameOwner` and the allowlist feature requires workflow sharing. See [workflow settings schema](https://github.com/n8n-io/n8n/blob/master/packages/cli/src/public-api/v1/handlers/workflows/spec/schemas/workflowSettings.yml) and [workflow configuration](https://docs.n8n.io/hosting/configuration/environment-variables/workflows/).

The current n8n project tool reports one personal project only and `teamProjectsEnabled=false`. n8n's workflow-sharing documentation lists Workflow Sharing as available on Pro/Enterprise Cloud and Enterprise self-hosted. The current instance's exact license entitlement was not exposed by the available read-only tools. At candidate build time, verify whether `workflowsFromAList` is actually available. If not, use the explicitly scoped single-owner profile above only for this personal pilot, not as a claim of strict caller allowlisting; a multi-user deployment must obtain Workflow Sharing/allowlist capability or use a separate execution boundary. Do not fall back to `any` or expose a public HTTP/MCP trigger.


## 1.1 Existing internal retrieval module is not the catalog worker

Workflow `83sE08vRyxU28A8n` is a separate inactive **Phase 4 Business Knowledge retriever**, not a Product/Service Catalog Search worker. It searches `phase4_business_knowledge`, uses a PUBLIC-only/privacy/document embedding profile and expects its Business_ID under `payload.metadata.Business_ID`. Its Execute Workflow Trigger uses unrestricted passthrough and validates only a non-empty caller-supplied business ID.

Do not reuse it unchanged for Phase 1 Product/Service retrieval. The passing T-491/T-492 Product/Service candidate contract is different: Qdrant tenant is root-level `payload.Business_ID`, payload index/filter key is `Business_ID`, while source attributes live under `payload.metadata`. The Phase 4 module is useful only as a pattern for embedding → Qdrant search → post-result validation, not as a tenant authority or drop-in search workflow. Phase 4 remains out of scope.

## 2. Critical caller-context finding

Current live `bale_crm 2` has a constant deployment-level `business_id=A001` from `Identify Business`, and `Build Final Tasks` preserves it. But Product/Service Query Builder agents receive only selected customer/task context and emit a narrow JSON request:

`user_id, domain, task_role, task_type, query, filters`.

The existing Execute Workflow caller nodes pass those model outputs directly into Product Lookup / Service Lookup. Those child workflows have a passthrough Execute Workflow Trigger and their Prepare nodes emit only `query`, `filters`, bare `user_id`, and `lookup_type`.

Therefore, trusted tenant and batch/lease context is currently dropped at the LLM handoff. Do not ask the LLM to produce or repeat Business_ID. The repair is a separate trusted runtime envelope retained outside the model prompt and reattached after each query-builder output using validated task correlation.

## 3. Typed input contract

The new worker accepts only two logical objects declared as workflow inputs:

### `trusted_context` — server-owned execution references

- `inbound_message_id`: UUID of the accepted canonical inbound message.
- `response_batch_id`: UUID of the currently claimed response batch.
- `worker_id`: exact PostgreSQL batch lease owner.
- `lease_generation`: exact active lease generation as bigint/integer.

No caller-supplied `business_id`, `customer_id`, `channel_account_id`, `user_id`, provider username, conversation ID or model-inferred identity is accepted as tenant authority. These are resolved from canonical stored records by PostgreSQL.

### `lookup_request` — model output after strict shape validation

- `domain`: exactly `product` or `service`.
- `task_id`: stable parent-generated correlation ID, not an identity key.
- `task_role` / `task_type`: optional bounded strings from the approved planner task.
- `query`: non-empty bounded string.
- `filters`: JSON object with domain-specific allowlisted fields only.

Reject arrays, unknown fields, wrong domain, empty query, invalid range objects, collection overrides, tenant overrides, extra URLs, and any attempt to include trusted identity fields inside the LLM request. A `task_id` may be echoed by the model for correlation, but it is checked against the original parent task and never grants access.

## 4. Safe parent handoff after the LLM — verified n8n item-link contract

A read-only inspection of saved main execution **4412** (2026-11-07) shows this existing chain:

- `Build Final Tasks` emitted one parent batch item containing trusted workflow fields and `planner_tasks[]`.
- `Split Out` emitted separate Product, Service and CRM task items, each retaining the parent-item link.
- Product/Service Query Builder Agent outputs each carried `pairedItem: { item: 0 }` pointing to that branch's single task input.
- The corresponding `Call 'Product Lookup'` / `Call 'Service Lookup'` output also retained the link to its caller input.

This is the standard n8n paired-item chain. n8n's item-linking documentation explains that each programmatic node output must identify the input item it came from; when it cannot infer the relation, the node must return `pairedItem` explicitly. See [n8n item linking for node creators](https://docs.n8n.io/data/data-mapping/data-item-linking/item-linking-node-building/).

### Required implementation

1. Keep the full trusted runtime sidecar on the parent task/batch before `Split Out` (in the target PostgreSQL-backed flow this includes accepted `inbound_message_id`, `response_batch_id`, `worker_id` and `lease_generation`). It must not be included in the LLM prompt.
2. Query Builder is a query/filter generator only. It receives the customer request and its one approved task; it must not create Business_ID, Customer_ID, inbound/batch/lease references, collection names, credential references or source locators.
3. After the Agent, use the paired-item thread to recover the exact task from its matching `Switch` branch (which itself links to the `Split Out` task) and the parent `Build Final Tasks` envelope. n8n's `.item` reference follows the linked-item thread to the matching prior item; it errors when the thread is broken or ambiguous. Do not index `.all()[0]`, join on `User_ID`, or ask the model to echo an identity or task token. See [item-linking errors](https://docs.n8n.io/data/data-mapping/data-item-linking/item-linking-errors/).
4. Deterministically validate that the recovered parent task and the actual Execute Workflow caller branch agree: Product branch → `domain=product`; Service branch → `domain=service`; query is non-empty; filters are allowlisted and narrowing-only. The caller branch, not the model, fixes domain and collection.
5. Reattach the recovered trusted sidecar and validated request into the typed Execute Workflow input. If the paired link is missing/ambiguous, the task differs from the branch, or the trusted sidecar is absent, stop before calling Lookup/Catalog Search.
6. Preserve the same mechanism on the CRM-assisted resolution branches. Their Product/Service subcalls must recover the same parent batch context; CRM User_ID alone is not a substitute.
7. The worker still independently resolves the tenant through PostgreSQL and validates the lease generation. Item linking preserves provenance inside one n8n execution; it is not itself an authentication or authorization boundary.

A `task_id` can remain a diagnostic/correlation field generated by deterministic parent code, but it is not necessary for identity restoration and must not be a model-generated security token. If a later node intentionally fans out, aggregates or reorders items, explicitly preserve/validate its paired-item contract; if an unambiguous link cannot be proven, fail closed. Do not use a positional Merge for unequal, reordered or many-to-one branches.


## 5. Internal worker node sequence

1. `When Called by Allowed Workflow` — Execute Workflow Trigger v1.3, typed inputs.
2. `Validate Catalog Lookup Envelope` — Code node validates the complete trusted_context and lookup_request shapes; fail closed before any database or Qdrant operation.
3. `Resolve Verified Business Context` — PostgreSQL call to the existing reviewed function `crm_runtime.read_customer_state_for_inbound(p_inbound_message_id, p_response_batch_id, p_worker_id, p_lease_generation)`.
   - Migration 002 defines this as `SECURITY DEFINER`, with a fixed `search_path = pg_catalog, crm_control, crm_identity, crm_runtime`; it reads no tenant identity from the LLM or request body.
   - It requires the inbound to have a current verified composite identity mapping; then it locks/validates the exact active conversation lease and batch/worker/lease_generation using `FOR SHARE`, rechecks that the identity was not revoked, and rejects a stale, expired or mismatched lease.
   - It returns the canonical `business_id`, `customer_id`, `state_version` and state document; if the customer projection is absent it returns an empty version-0 state for the verified tenant/customer.
   - Migration 002 revokes PUBLIC/direct table access and grants only the exact function EXECUTE API to role `crm_runtime`. The Catalog Search PostgreSQL node must use an owner-approved non-superuser credential that is a member of this least-privilege runtime role; it must not use `crm_app` bootstrap/superuser or direct SELECT.
   - Use only the returned `business_id` as the tenant predicate. Do not trust a business value from the caller.
   - This requires migrations 001–004 to be installed in the approved disposable test target and the least-privilege runtime credential to be provisioned. The existing owner `crm_state` has not been migrated; successful CI migration checks ran only against ephemeral PostgreSQL services. This API therefore cannot yet be run against the owner's database.
   - Important boundary: this function resolves **customer/channel identity and the active conversation lease**, not Google Sheets source connections. Do not treat it as a resolver for `source_connection_id`, spreadsheet ID, tab ID or Apps Script source principal. Those belong to the separate additive source-binding registry/API in [PHASE1_BUSINESS_SOURCE_BINDING_DESIGN_2026-11-10.md](PHASE1_BUSINESS_SOURCE_BINDING_DESIGN_2026-11-10.md).
4. `Build Tenant-Scoped Qdrant Filter` — Code node fixes collection from domain and inserts the server-derived exact root-level `Business_ID` condition as a mandatory Qdrant `must` predicate. Domain filters are appended as additional AND conditions only.
5. `Embed Catalog Query` — reuse the approved embedding model/profile and existing credential only after node/version/credential checks. Do not expose secrets in execution output.
6. `Search Qdrant` — call only the fixed internal Qdrant collection for the selected domain, with the combined mandatory tenant + narrowing filter.
7. `Validate Returned Tenant` — reject every result whose `payload.Business_ID` is missing or differs from the PostgreSQL-derived tenant. Do not silently drop a mismatch and then return partial results; treat it as an integrity failure and route to review.
8. `Project Product/Service Evidence` — return the same compact `products[]` or `services[]` schema expected by the existing Lookup consumers, plus bounded diagnostic references with no raw secret or unnecessary customer content.

If current customer state function grants do not allow Catalog Search to execute the read, add a narrowly scoped `SECURITY DEFINER` tenant-context resolver in a later additive migration. Do not grant direct table SELECT to the workflow role and do not edit frozen migrations 003/004.

## 6. Tenant-aware Qdrant data prerequisite

The source-to-tenant authority for any index build is not the LLM or the current logical `data_sources` JSON labels. Use the verified source connection and per-domain source binding defined in [PHASE1_BUSINESS_SOURCE_BINDING_DESIGN_2026-11-10.md](PHASE1_BUSINESS_SOURCE_BINDING_DESIGN_2026-11-10.md). For the first A001 pilot, the owner must verify one workbook-to-A001 binding and exact physical tabs (`product` and `Services`) before any reindex. A shared workbook requires row-level Business_ID; current sheets do not have that field.

The worker above cannot return safe results until the index is tenant-aware:

- Every product/service point must include exact root-level `payload.Business_ID`; Qdrant tenant index/filter key is `Business_ID`. Source fields remain under `payload.metadata`.
- Point ID must be deterministic and globally unique from `Business_ID + record_type + local Product_ID/Service_ID`; local IDs remain metadata and user-facing catalog IDs.
- Search always requires Qdrant filter key `Business_ID=<server-derived tenant>` and verifies each returned `payload.Business_ID` after Qdrant responds.
- Same local Product_ID or Service_ID may exist in two businesses without overwriting.
- Untagged legacy points are excluded. Do not infer their tenant from hard-coded A001 or from a single current test Sheet.
- Rebuild into versioned tenant-aware collections only after an owner-approved source-row → Business_ID mapping, record count/hash reconciliation, exact per-tenant read-back and rollback plan.

## 7. Source ingestion stays separate

The current Product Indexer ingestion Webhook is a distinct write path. Historical executions 3437/3438 show successful product Qdrant PUTs via public Funnel on 2026-10-29. The owner has now confirmed that the exact n8n host's Tailscale DNS name is `desktop-60tp8ff.tail10f800.ts.net.` and `tailscale funnel status` returns `No serve config`; the current Tailscale Funnel/Serve handler gate is closed for this host. Other ingress mechanisms have not been audited.

Before future external Apps Script ingestion:
- require an authenticated source principal (HMAC-SHA256 signature over timestamp + canonical raw body, or owner-approved Header Auth plus equivalent anti-replay nonce);
- validate timestamp/window and deduplicate a source event/nonce in PostgreSQL;
- map authenticated source principal to exactly one enabled Business_ID server-side;
- require source schema/version and explicit Product_ID/Service_ID scope;
- write tenant metadata and deterministic composite Qdrant point ID;
- keep Product and Service write permissions separate.
A UUID webhook path is not authentication. Do not expose secrets or the full webhook UUID in logs or docs.

## 8. Existing workflow impact and cutover

- Product Lookup (`Sos2bwKzNFh1Bnoq`) and Service Lookup (`gONgzHHGqdCHDDge`) are currently inactive child workflows with passthrough Execute Workflow Trigger and HTTP search nodes targeting the Tailscale hostname. Their callers in `bale_crm 2` are also not an operational live path.
- Main `bale_crm 2` remains inactive/unpublished and unchanged.
- Active Product Indexer (`HWl3w4iMas70Owsq`) stays as-is during candidate preparation.
- Build and test the new Catalog Search worker as a separate inactive draft. It is not release-ready without the DB schema, runtime role, source mapping and Qdrant projection prerequisites.
- Then update both Lookup children to accept trusted_context + lookup_request and call the internal worker using a typed Execute Workflow node. Only after both children pass does the main Answer Core need to be pointed to them; keep response/Guard logic untouched.
- Remove old HTTP customer-search webhooks only after caller migration, negative tests and rollback approval. Keep the separate source-ingestion function governed by its own auth plan.

## 9. Acceptance mapping (no new test IDs)

Use the frozen 45-scenario register only:
- B01–B05: trusted ingress identity and composite Business/Channel/Account/Customer scope; include same platform-user in two accounts.
- D01/D02/D06/D07: lease-bound context read, concurrent state and durable read-back.
- F01/F02/F03/F04: trusted context survives the LLM lookup path; missing/forged context stops before retrieval; main remains untouched; inactive candidate isolation.
- G01–G03: tenant-aware synthetic Qdrant index/readback/rollback only on an explicitly approved disposable target.
- Existing T-415/T-416/T-417/T-420 no-I/O route contracts remain frozen; do not rerun them. No new test ID or test-count expansion is authorized by this design.

## 10. Explicit blockers before candidate build/run

1. Owner-approved source ownership model and verified source connection/domain binding → Business_ID (one workbook per tenant is recommended for current schemas; a shared workbook needs row-level Business_ID).
2. Owner-approved Qdrant versioned rebuild and legacy-point quarantine/rollback plan using the source binding and exact source census.
3. PostgreSQL migrations 001–004 installed/rehearsed on a fresh disposable target, plus least-privilege runtime role and credential. Do not apply DDL to the existing `crm_state` volume.
4. M005 retention policy values and M005/M006 sequence decision remain separate open gates for the full Phase 1 runtime.
5. Exact n8n item-linking implementation for task_id/context reattachment must be verified before node wiring.
6. Candidate remains inactive/unpublished; no real receive/send, no operational customer-data writes and no legacy collection mutation.

Until items 1–3 and 5 are resolved, the workflow definition can be designed but should not be created as a misleading executable shell.
