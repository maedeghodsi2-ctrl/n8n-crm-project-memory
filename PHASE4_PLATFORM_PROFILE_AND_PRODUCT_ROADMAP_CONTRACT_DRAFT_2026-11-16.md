# Platform Profile and Product Roadmap — Contract Draft

**Date:** 2026-11-16  
**Status:** DESIGN DRAFT — NOT OWNER-APPROVED FOR PHYSICAL IMPLEMENTATION  
**Scope:** Platform-level metadata only. This document does not create Google Sheets tabs, Data Dictionary rows, Crosswalk permissions, workflow changes, credentials, provider approvals, or customer-data access.

## 1. Purpose and boundaries

These are two different catalogs:

- `Platform_Profile` describes technical components and their observed installation, provisioning, connection, workflow usage, hosting and readiness state.
- `Product_Roadmap` describes product capabilities and their planning lifecycle.

Neither catalog is a Business Profile, Business Configuration, deployment authorization registry, credential store, source-binding registry, customer database, or provider-entitlement registry.

The current operating scope remains one business. Future businesses are expected to receive their own dedicated workflow set. These platform-level catalogs may describe components used by more than one dedicated workflow, but they do not make those workflows shared or create tenant authority.

The information separation established in the Phase 1 Deployment Configuration Contract remains in force:
1. Business profile/behavior configuration.
2. Business resource and authorization registry.
3. Business workflow deployment manifest.

These proposed catalogs belong to platform/product documentation. They must not collapse those three planes.

## 2. Platform_Profile — proposed schema

### 2.1 Row identity

One row represents one logical platform component in one distinguishable deployment/environment scope. It does not represent a secret, user, customer, or credential.

Use a stable globally unique `Component_Key`. Where the same technology has materially different environments or installations, use separate component keys (for example, a provider Sandbox component and a provider Production component) rather than merging their states into one row.

### 2.2 Proposed fields

| Field | Type | Required | Proposed meaning |
|---|---|---:|---|
| `Component_Key` | STRING | Yes | Stable global primary key for this component/environment record. Immutable after creation. |
| `Component_Name` | STRING | Yes | Human-readable component label. |
| `Technology_Name` | STRING | Yes | Actual technology/product/service name, not a secret or credential label. |
| `Category` | STRING | Yes | Classification from the proposed category list below. |
| `Provisioning_Status` | STRING | Yes | Whether the component is absent, installed or provisioned. |
| `Technical_Connection_Verified` | STRING | Yes | Result of a bounded technical connectivity check. This is a status enum, not a Boolean. |
| `Workflow_References_JSON` | JSON / STRING-serialized JSON | Nullable | Snapshot list of workflow references where the component occurs. Replaces a singular Workflow_Reference because one component can be used in multiple business-specific workflows. |
| `Used_In_Active_Workflow` | STRING | Yes | Derived observation of whether at least one active/published workflow version currently uses the component. |
| `Operational_Readiness` | STRING | Yes | Derived summary of readiness evidence; informational only and never a permission grant. |
| `Hosting_Model` | STRING | Yes | Where/how this component is hosted. |
| `Evidence_Reference` | STRING | Nullable | Safe pointer to the latest relevant evidence record/document. No secret-bearing URLs or values. |
| `Notes` | STRING | Nullable | Non-authoritative administrative notes. Never store tokens, keys, passwords, personal data or customer content. |
| `Updated_At` | TIMESTAMP | Yes | UTC timestamp of the last verified metadata update. |

This yields **13 proposed fields**. The earlier 12-field draft is extended by `Workflow_References_JSON`; a single `Workflow_Reference` would incorrectly imply a one-to-one component/workflow relationship.

### 2.3 Proposed controlled values — still require approval

**Category**
- `ORCHESTRATION`
- `DATABASE`
- `VECTOR_STORE`
- `AI_MODEL_PROVIDER`
- `MESSAGING_PROVIDER`
- `SOURCE_CONNECTOR`
- `SECURITY`
- `OBSERVABILITY`
- `HOSTING_INFRASTRUCTURE`
- `OTHER`

**Provisioning_Status**
- `UNKNOWN` — state not established by evidence.
- `NOT_INSTALLED` — confirmed absent from the relevant environment.
- `INSTALLED` — software/account/component exists, but required provisioning is incomplete.
- `PROVISIONED` — required non-secret configuration and fixed credential/reference assignment are in place. This does not mean the connection works or that the component is authorized for production use.

**Technical_Connection_Verified**
- `UNCHECKED`
- `VERIFIED_PASS`
- `VERIFIED_FAIL`
- `NOT_APPLICABLE`

A PASS must identify the exact component, environment, operation/capability tested, test time and evidence. A Sandbox PASS is not a Production PASS. A successful authentication/health check does not grant permission to read or write business/customer data, call a provider send endpoint, or use an external model.

**Used_In_Active_Workflow**
- `UNKNOWN` — workflow inventory is incomplete, unavailable, or not recently verified.
- `TRUE` — at least one active/published workflow version has a confirmed reference to this component.
- `FALSE` — a complete current inventory of relevant active/published workflow versions found no reference.

Do not set FALSE merely because `Workflow_References_JSON` is blank or a lookup returned no results. An incomplete scan is UNKNOWN.

**Operational_Readiness**
- `UNKNOWN`
- `PLANNED`
- `INSTALLED_ONLY`
- `PROVISIONED_UNVERIFIED`
- `SANDBOX_VERIFIED`
- `PRODUCTION_VERIFIED`
- `BLOCKED`
- `NOT_APPLICABLE`

This is a computed/curated status based on evidence, not an independent approval. `PRODUCTION_VERIFIED` must be tied to an identified production capability and evidence; it does not imply approval for every operation or business. In particular, SMS.ir line eligibility, message-template approval, consent, report lookup and sending authority remain governed by their separate provider/business registries and gates.

**Hosting_Model**
- `SELF_HOSTED_LOCAL`
- `SELF_HOSTED_CLOUD`
- `SAAS`
- `HYBRID`
- `UNKNOWN`
- `NOT_APPLICABLE`

These lists are draft proposals, not enums already approved in the live Data_Dictionary.

### 2.4 Workflow_References_JSON v1 draft shape

The field is a snapshot of observed workflow relationships, not an authorization or routing instruction.

```json
{
  "schema_version": "1.0",
  "references": [
    {
      "workflow_id": "n8n-workflow-id",
      "workflow_name": "Human-readable workflow name",
      "version_scope": "PUBLISHED",
      "version_id": "n8n-version-id",
      "workflow_state": "ACTIVE",
      "reference_type": "NODE",
      "node_type": "n8n-nodes-base.example"
    }
  ]
}
```

Allowed draft values:
- `version_scope`: `DRAFT` or `PUBLISHED`
- `workflow_state`: `ACTIVE`, `INACTIVE`, `ARCHIVED`, `UNKNOWN`
- `reference_type`: `NODE`, `SUB_WORKFLOW`, `INTEGRATION`

Rules:
- Include only identifiers and structural metadata necessary to explain the relationship. Do not include credential IDs/names, secret values, source data, customer values, payload samples or API headers.
- Record relevant draft and published references separately where they differ.
- A reference is descriptive. n8n's actual workflow graph/version is authoritative for actual use.
- Use `null` / unknown state when inventory has not been completed; use an empty `references` array only after a complete scan establishes no references.
- Do not feed this JSON into a workflow to dynamically select credentials, workflow IDs, source locators or provider operations.

### 2.5 Readiness derivation rules

The summary must never overstate the weakest independent gate:
- No evidence or stale evidence → `UNKNOWN`.
- Planned but absent → `PLANNED`.
- Installed without complete provisioning → `INSTALLED_ONLY`.
- Provisioned but connection not verified → `PROVISIONED_UNVERIFIED`.
- Connection verified only in Sandbox → at most `SANDBOX_VERIFIED`.
- Production readiness requires a production-specific, bounded proof and any applicable owner/security/provider approvals for that exact capability. Otherwise it cannot be `PRODUCTION_VERIFIED`.
- A failed, expired, contradictory or ambiguous required gate → `BLOCKED`.

The readiness field is an inventory summary only. It must not be consumed as the runtime allow/deny decision for a business operation.

## 3. Product_Roadmap — proposed schema

### 3.1 Row identity and fields

One row represents one product feature/capability initiative. `Feature_ID` is a stable global primary key.

| Field | Type | Required | Proposed meaning |
|---|---|---:|---|
| `Feature_ID` | STRING | Yes | Stable unique feature key. |
| `Feature_Name` | STRING | Yes | Human-readable feature name. |
| `Domain` | STRING | Yes | Product domain classification. |
| `Status` | STRING | Yes | Product planning lifecycle state. |
| `Capabilities_JSON` | JSON / STRING-serialized JSON | Nullable / OPEN | Structured description of capabilities included in the feature. No access-control grants. |
| `Human_Approval_Required` | BOOLEAN | Yes | Defaults to TRUE; records that human approval is required before the feature is released/activated for its intended use. |
| `Data_Isolation_Rule` | STRING | Yes | Human-readable isolation invariant. It is documentation, not an executable permission or security control. |
| `Target_Phase` | STRING | Nullable / OPEN | Intended project phase after an explicit planning decision. Leave blank until assigned. |
| `Description` | STRING | Nullable | Product-level description and scope. |
| `Updated_At` | TIMESTAMP | Yes | UTC timestamp of the last metadata update. |

This preserves the 10-field Product_Roadmap draft.

### 3.2 Proposed controlled values — still require approval

**Domain**
- `CORE_CRM`
- `CUSTOMER_LIFECYCLE`
- `AI_AUTOMATION`
- `AI_MEDIA`
- `INTEGRATIONS`
- `PLATFORM_INFRASTRUCTURE`
- `ANALYTICS`
- `SECURITY_GOVERNANCE`
- `OTHER`

**Status**
- `IDEA`
- `ROADMAP`
- `IN_DESIGN`
- `IN_DEVELOPMENT`
- `IN_TESTING`
- `PILOT`
- `RELEASED`
- `DEFERRED`
- `CANCELLED`
- `RETIRED`

These are proposed lifecycle labels only. A `RELEASED` value records product lifecycle; it does not authorize a tenant, customer-data source, external processor, workflow, credential, or provider operation.

**Target_Phase**
- No enum is finalized in this draft.
- Keep blank until a specific phase target is approved. Do not infer a phase from the feature's domain or from the phase in which the idea was first discussed.

### 3.3 Capabilities_JSON v1 draft shape

```json
{
  "schema_version": "1.0",
  "capabilities": [
    {
      "capability_key": "stable-capability-key",
      "capability_name": "Capability name",
      "description": "What the feature provides"
    }
  ]
}
```

Rules:
- This JSON describes product functionality only.
- It must not contain API keys, tokens, credentials, customer data, source locators, workflow IDs, Qdrant collection names, or instructions that grant access.
- Do not add `enabled=true`, `read_allowed`, `write_allowed`, `external_ai_allowed`, send permissions or similar authorization flags.
- Because the field was marked OPEN in the earlier proposal, this JSON schema remains draft until its Data_Dictionary contract and owner approval are complete.

### 3.4 Data_Isolation_Rule default invariant

Recommended starting text for each feature:

> The feature is isolated by default from business customer records, CRM state, Qdrant content, external AI processors, business channels and provider send APIs. Any connection requires a separately scoped source/resource authorization, purpose approval, human approval and implementation/release gate. This roadmap record grants no access.

The field should be treated as documentation. Enforcement must live in the actual permission registry, workflow, database roles, credential assignments and provider gates.

### 3.5 Human approval and release boundary

- `Human_Approval_Required` defaults to `TRUE` for every new feature.
- Changing it to FALSE requires a separate explicit governance decision; it cannot be changed merely to simplify deployment.
- Roadmap status and human approval are different concepts. A feature may be in development while still requiring approval before production activation.
- This table does not provide a complete approval audit trail. Actual approver, approval timestamp, exact scope, evidence and revocation must live in an approved release/authorization record, not be inferred from this Boolean.
- A future feature such as AI Motion/Video may be listed here as a product capability, but that does not connect it to customer data, CRM, Qdrant, an external model, SMS or any business workflow automatically.

## 4. Cross-table and system invariants

1. Neither table is a source of tenant authority. Business_ID is resolved by the trusted control plane/channel binding, not from these catalogs.
2. Component status, roadmap status and capability descriptions do not authorize access, installation, provisioning, data transfer, LLM processing, Qdrant indexing or provider calls.
3. Platform components may be used by multiple dedicated business workflows. The reference list is observational and cannot merge those workflows into a shared tenant workflow.
4. Production readiness is capability-specific. A generic component-level PASS cannot be reused as evidence for unrelated operations.
5. Credentials remain in n8n's credential store or an approved secret manager. The sheets contain no secrets and no dynamic credential selectors.
6. Customer/business source permissions remain field-, purpose-, recipient- and processor-specific. Read, write and external-AI permission are independent.
7. A successful technical connection does not prove permission to read/write the source or send its data to an external processor.
8. Product feature activation requires the independent approvals and runtime controls applicable to the feature.
9. Unknown, missing, stale, conflicting or incomplete evidence is UNKNOWN/BLOCKED, never interpreted as permission.
10. The current one-business deployment and future dedicated per-business workflow bundles remain the intended operating model.


## 4.1 Feature-to-component relationship boundary

The v1 `Product_Roadmap` schema intentionally has no direct `Component_Key` or business/tenant field. A product feature is not a platform component, and its domain/name does not prove that a particular component is installed or required.

- Do not encode machine-readable component dependencies in `Notes` or infer them from `Capabilities_JSON` descriptions.
- If release planning later needs explicit feature/component dependencies, define a separate normalized relation (for example `Product_Feature_Component_Map`) with stable `Feature_ID` and `Component_Key` references, a controlled dependency type and its own evidence/update rules. This additional tab is not part of v1 and is not authorized for creation.
- Even a future dependency relationship is planning metadata only. It cannot install a component, connect credentials, select workflows, or grant data/provider permissions.

## 5. Data Dictionary and implementation plan

No `Platform_Profile` or `Product_Roadmap` physical tab or Data_Dictionary table has been verified as existing in the current workbook. This contract is a proposal only.

Before physical implementation:
1. Owner reviews the field set and proposed enum lists.
2. Approve whether the extra `Workflow_References_JSON` field is accepted.
3. Approve JSON schemas and null/unknown conventions.
4. Add Data_Dictionary definitions with every field initially `OPEN`; all source Read, Write and External-AI permissions remain FALSE.
5. Create the two metadata tabs separately from customer-data/SEC-01 authorization. Creating a tab grants no customer-data access, external processing permission or SMS permission.
6. Establish a controlled update method and evidence pointer. Do not let an LLM directly change readiness or approval statuses.
7. Verify headers and row counts after creation. No operational workflow may consume these rows as authorization.

## 6. Decisions still open

- Approval of the proposed Category, Provisioning_Status, Technical_Connection_Verified, Used_In_Active_Workflow, Operational_Readiness and Hosting_Model enums.
- Approval of the proposed Product_Roadmap Domain and Status enums.
- Whether the workflow-reference JSON field is preferable to a separate normalized component/workflow mapping tab. This draft uses JSON to avoid another tab, but a separate mapping table will be better if reference volume, update frequency or audit requirements grow.
- Whether an append-only history table is required. `Updated_At` represents current state only and is not a change log.
- Whether component readiness is reviewed manually, automatically from n8n inventory, or with an automated scan plus human verification. The preferred direction is automated observation plus human approval for readiness claims.
- Final JSON schema registration and all Data_Dictionary field definitions.

## 7. Current release posture

- Design only; no physical metadata tabs created.
- No Data_Dictionary or Schema_Crosswalk rows added/changed.
- No source permission changed.
- No customer data, Qdrant collection, Provider endpoint, SMS.ir endpoint, workflow activation, database or Docker runtime changed.
- All Phase 4 workflows remain inactive; all four SMS.ir POST/GET HTTP nodes remain disabled; manual send authorization remains FALSE.
