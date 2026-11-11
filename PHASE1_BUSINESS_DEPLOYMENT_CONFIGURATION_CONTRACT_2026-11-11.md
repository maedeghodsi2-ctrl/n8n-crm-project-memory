# Phase 1 — Business Deployment Configuration and Registry Contract
**Date:** 2026-11-11  
**Status:** Conceptual contract for architecture review; no DDL, n8n resources, credentials or business data changed.

## 1. Purpose

A new business must be onboarded by registering its data/configuration and materializing a dedicated workflow bundle from shared templates. It must not require rebuilding the business logic or editing a collection of hard-coded constants.

This contract separates three data planes that must not be collapsed into one Google Sheet row or LLM prompt:

1. **Business Profile / Behavior Configuration** — safe business knowledge and response policy used by workflow logic and, in bounded projections, the LLM.
2. **Business Resource and Authorization Registry** — trusted channel-account mappings, source connections/bindings, credentials references, vector tenant identity and operational grants. This is not LLM-visible.
3. **Business Workflow Deployment Manifest** — which template release and business-specific workflow IDs/versions serve the business, plus operational capacity and lifecycle state. This is not a customer-controlled input.

The current `Business_Config_Master` remains the starting source for the first plane, not the authority for the other two.

## 2. Canonical ownership of information

| Information | Canonical owner | May enter LLM context? | Notes |
|---|---|---:|---|
| Business_ID, lifecycle status | PostgreSQL control-plane registry | No, except a server-derived non-authoritative display field if needed | Immutable after deployment activation; resolved from verified channel/inbound identity. |
| Business name, description, domain profile | Business Profile | Yes, bounded | Use the active version approved for the deployment. |
| Tone, greeting, language, response rules | Business Profile / response configuration | Yes, bounded | Explicit business settings override general prompt behavior. |
| Domain configs, field mappings, relation rules, indexer configs | Versioned business configuration | Only the specific relevant projection | Existing logical groups: `domain_configs`, `field_mappings`, `relation_rules`, `indexer_configs`. |
| Product/Service/CRM source labels | Legacy business config only | No | Current `data_sources` values are logical aliases, not operational locators. |
| Source connection, spreadsheet ID, exact tab ID, schema and record-ID field | Source-binding registry | No | Resolved by the DB-owned source-sync job or approved source-read API. |
| Google/Groq/Bale credential values | n8n credential store / approved secret manager | Never | Never store secrets in Sheets, prompt context, webhook bodies, logs or workflow JSON. |
| Credential reference / credential binding mode | Control plane / deployment manifest | No | Opaque administrative reference only; not a runtime-selectable n8n credential ID. |
| Channel account → Business_ID | Verified channel-account registry | No | Determines tenant authority; no body/LLM Business_ID accepted. |
| Template release and workflow version IDs | Deployment registry | No | Pins a business bundle to a tested template release. |
| Concurrency, rate limits, retry budgets | Operational policy registry | No | Enforced before/around provider calls and state mutations. |
| Qdrant tenant identity and projection version | Catalog control-plane / source projection | No | Root-level `payload.Business_ID`; mandatory tenant predicate. |
| Retention policy reference | Approved retention registry | No | Must resolve to owner-approved M005 policy records. |

## 3. Three canonical records

### 3.1 Business behavior configuration

This is the business's functional profile, versioned independently from workflows. Preserve the known current logical groupings from `Business_Config_Master`:

- business identity/profile and configuration status/version;
- `domain_configs`;
- `field_mappings`;
- `relation_rules`;
- `indexer_configs`;
- response style and policy fields, such as the configured currency unit where explicitly defined;
- logical `data_sources` aliases only for backward-compatible display/mapping during transition.

It must not store operational Google resource IDs, OAuth credentials, API keys, tokens, arbitrary Qdrant collection names, or user-supplied executable configuration. The current A001 row has `config_status=active`, `config_version=1`; its Product/Service/CRM `data_sources` contain logical source labels and are not usable as source authorization.

Business behavior configuration is versioned and validated against a schema before it can become active. Unknown fields are rejected or quarantined; do not silently pass an arbitrary JSON blob into prompts or code nodes.

### 3.2 Business resource / authorization registry

The resource registry is the authority for what the business can access. It consists of separately governed entities rather than one free-form settings object:

- `channel_accounts`: verified provider/channel account binding to exactly one Business_ID and canonical account identity.
- `source_connections`: one verified source resource and its static credential profile reference, scoped to one Business_ID.
- `business_source_bindings`: one Business_ID + domain binding with exact workbook/document and tab locators, schema version, record-ID field and allowlisted field-map version.
- `source_principals` / event receipts: optional authenticated Apps Script or other source notifier identities; not required for first scheduled snapshot.
- `source_sync_jobs`: database-owned one-binding job, mode/status and fenced worker lease; worker caller cannot choose tenant, source locator or mode.
- `credential_bindings`: opaque references describing which approved static n8n/vault credential is attached to which workflow role. A credential ID is not passed into a Google/Groq node dynamically from customer data.
- tenant-bound catalog projection/search policy: Business_ID, domain, schema/projection version and safe collection/index policy.
- retention policy references: point only to approved M005 classes and lifecycle decisions.

The existing Business Source Binding and Source Sync contracts remain authoritative for source access. This document does not redefine them.

### 3.3 Business workflow deployment manifest

This records the materialized workflow bundle for a business. A conceptual record is:

```json
{
  "business_id": "A001",
  "deployment_id": "<server-generated-deployment-id>",
  "deployment_revision": 1,
  "lifecycle_status": "draft",
  "template_pack": "phase1-crm",
  "template_release": "<approved-template-release>",
  "business_config_version": 1,
  "workflow_bundle": {
    "ingress": {"workflow_ref": "<workflow-ref>", "version_ref": "<version-ref>"},
    "orchestrator": {"workflow_ref": "<workflow-ref>", "version_ref": "<version-ref>"},
    "product_evidence": {"workflow_ref": "<workflow-ref>", "version_ref": "<version-ref>"},
    "service_evidence": {"workflow_ref": "<workflow-ref>", "version_ref": "<version-ref>"},
    "response_core": {"workflow_ref": "<workflow-ref>", "version_ref": "<version-ref>"},
    "crm_commit": {"workflow_ref": "<workflow-ref>", "version_ref": "<version-ref>"},
    "outbound_dispatch": {"workflow_ref": "<workflow-ref>", "version_ref": "<version-ref>"},
    "catalog_search": {"workflow_ref": "<workflow-ref>", "version_ref": "<version-ref>"},
    "source_sync": {"workflow_ref": "<workflow-ref>", "version_ref": "<version-ref>"}
  },
  "channel_account_refs": ["<verified-account-ref>"],
  "source_binding_refs": {
    "product": "<verified-binding-ref>",
    "service": "<verified-binding-ref>"
  },
  "model_policy_ref": "<approved-model-policy-ref>",
  "capacity_policy_ref": "<approved-capacity-policy-ref>",
  "retention_policy_ref": "<approved-retention-policy-ref>",
  "approval_refs": []
}
```

This is a schema illustration only. Placeholder references are intentionally not live IDs or credentials. The final schema and whether these fields are stored as relational rows or a validated JSON manifest must be decided alongside the additive control-plane migration. The workflow bundle may combine small adjacent roles where it is operationally simpler; it does not mandate nine separate workflow IDs.

## 4. Configuration loading and trusted execution

1. Ingress authenticates the provider and resolves a verified channel-account record. It does not trust a Business_ID from the event body.
2. PostgreSQL resolves the exact Business_ID and active customer/conversation lease from the inbound/batch identity.
3. Orchestrator loads the active Business Profile/configuration version and the approved business deployment manifest by server-derived Business_ID.
4. A deterministic projection builder gives each LLM role only the relevant business behavior and customer-state context. It strips credentials, source locators, account IDs, workflow refs, arbitrary collection names and control-plane metadata.
5. Product/Service Catalog Search uses the trusted inbound/batch/worker/lease sidecar and the DB identity resolver. Qdrant Business_ID is derived from PostgreSQL, never from Business Profile text or the model.
6. Source Snapshot Worker uses a different database capability and a database-owned `source_sync_job` to resolve the one binding it may read.
7. State mutations and outbound delivery use the durable lease, state-version and outbox contracts.

A workflow can be dedicated to A001 while its template is reusable. The A001 deployment supplies a deployment reference; it must not cause the generic template to hard-code A001.

## 5. Model profile and Groq credential pool

Model configuration must be separate from business behavior and source authorization:

- Business policy may specify permitted model profile / role policy, fallback policy, output constraints and provider-specific concurrency budget.
- Secrets and API-key material remain in n8n credential storage or an approved secret manager.
- n8n model nodes use statically attached credentials. Do not pass credential IDs from a Business_Config_Master row or runtime item and expect a node to switch credentials dynamically.
- If several Groq keys are allocated to answer roles or replicas, represent them as a governed operational pool with fixed credential-to-worker/adapter assignments and measured RPM/TPM budgets. Route requests to a fixed adapter/worker that already has its credential attached, or use a separately approved credential broker. Do not implement an arbitrary key selector in Code/LLM prompt.
- A new business can be assigned a dedicated key allocation or an approved shared pool policy. That is an operational capacity/isolation decision, not a reason to copy the full CRM workflow.

A key pool increases provider-side request capacity only within the actual quota/account limits. n8n worker count alone does not multiply Groq token limits. Queue backpressure, per-role concurrency and retry/backoff must be coordinated with provider limits.

## 6. Capacity policy versus workflow definition

The deployment manifest can reference an operational policy that defines, without embedding secrets:

- maximum queued and active inbound work per business;
- maximum concurrent executions per role;
- per-conversation serialization rule;
- per-provider/per-credential request budget;
- maximum retries and backoff ceiling;
- response timeout / stale lease policy;
- high-water alert threshold and queue-age SLO;
- conditions that justify a dedicated role-specific replica or isolated n8n instance.

For initial rollout, use n8n queue-mode worker processes as the general execution capacity layer if the live deployment prerequisites are met. Use role-specific business replicas only for measured bottlenecks. Do not infer a business's required worker count from customer count alone; measure request arrival rate, average service time, burst profile, external rate limit and database connection budget.

## 7. Invariants

- Exactly one active deployment revision per Business_ID and channel route unless an explicitly approved blue/green cutover exists.
- A workflow bundle may contain many workflow roles, but all must resolve to the same Business_ID and compatible config/template versions.
- Workflow IDs and names are not authorization. Database grants, verified channel/source registry and mandatory tenant filtering are authorization.
- Every business gets independent source binding ownership; current no-Business_ID source tabs must be bound to one business workbook unless authoritative row-level tenant keys are added.
- All same-business replicas share one canonical customer state and durable inbound/outbound ledgers.
- Business configuration may influence answer policy but cannot grant a resource capability.
- Source locator, credential and workflow-version fields are never LLM output.
- Changes to business config are versioned and validated before activation; a failed update leaves the previous active version intact.
- Deprovisioning/disable must fence new inbound work, stop source scheduling, preserve required audit/retention records and reconcile external Qdrant copies under their own lifecycle policy.

## 8. Current A001 gap list

| Area | Current evidence | Required target |
|---|---|---|
| Business Profile | A001 row, config version 1, logical domain config groups | Schema-validated, versioned profile safely projected to each role |
| Channel identity | Main graph currently uses hard-coded A001 | Verified provider/channel-account → Business_ID registry |
| Sources | `data_sources` has Product/Service/CRM aliases only; workbook/tab IDs hardcoded in nodes | Verified source connection and exact Product/Service/CRM binding records |
| Credentials | Static Google/Groq node credentials exist in the draft | Managed references and per-role static assignments; no credential IDs in business JSON |
| Workflow deployment | One 79-node A001 draft; no provisioning manifest | Template release, dedicated workflow bundle refs, revision, rollback |
| Concurrency | No proven durable per-conversation serialization in the current draft | Queue/lease/version/outbox controls before production concurrency |
| Search isolation | Existing Product Indexer/HTTP search path has auth/tenant gaps | Authenticated private Catalog Search and mandatory Business_ID predicate |
| Capacity | Several Groq credential slots exist on the draft; no verified pool/capacity policy | Per-role model policy, fixed credential assignments and measured rate/concurrency limits |

## 9. Required approval and implementation order

1. Approve the template → dedicated business bundle → scalable execution model as the product architecture.
2. Freeze the initial Phase 1 template roles and input/output contracts.
3. Finalize the Business Profile schema separately from channel/source/credential/deployment registries.
4. Approve M005 retention values and M005/M006 sequencing before the later source registry/job DDL.
5. Approve a disposable PostgreSQL rehearsal target for migrations 001–004 and later control-plane schema design, with least-privilege role proof and rollback.
6. Verify A001 workbook ownership, exact tab IDs and read-only source principal; approve the source ownership model.
7. Verify installed n8n version and read-only current queue/Redis/internal-database setup before deciding infrastructure scaling.
8. Build only an inactive/non-production A001 candidate from templates after prerequisites; validate with bounded existing tests and new targeted cases for deployment isolation, queue concurrency and per-conversation ordering.
9. Create a second synthetic business deployment from the same templates and prove no cross-business reads/writes before calling the system generalizable.

No DDL, workflow or credential operation is authorized by this document. The finite existing test register remains unchanged.

## 10. Related contracts

- `PHASE1_BUSINESS_TEMPLATE_INSTANCE_AND_SCALING_DESIGN_2026-11-11.md`
- `PHASE1_BUSINESS_SOURCE_BINDING_DESIGN_2026-11-10.md`
- `PHASE1_SOURCE_SYNC_JOB_AND_RESOLVER_CONTRACT_2026-11-11.md`
- `PHASE1_CATALOG_SEARCH_INTERNAL_WORKFLOW_DESIGN_2026-11-10.md`
- `PHASE1_RUNTIME_ARCHITECTURE_INTEGRATION_RECONCILIATION_2026-11-10.md`
