# Phase 4 Platform/Product Metadata Registration Plan

**Date:** 2026-11-16  
**Status:** DESIGN-ONLY IMPLEMENTATION PLAN — NOT OWNER-APPROVED / NOT IMPLEMENTED  
**Related contracts:**
- `PHASE4_PLATFORM_PROFILE_AND_PRODUCT_ROADMAP_CONTRACT_DRAFT_2026-11-16.md`
- `PHASE4_BUSINESS_CONFIG_OPEN_DECISIONS_DRAFT_2026-11-16.md`

This plan converts the two catalog drafts into a controlled schema-registration work package. It does not authorize physical Sheet creation, Data_Dictionary or Crosswalk writes, workflow consumption, customer-data access, external-AI processing, Qdrant indexing, provider calls, or SMS.

## 1. Scope and count

The proposed catalogs contain **23 fields total**:

- `Platform_Profile`: 13 fields.
- `Product_Roadmap`: 10 fields.

These are platform/product metadata catalogs, not business records. Neither table receives a `Business_ID` or tenant selector. A future business still receives its own dedicated workflow set; a shared platform component reference does not merge business workflows.

## 2. Proposed Data_Dictionary registration rows

Register each field below as **OPEN** in the Data_Dictionary only after owner review and confirmation of the live Data_Dictionary column contract. OPEN means documented but not runtime-authorized.

### 2.1 Platform_Profile — 13 proposed fields

| Field | Logical type | Required | Key / validation | Registration status |
|---|---|---:|---|---|
| `Component_Key` | STRING | Yes | Stable unique primary key; immutable after creation | OPEN |
| `Component_Name` | STRING | Yes | Non-empty display name | OPEN |
| `Technology_Name` | STRING | Yes | Product/service name; never a credential name or secret | OPEN |
| `Category` | STRING | Yes | Proposed finite category enum in the related contract; not approved | OPEN |
| `Provisioning_Status` | STRING | Yes | Proposed finite enum; evidence-backed; not a permission | OPEN |
| `Technical_Connection_Verified` | STRING | Yes | Proposed finite enum; Sandbox and Production evidence remain separate | OPEN |
| `Workflow_References_JSON` | JSON (Sheet text serialization) | No | Versioned object with a references array; structural IDs only, no credential IDs or payloads | OPEN |
| `Used_In_Active_Workflow` | STRING | Yes | Derived observation; UNKNOWN unless inventory completeness is proven | OPEN |
| `Operational_Readiness` | STRING | Yes | Evidence-derived summary; never an allow/deny input | OPEN |
| `Hosting_Model` | STRING | Yes | Proposed finite hosting enum; not approved | OPEN |
| `Evidence_Reference` | STRING | No | Safe pointer to evidence; no secret-bearing URL/value | OPEN |
| `Notes` | STRING | No | Administrative note only; no secrets, customer data or personal data | OPEN |
| `Updated_At` | TIMESTAMP (UTC) | Yes | RFC3339/ISO timestamp with explicit UTC indication | OPEN |

**Identity rule:** one row represents one logical component in one distinguishable environment/deployment scope. Sandbox and Production installations with different evidence must not be collapsed into a single ambiguous row. A spreadsheet does not enforce primary-key uniqueness; any future write path must validate uniqueness before update/insert.

### 2.2 Product_Roadmap — 10 proposed fields

| Field | Logical type | Required | Key / validation | Registration status |
|---|---|---:|---|---|
| `Feature_ID` | STRING | Yes | Stable unique primary key | OPEN |
| `Feature_Name` | STRING | Yes | Non-empty display name | OPEN |
| `Domain` | STRING | Yes | Proposed finite domain enum; not approved | OPEN |
| `Status` | STRING | Yes | Proposed product-lifecycle enum; not approved | OPEN |
| `Capabilities_JSON` | JSON (Sheet text serialization) | No | Versioned feature-description object only; never permissions | OPEN |
| `Human_Approval_Required` | BOOLEAN | Yes | Default TRUE; changing to FALSE needs a separate governance decision | OPEN |
| `Data_Isolation_Rule` | STRING | Yes | Documentation invariant; not an executable permission | OPEN |
| `Target_Phase` | STRING | No | Leave blank until an explicit planning decision | OPEN |
| `Description` | STRING | No | Product-level scope/description | OPEN |
| `Updated_At` | TIMESTAMP (UTC) | Yes | RFC3339/ISO timestamp with explicit UTC indication | OPEN |

**Identity rule:** one row represents one product capability initiative. v1 intentionally has no direct `Component_Key`, `Business_ID`, workflow ID, or tenant field. If a later release plan needs feature-to-component dependencies, design a separate normalized relation as a new proposal; do not encode machine-readable dependencies in Notes or infer them from capability descriptions.

## 3. JSON registration constraints

The two JSON fields are descriptive metadata only:

- `Workflow_References_JSON` records observed workflow relationships. n8n workflow/version state remains authoritative. It must not be used to dynamically select credentials, workflow IDs, nodes, source locators, or provider operations.
- `Capabilities_JSON` describes product functionality. It must not contain access flags such as `read_allowed`, `write_allowed`, `external_ai_allowed`, `enabled`, send permission, credentials, customer data, source locators, Qdrant collection names, or runtime instructions.

Both JSON schemas remain draft until owner approval and explicit schema-version registration. Invalid JSON, unknown schema versions, unknown keys, or wrong types must fail validation; they must not be silently normalized.

## 4. Permission and isolation boundary

1. All 23 Data_Dictionary rows start as `OPEN`. No field is made ACTIVE by the act of documenting it.
2. No Crosswalk permission is created or enabled by this plan. The 148 existing Crosswalk records continue to deny Read and Write.
3. The current Crosswalk schema does not expose an `External_AI_Allowed` field. Do not fabricate one or infer external-AI authorization from Read/Write state, ACTIVE status, PUBLIC classification, or MAPPED status. External-AI processing remains a separate authorization decision.
4. These catalogs are not runtime authorization sources. No workflow may use their status fields as a permission, tenant binding, credential selector, source selector, or provider gate.
5. Creating the tabs later will not open SEC-01, customer data, CRM state, Qdrant, external LLM processing, or SMS access.
6. Secrets remain in the approved credential/secret store; no credential IDs, API keys, passwords, tokens, authentication headers, or customer payloads belong in these catalogs.

## 5. Controlled implementation sequence — not yet authorized

After owner review:

1. Re-read the live Data_Dictionary header row and confirm its exact column contract; do not assume the metadata columns from another workbook or CSV.
2. Confirm that neither catalog tab nor its dictionary entries already exists. Do not duplicate an existing table under a new name.
3. Register exactly these 23 field definitions as OPEN, preserving all existing 276 Data_Dictionary rows and the 34 OPEN fields in the two business tabs.
4. Do not add Crosswalk rows unless the actual Crosswalk schema requires an explicit mapping for metadata tables. If such rows are required, create them in a separate reviewed batch with Read_Allowed=FALSE and Write_Allowed=FALSE.
5. Create the two empty metadata tabs as a separate operation, using only the exact approved header order. No business/customer source rows are seeded.
6. Read back the selected workbook, selected tabs, exact headers and row counts. Confirm the new tabs are empty and no existing row changed.
7. Keep all Phase 4 workflows inactive and the four SMS.ir POST/GET HTTP nodes disabled. Manual send authorization remains FALSE.

## 6. Acceptance criteria

The metadata registration package is complete only when all conditions below are evidenced:

- Exactly two new tabs exist, with 13 and 10 headers respectively, in the intended workbook.
- Their Data_Dictionary registrations contain exactly 23 unique field definitions, each status OPEN.
- Existing Business_Profile (29 fields), Pilot_Business_Config (20 fields), the 276-row Data_Dictionary baseline and the 148-row Crosswalk baseline are unchanged except for the separately approved additions.
- Existing Crosswalk Read_Allowed and Write_Allowed remain FALSE; no external-AI authorization was created.
- No customer/business operational records, source permissions, registries, Qdrant, provider entitlements, workflows, credentials, database or runtime were changed.
- A read-back confirms exact workbook and selected tab identities; manually typed sheet names alone are not sufficient evidence.

## 7. Explicitly out of scope

This package does not resolve or approve the open Business_Profile/Pilot_Business_Config decisions (Timezone ownership, Price_Currency_Unit source owner, Status enum, verification-flag type, Business_Policies_JSON nested schema, or history-ledger storage). Those remain separate proposals.

It also does not authorize Gemini to build, n8n workflow edits, physical Sheet writes, source migration, Phase 1 cutover, new operational registry rows, SMS.ir tests/sends, Production readiness claims, database topology changes, or Docker/runtime changes.

## 8. Current posture

**DESIGN ONLY.** No physical tab, Data_Dictionary row, Crosswalk row, source row, registry, workflow, credential, permission, Qdrant collection, provider endpoint, database or runtime was changed by this plan.
