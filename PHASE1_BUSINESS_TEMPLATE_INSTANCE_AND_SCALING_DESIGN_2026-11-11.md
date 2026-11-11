# Phase 1 — Business Template, Dedicated Instances, and Horizontal Scaling
**Date:** 2026-11-11  
**Status:** Target architecture proposal aligned to the owner's clarified requirement; design-only. No workflow, infrastructure, database, Sheet, or Qdrant changes are authorized by this document.

## 1. Owner requirement and architectural interpretation

The system must support many different businesses without rebuilding the workflow graph for each new business. At the same time, the workflows serving a business are to be dedicated to that business, and one business may need multiple workflows / concurrent processing capacity to serve a large number of customers.

The target therefore has three distinct concepts:

1. **Reusable template pack:** shared, versioned workflow blueprints and contracts. Core logic is authored and maintained once.
2. **Business deployment / bundle:** a set of dedicated workflow instances materialized from those templates for one Business_ID. Business-specific settings, source bindings, channel accounts and credentials are attached here.
3. **Execution capacity:** n8n execution workers process runs of those workflow instances concurrently. Additional worker processes increase platform capacity without cloning the same workflow logic.

These concepts must not be conflated. In particular, "one workflow bundle per business" does not mean "one workflow per business", and "more concurrent executions" does not require multiplying identical end-to-end workflows.

## 2. Recommended target model

### 2.1 Template pack — one maintained source of logic

Maintain canonical templates for the workflow roles below. Templates contain no A001-specific constants, live workbook IDs, channel tokens, API secrets, customer IDs, or hard-coded credentials.

- Business Ingress / Channel Adapter
- Inbound Event Normalizer and Idempotency Gate
- Conversation Orchestrator
- Customer State Resolver
- CRM Question Prioritizer
- Product Evidence
- Service Evidence
- Response Strategy
- Response Writer
- Final Response Guard
- CRM State Commit / Customer Update
- Outbound Delivery / Outbox Dispatcher
- Catalog Search (private internal worker)
- Source Sync Scheduler and Source Snapshot Worker
- Error / Retry / Recovery / Operational Audit

Each template has a stable contract, version, input/output schema, credential slots, configuration schema, failure semantics and bounded acceptance tests. Keep template changes centralized. A business deployment pins a known template version and is upgraded through a controlled rollout rather than by ad-hoc edits to each copy.

### 2.2 Dedicated business bundle — one logical deployment per business

For each Business_ID, provision the required workflow instances from the template pack. A deployment may contain multiple distinct workflows because the responsibilities are modular.

Example bundle for A001:

- `BIZ-A001-01-INBOUND-BALE`
- `BIZ-A001-02-CONVERSATION-ORCHESTRATOR`
- `BIZ-A001-03-CUSTOMER-STATE`
- `BIZ-A001-04-PRODUCT-EVIDENCE`
- `BIZ-A001-05-SERVICE-EVIDENCE`
- `BIZ-A001-06-RESPONSE-STRATEGY-WRITER-GUARD`
- `BIZ-A001-07-CRM-COMMIT`
- `BIZ-A001-08-OUTBOUND-DISPATCH`
- `BIZ-A001-09-CATALOG-SEARCH`
- `BIZ-A001-10-SOURCE-SYNC`

This is an illustrative logical split, not a final node count or authorization to create these workflows. Some small roles may be combined where a clear contract and independent scaling need do not justify another workflow. Heavy or security-sensitive roles remain separate.

The next business (for example B002) is provisioned from the same templates with a new Business_ID, its own verified channel-account mapping, Business Profile/configuration, physical source bindings, credential references, and tenant-scoped search identity. It must not require rebuilding or manually rethinking the workflow graph.

Business-specific behavior belongs in versioned configuration and registered resources, not in forks of the core prompts or code. Configuration includes domain enablement, tone, greeting, language, response policy, fields/mappings, price/currency conventions, service/product coverage, channel account, rate limits and approved source bindings.

### 2.3 Business-specific resources and data boundary

Each business deployment must resolve to exactly one trusted Business_ID through a server-controlled channel-account / integration mapping. A Business_ID supplied in a webhook body, customer text, LLM output, or untrusted workflow input is never tenant authority.

For each business, maintain a control-plane registry that links:

- Business_ID and lifecycle state;
- business configuration/profile version;
- verified channel account(s);
- approved source connections and per-domain source bindings;
- fixed credential references and allowed operations;
- workflow bundle/template versions;
- tenant-scoped catalog/search identity;
- rate/concurrency policy and operational state.

For the current Product and Services tab schemas, the recommended source arrangement remains one workbook per Business_ID, with separate Product and Service bindings inside that business's workbook. A shared workbook is acceptable only after every relevant row has an authoritative Business_ID and the adapter validates it. This source-file decision is independent of the number of workflows or worker processes.

All workflows serving the same business use that business's registered resources. Multiple replicas must not get separate customer histories, independent CRM copies, separate unsynchronized Google Sheets, or unrelated Qdrant identities. PostgreSQL is the durable coordination and customer-state authority in the target design; Google Sheets remains an approved source/configuration surface and, where retained, a controlled reporting/export surface—not a concurrent lock or queue.

Catalog projection keeps root-level `payload.Business_ID`, mandatory tenant filters and deterministic composite point identity derived from Business_ID + domain + local record ID. A business-specific workflow is an additional boundary, not a substitute for tenant checks and authorization in the database and vector layer.

## 3. Business workflow composition

The business bundle is intentionally modular:

1. **Ingress:** one trusted receiver per registered channel/account path. It authenticates/maps the channel account, normalizes provider data, and stores the inbound event idempotently. It does not invoke every AI role inline before durable acceptance.
2. **Orchestrator:** claims an accepted event, resolves the active conversation and customer state, and selects the required processing path. It is responsible for ordering and coordination, not for duplicating every domain prompt.
3. **Analysis/evidence roles:** Customer State and CRM Question analysis may run in parallel with conditional Product Evidence and Service Evidence. Each role receives only its compact assigned projection.
4. **Response roles:** Strategy composes the analyses; Writer drafts the reply; Guard validates evidence, coverage, business policy and prohibited claims.
5. **CRM commit:** commits the accepted customer message, final response, and essential next-answer state through a single versioned/idempotent state transition. It removes questions answered by the new message and keeps only material unknowns.
6. **Outbound dispatcher:** sends only a guarded, committed response through a durable outbox. Retries must not create duplicate messages.
7. **Source sync:** runs independently from inbound customer response. Each source-sync job is bound to one verified source binding; it must not block or run inside the customer reply path.

The response path and the source-indexing path have different service levels and privileges. Source ingestion must never become an unauthenticated side door to customer-facing retrieval.

## 4. Scaling: workflow modularity vs execution replicas

### 4.1 First scaling lever: n8n queue mode

For high-volume execution, the default recommendation is to scale the n8n execution layer rather than copy the full workflow bundle repeatedly.

In n8n queue mode, the main process receives triggers and creates executions; Redis holds pending execution jobs; available n8n worker processes execute workflow runs and write results to the shared n8n database. More worker processes can be added or removed to increase or reduce execution capacity. Worker concurrency is separately configurable. n8n's current documentation gives a default worker concurrency of 10 and warns that too many low-concurrency workers can exhaust the database connection pool.

This means one A001 workflow bundle can serve many customer conversations concurrently through the execution worker pool. A second business can have its own dedicated workflow bundle while sharing the same n8n execution infrastructure, subject to the isolation and capacity policy below.

**Important separation of data stores:** n8n's own internal database and the application database `crm_state` have different responsibilities. Do not silently repurpose the customer-state database as n8n's internal execution database. Queue-mode deployment must use the n8n-supported shared database/Redis architecture, and the exact local Docker Compose state must be inspected before any infrastructure change. n8n documents that distributed queue mode is not supported with SQLite as the shared execution database.

Official reference: https://docs.n8n.io/hosting/scaling/queue-mode/ (checked 2026-11-11). The exact installed n8n version, current execution mode, Redis availability, n8n internal database backend, backup/restore plan and deployment license must be verified against the live environment before adopting queue mode.

### 4.2 Optional second scaling lever: dedicated application-level replicas

Create additional business-scoped copies of a particular worker workflow only when measurements show a need for a separate workload, credential, provider rate limit, latency objective, or business-level capacity boundary.

Examples:
- separate Product Evidence replicas for high-volume product questions;
- separate outbound dispatch capacity when provider send rate is the bottleneck;
- separate Source Snapshot Reader identities when source-sync concurrency is needed.

These are **role-specific replicas**, not copies of the entire end-to-end business flow. The ingress and customer conversation ownership remain singular per registered channel path. Each replica is created from the same template and registered to the same business deployment, but receives only the exact role permissions and resource references it needs.

For Source Snapshot Reader specifically, the database worker-login mapping in `crm_control.source_reader_workers` remains an application-level capability identity. It must not be confused with an n8n queue worker process. If the application creates more separately authorized source-reader identities, each identity must have its own registered PostgreSQL login/credential mapping as specified in the source-sync contract. Merely adding an n8n infrastructure worker does not create a new database worker identity.

### 4.3 Load fairness and tenant isolation

A shared n8n queue provides execution capacity, but should not be treated as a per-business fairness or data-isolation guarantee. The application must enforce explicit per-business limits and operational policy:

- maximum active executions / queued work per Business_ID;
- maximum concurrent LLM calls and provider rate limits per business and provider credential;
- bounded retry/backoff and dead-letter/review states;
- alerting on queue age, queue depth, worker utilization, failures and database pool pressure;
- optional separate n8n instance / infrastructure pool only when strict capacity or contractual isolation is required.

Do not create a dedicated n8n deployment per business by default. It multiplies infrastructure, upgrades and operational overhead. Use one shared n8n installation with dedicated business workflow bundles and enforced data/credential boundaries as the initial target; reserve separate deployments for a business that requires stronger infrastructure isolation.

## 5. Conversation correctness under concurrency

Parallel processing is permitted across different conversations. Concurrent state mutation for the same conversation is not.

The durable inbound path must:

1. Enforce a unique provider idempotency key, such as provider + channel account + provider message/update ID.
2. Assign a stable conversation/customer partition key derived from the verified business and channel identity.
3. Preserve provider message order where available; use a durable sequence/received timestamp policy where it is not.
4. Permit only one active state-changing response lease per conversation (or an equivalent serialized lane).
5. Read the current state version and commit with a version check / row lock; stale workers must retry or re-resolve rather than overwrite newer state.
6. Store the generated reply in a durable outbox with an idempotency key before sending.
7. Mark delivery only after an explicit provider success result; retry the same logical outbox item without creating a second customer response.

Thus, if one customer sends "سلام" and immediately sends a product/price question, the system must preserve both messages in order and avoid two independent workers writing conflicting Customer_State or sending out-of-order replies. Different customers of the same business can proceed concurrently.

LLM analysis may fan out in parallel inside a single leased conversation, but all branch outputs must be tied to the same trusted task/batch and exact conversation state version. The final Guard and CRM commit remain downstream gates.

## 6. Provisioning and lifecycle for a new business

The repeatable onboarding path should be:

1. Create the Business_ID and initial business lifecycle/configuration record.
2. Register and verify the channel account; resolve channel identity to exactly one Business_ID.
3. Register approved Product, Service and other source bindings, with exact workbook/document/tab identifiers and fixed read-only source principal.
4. Create per-business credential references and restrict each to the relevant operation/resource.
5. Materialize the business workflow bundle from pinned template versions; apply only configuration and registered resource references.
6. Validate all workflow contracts, caller rules, credentials, tenant filters, outbox/idempotency and error paths.
7. Run a bounded synthetic acceptance suite for greeting, product, service, unknown/missing facts, retrieval failure, concurrent same-conversation messages, parallel different customers, duplicate provider events and send retry.
8. Keep the deployment disabled until all gates pass; then enable only the approved channel routes and dispatchers.
9. Record template versions, configuration version, source-binding IDs, workflow IDs and approval references in the deployment registry so rollback and future upgrades are deterministic.

A future provisioning tool may automate these steps. Do not build a generic workflow that dynamically accepts arbitrary workbook IDs, credentials or Business_ID values from an onboarding payload.

## 7. Versioning and upgrades

- Canonical templates are versioned independently from each business's configuration.
- Every business bundle pins a compatible template release and configuration-schema version.
- Template upgrades are prepared once, validated against synthetic fixtures, deployed to a non-production business candidate, then rolled out to business instances in controlled batches.
- Business-specific prompt/configuration changes must not fork shared template logic unless the difference is genuinely a business policy.
- Retain the previous known-good bundle/config/template version for rollback.
- Keep the test register finite and versioned; template changes create targeted regression coverage, not unbounded new test loops.

## 8. Explicit anti-patterns

Do not:
- rebuild the complete workflow graph manually for every new business;
- hand-maintain divergent copies of prompts/code for different businesses;
- clone the whole end-to-end workflow N times just to increase concurrency;
- let each replica maintain a separate CRM/customer-state copy;
- let multiple workers write the same customer state or send directly without a lease and idempotent outbox;
- treat workflow folders, workflow names, or an A001 hard-coded constant as the security boundary;
- accept Business_ID, workbook IDs, credential IDs, collection names or caller-selected modes from customer/LLM/body input;
- make Product Indexer or another public Webhook a fallback for internal workers;
- scale worker count without measuring queue depth, execution latency, provider limits, PostgreSQL connection capacity and retry behavior.

## 9. Fit with current Phase 1 state and gates

This document changes the target deployment/scaling model; it does not waive the previously documented safety gates.

- Main `bale_crm 2` remains inactive/unpublished.
- Active `Product Indexer` remains unchanged until a replacement, tenant-aware rebuild and rollback are approved.
- No local M001–M004 application or runtime credential has been performed/authorized; CI evidence is not a live deployment.
- M005 retention values and M005/M006 sequencing remain owner decisions.
- A001 workbook ownership, exact workbook/tab IDs and fixed read-only Google principal remain unverified/awaiting approval.
- Source Sync's one-job/one-binding lease and resolver contract remains canonical.
- Exact n8n internal caller-policy support must be checked on the installed instance before creating internal subworkflow candidates.
- The current Docker Compose must be reviewed read-only to establish whether n8n uses queue mode, Redis, and a supported shared internal database. Do not change Docker/Redis/Postgres settings in this review.
- The current n8n account is a personal project with team projects disabled; folders/naming are organizational conventions, not hard isolation between businesses.

## 10. Next design/verification sequence

1. Freeze the template catalog and stable contracts for the Phase 1 response and data paths.
2. Define a machine-readable Business Deployment Configuration schema and a registry linking Business_ID, workflow bundle version, channel account, source bindings and credential references.
3. Map A001's existing `bale_crm 2` to the template roles without changing the live graph; identify which existing nodes map to each template/role and what belongs in configuration.
4. Review the current Docker Compose read-only: n8n version, internal DB backend, `EXECUTIONS_MODE`, Redis service/configuration, shared volumes, encryption key consistency, backup and rollback. Do not print or store secret values.
5. Decide whether to first run A001 as one bundle with ordinary execution mode or prepare a queue-mode deployment after all infrastructure prerequisites are verified.
6. Only after owner gates, build one non-production A001 candidate from templates and validate it before any production routing.
7. Scale by adding n8n worker processes first; add business-scoped role replicas only in response to measured bottlenecks and explicit capacity/isolation needs.

## 11. References

- n8n Queue Mode: https://docs.n8n.io/hosting/scaling/queue-mode/
- n8n Workflow Sharing availability and credential implications: https://docs.n8n.io/workflows/sharing/
- Related project contracts: `PHASE1_SOURCE_SYNC_JOB_AND_RESOLVER_CONTRACT_2026-11-11.md`, `PHASE1_RUNTIME_ARCHITECTURE_INTEGRATION_RECONCILIATION_2026-11-10.md`, `ANSWER_SYSTEM_DESIGN.md`.


## 12. Read-only mapping of the current A001 draft (2026-11-11)

The live read-only n8n detail of `bale_crm 2` (`5JoiNHqrA5YFLnYS`) reports 79 draft nodes, version `29891f5a-6702-43e5-a485-e6567da7a465`, inactive, and no active/published version. This is an as-is role map, not a proposal to recreate every group as a separate workflow.

| Target role | Existing nodes / workflow pieces | Assessment |
|---|---|---|
| Business configuration and knowledge | `Load Business Profile`, `Build Business Profile`, `Knowledge Builder` | Existing starting point for a business configuration adapter. Remove A001-specific assumptions from the reusable template; resolve configuration by trusted deployment identity. |
| Bale ingress | `Bale Inbound Webhook`, `Normalize Bale Ingress`, `Hash Bale Payload`, `Finalize Bale Ingress` | Existing ingress segment. Needs durable idempotent acceptance and trusted channel-account→Business_ID mapping before release. Keep a single ingress path per registered account; do not clone ingress for every worker. |
| Planning and orchestration | `Identify Business`, `Planner Agent`, `Request Validator`, `Parse Validator Output`, `Task Generator Agent`, `Build Final Tasks`, `Split Out`, `Switch`, `Build Resolved Lookup Items`, related `Merge*`/routing nodes | Much of the orchestration already exists in the main graph. Convert business constants to resolved configuration and preserve verified paired-item provenance. Keep one logical orchestrator per business bundle. |
| Existing CRM retrieval | `Load Customer State`, `Build Customer Context`, `Prepare Customer Input`, `Merge Customer State`, `CRM Dependency Check Agent`, `CRM Assist Query Builder`, `Resolution Agent`, `Call 'CRM Lookup'` / `Call 'CRM Lookup'1` | Existing CRM-related reasoning/retrieval, but the current graph still has Google Sheets reads. The target PostgreSQL state resolver/commit is a later controlled replacement; do not let parallel answer workers commit conflicting state. |
| Product/Service query and lookup | `Agent 1: Product Query Builder`, `Agent 2: Service Query Builder`, `Enforce Configured Relation Filters`, `Call 'Product Lookup'`, `Call 'Service Lookup'`, plus Product/Service subworkflows | Existing modular call boundaries are present. Product and Service Lookup are four-node inactive subworkflows using HTTP gateway calls; their current gateway is not the final tenant-safe internal Catalog Search worker. Preserve the contracts where valid, replace the unsafe receiver only after the tenant-safe identity/Qdrant migration is ready. |
| Answer pipeline | `Build Answer Context`, `Customer State & Style Analyst`, `CRM Question Prioritizer`, `Product Evidence Analyst`, `Service Evidence Analyst`, `Response Strategy Agent`, `Response Writer Agent`, `Build Response Planning Context`, `Build Response Writer Context`, `Response Guard` | This is already the modular six-role answer design inside the main graph. Do not rebuild it from scratch. First define stable input/output contracts and decide which high-cost or independently privileged stages need their own child workflow. |
| Outbound delivery | `Prepare Bale Outbound`, `Bale Outbound Eligible`, `Bale Send Message`, `Bale Send Skipped`, `Finalize Bale Send Result` | Existing send segment. It must sit behind the guarded durable outbox and delivery-confirmation semantics. Current sender URL contains an embedded secret; rotate/move it to managed secret storage before any release. |
| Source ingestion/indexing | Active separate workflow `Product Indexer` (`HWl3w4iMas70Owsq`, 13 nodes, three webhook triggers) | This is not a safe template for new businesses: its current public webhook paths lack authentication and the live audit found missing mandatory tenant scoping. Keep unchanged until replacement, tenant-aware rebuild, cutover and rollback are approved. Source Snapshot remains a separate trusted worker path. |

### 12.1 What this tells us

- The current A001 graph already contains most core response capabilities, including the six-part answer pipeline. The next architecture task is **separation of reusable logic from business configuration and controlled workflow boundaries**, not a rewrite of the answer system.
- The existing Product / Service / CRM Lookup children show that internal modular calls are already part of the design. We should extend the same pattern only where it improves ownership, security, or independent scaling; splitting every agent into its own workflow would add orchestration overhead without automatically increasing execution capacity.
- The exact workflow bundle should be decided from stable responsibility boundaries and credential privileges. The 10-name A001 example above is an illustrative deployment map, not a mandatory ten-workflow target.
- Keep the 79-node draft inactive/unpublished. Do not use active Product Indexer as the template for another business. No nodes, settings, credentials, executions or external records were changed during this mapping.


## 13. Minimum recommended workflow bundle per business

The logical bundle should be large enough to create clean trust/credential/scale boundaries, but not split every Code/AI node into a separate workflow. The following is the initial minimum target for one business. The same templates are materialized with different business configuration and resource references for B002, B003, etc.

| Per-business workflow | Responsibility | Input boundary | Output boundary / forbidden side effects |
|---|---|---|---|
| `BIZ-{ID}-INGRESS-{CHANNEL}` | Receive provider events, authenticate/map the account, normalize and idempotently accept inbound messages | Raw provider event + verified transport identity | Durable `inbound_message_id` / duplicate outcome. No LLM work and no customer-state overwrite. One active ingress route per registered account. |
| `BIZ-{ID}-CONVERSATION-ORCHESTRATOR` | Claim ordered inbound work, serialize one conversation, resolve current state and config, coordinate Answer Core, commit result | Accepted inbound ID and database-derived lease/context references | One committed response result / outbox intent or a bounded review/failure state. No direct provider send. |
| `BIZ-{ID}-ANSWER-CORE` | Run Planner + Customer State + CRM Questions + Product Evidence + Service Evidence + Strategy + Writer + final Guard | Typed, bounded customer/context/business-policy projection plus trusted sidecar references kept outside model prompts | Guarded answer + structured evidence/coverage/CRM proposals. No Sheets write, database commit, or message send. Keep the six-role answer logic as one coherent template initially; split later only when measurement or privilege requires it. |
| `BIZ-{ID}-CATALOG-SEARCH` | Private Product/Service search and evidence retrieval | Typed query request + trusted inbound/batch/worker/lease references; tenant derived from PostgreSQL | Tenant-verified evidence and bounded retrieval status. No public Webhook, no caller-selected collection, no CRM write. Product and Service may use fixed-domain wrappers over one typed core. |
| `BIZ-{ID}-OUTBOX-DISPATCH` | Claim committed outbound intent, send through exactly one approved provider account, record confirmed provider outcome | Exact outbox ID + delivery lease + server-resolved channel account | Provider outcome and dedup status. Holds sender credential; cannot create/modify answer or CRM state. |
| `BIZ-{ID}-SOURCE-SYNC-CONTROLLER` | Schedule/approve one source-binding sync job at a time | Registered binding reference + idempotent request/approval metadata | DB-owned `sync_job_id`. Cannot read Sheets or write Qdrant. |
| `BIZ-{ID}-SOURCE-SNAPSHOT-READER` | Claim and resolve one source-sync job, read one exact workbook/tab binding, validate full snapshot and reconcile tenant projection | Only `sync_job_id + worker_id + lease_generation` from the source job contract | Bounded sync outcome/readback result. Separate source-reader DB capability; never runs in the customer reply path. |
| `BIZ-{ID}-ERROR-RECOVERY` (or shared centrally managed error handler) | Sanitize diagnostics, alert, route retry/review work | Workflow/run correlation IDs and safe diagnostics | Alert/retry/review reference. Must not contain secret/customer raw data or retry a non-idempotent action blindly. |

### 13.1 What should stay inside the orchestrator initially

Do not turn every current LLM agent into a separate workflow just because it is a separate role. Keep these stages together inside the Answer Core template initially:

- Customer State & Style Analyst;
- CRM Question Prioritizer;
- Product Evidence Analyst and conditional Product branch;
- Service Evidence Analyst and conditional Service branch;
- Response Strategy Agent;
- Response Writer Agent;
- Response Guard.

They already form one bounded response contract: parallel analyses → strategy → writer → Guard. Preserve the current tested behavior, prompt versions and evidence lineage. A child-workflow boundary is justified where it changes security/credential ownership, can be scaled independently, or has an independently testable/reusable input/output contract—not merely to make the workflow canvas smaller.

### 13.2 Which parts should be separate from the beginning

- Provider ingress and provider send must be separate from Answer Core because they have distinct trust, retry, and credential boundaries.
- Product/Service Catalog Search must be a private internal boundary with its own tenant proof, read-only capability and typed contract.
- Source Sync must be a fully separate control path from customer response, with its own scheduler/reader capabilities and one-binding leased jobs.
- The CRM persistence API may be called directly through least-privilege PostgreSQL functions by the orchestrator; a separate n8n workflow is optional. Do not create another workflow unless it provides an actual reuse/permission/ownership benefit.

This gives a coherent 7–8 workflow business bundle, not a mandatory number of workflows. A business can receive additional dedicated role replicas later without changing the core contract.

