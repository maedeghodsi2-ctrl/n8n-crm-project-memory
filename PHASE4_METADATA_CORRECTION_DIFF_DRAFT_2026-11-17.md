# Phase 4 Metadata Correction Diff — Review Draft

**Date:** 2026-11-17  
**Status:** PROPOSED DIFF ONLY — OWNER APPROVAL REQUIRED — NOT APPLIED  
**Evidence basis:** Phase 1 deployment configuration contract; Data_Dictionary execution 5106; Schema_Crosswalk execution 5104; complete 20-column review in `PHASE1_BUSINESS_CONFIG_MASTER_CROSSWALK_REVIEW_2026-11-17.md`.

This is a proposed minimal correction set. It is not permission to modify the live Google Sheets workbook, source rows, Crosswalk permissions, registries, workflows or runtime.

## 1. Data_Dictionary proposed changes

| Table.Field | Current evidence | Proposed correction | Action state |
|---|---|---|---|
| `Business_Profile.Business_ID` | Source_Of_Truth=`Business Admin`; Scope=`GLOBAL`; Update_Method=`MANUAL` | Clarify as a reference to the canonical ID owned/issued by the PostgreSQL Control-Plane Business Registry. Do not accept a Sheet/caller/LLM value as tenant authority. Review the GLOBAL scope wording against reference semantics. Exact controlled Source_Of_Truth label and Update_Method token need owner/schema approval. | PROPOSED / OPEN |
| `Pilot_Business_Config.Business_ID` | Source_Of_Truth=`Business Admin`; Scope=`BUSINESS_SCOPED`; Update_Method=`MANUAL` | Same canonical control-plane Business_ID reference; verify equality with Business_Profile and the trusted control-plane registry. Clarify why scope differs from Business_Profile. Do not let this row establish identity. | PROPOSED / OPEN |
| `Pilot_Business_Config.Status` | Field-definition Status=`ACTIVE`; description says active/suspended/expired; Crosswalk legacy `config_status` says active/draft/deprecated | Rewrite meaning as **configuration revision lifecycle**, not business/tenant lifecycle. Candidate target codes: `ACTIVE`, `DRAFT`, `DEPRECATED`, preserving legacy semantics. Business suspension/expiry remains separate in control-plane. Approve enum and transition rules before writing. | PROPOSED / OPEN |
| `Pilot_Business_Config.Price_Currency_Unit` | Last verified snapshot: Required=TRUE, Status=ACTIVE, Source_Of_Truth=`Business Profile`, Update_Method=`MANUAL`, Example=`IRR`; no legacy Business_Config_Master source mapping | Keep Required=TRUE / Nullable=FALSE. The authoritative source is the platform/operator-verified internal inventory/stock price field, or a separately designated price master reconciled to inventory when inventory stores quantity only. Respondent claims are non-authoritative. Replace the logical source owner with the approved internal inventory/price authority; replace MANUAL respondent/business-profile ownership with a controlled operator/Config-Engine derived update path. Exact Source_Of_Truth and Update_Method tokens must be selected from the actual allowed metadata vocabulary after a successful sheet read; do not invent tokens. The STRING serialization must be separately approved as strict `money-unit/v1`; do not write a bare `IRR` example. | PROPOSED / LIVE METADATA READ BLOCKED |
| `Business_Profile.Timezone` | OPEN; no Source_Of_Truth | Keep OPEN/non-authoritative; no fallback or duplicate writer. | KEEP OPEN |
| `Pilot_Business_Config.Timezone` | OPEN; no Source_Of_Truth | Candidate business-operating timezone for approved business-local scheduling. Not a migrated legacy field. Require explicit owner/source semantics and IANA validation before activation. | KEEP OPEN |
| `Pilot_Contacts.Timezone` | OPEN; no Source_Of_Truth | Candidate contact/recipient-local timezone, distinct from business timezone. Do not use as a business-timezone fallback. | KEEP OPEN |
| `Pilot_Business_Config.Data_Sources_JSON` | OPEN; no Source_Of_Truth | If retained, define only a bounded list of logical aliases. It must not store/authorize actual workbook, tab, connection, OAuth principal, credential, field grant or access mode. | KEEP OPEN |

### Important distinction

The Data_Dictionary row's `Status=ACTIVE` means the *definition of the field* is registered as ACTIVE. It does not mean the runtime value enum for `Pilot_Business_Config.Status` is approved, nor that any source permission is granted.

## 2. Schema_Crosswalk proposed changes

| Legacy row | Current transformation / notes | Proposed correction | Mapping status |
|---|---|---|---|
| `business_id` → `Pilot_Business_Config.Business_ID` | Strict tenant key; never fallback to row 1 | Clarify as a validated legacy reference to canonical control-plane Business_ID. The mapping must not authorize or independently select a tenant. | Keep MAPPED as a correspondence only; permissions FALSE |
| `data_sources` → `Pilot_Business_Config.Data_Sources_JSON` | “Authoritative external connection registry JSON”; “Allowed data source bindings” | Replace with “Logical source/domain aliases only; not an operational resource locator, connection, principal or authorization. Exact resource access resolves only through the separately governed Source Binding/Resource Authorization Registry.” | Keep MAPPED only if owner confirms alias correspondence; target Data_Dictionary field remains OPEN |
| `config_status` → `Pilot_Business_Config.Status` | “Configuration lifecycle state enum (active, draft, deprecated)” | Explicitly state this is **configuration revision lifecycle**, preserving `active/draft/deprecated`; business lifecycle states are owned by control-plane. Add exact case/normalization mapping only after the enum is approved. | Keep MAPPED as a proposed semantic correspondence; target enum remains OPEN until approved |
| `config_version` → `Pilot_Business_Config.Config_Version` | Semantic version string | Keep the field correspondence. Separately define expected-version concurrency, append-only history and controlled update transaction before any write path. | Keep MAPPED as correspondence only |

**Do not create Crosswalk rows** for `Price_Currency_Unit` or `Timezone` as legacy mappings: the inspected 20-column `Business_Config_Master` mapping has no such source fields. They are not legacy `Business_Config_Master` mappings. `Price_Currency_Unit` is a new operator/system-derived projection from the verified internal inventory/price authority under DEC-24; Timezone remains separately unresolved.

## 3. Permissions and schema state

- Preserve all 148 current Crosswalk rows with `Read_Allowed=FALSE` and `Write_Allowed=FALSE`.
- Do not fabricate an `External_AI_Allowed` field in the existing Crosswalk schema.
- Keep `Data_Sources_JSON`, the three Timezone fields, and other unresolved JSON definitions OPEN.
- Do not change any source row, config value, enum, credential, registry or workflow until the exact schema/owner approval exists.
- `MAPPED` is not authorization; `ACTIVE` dictionary status is not permission; public/privacy classification alone does not authorize external processing.

## 4. Implementation sequence after approval

1. Approve logical ownership, physical lineage, field scopes, and exact enum semantics.
2. Review the Data_Dictionary column contract and prepare the exact row-level diff with current row identifiers.
3. Review the Crosswalk correction text while keeping Read/Write FALSE.
4. Apply only the approved metadata diff to the selected workbook and selected tabs.
5. Read back the exact changed rows and prove untouched-row counts, all permission flags, and workbook/tab identity.
6. Only after a separate authorization review may any runtime source binding or workflow consume the metadata.

## 5. Current state

**Nothing in this diff has been applied.** No live Sheet, Data_Dictionary, Schema_Crosswalk, source value, Registry, workflow, credential, Qdrant collection, Provider/SMS.ir endpoint, PostgreSQL schema, Docker or runtime was changed.


## 6. Clarifications from the complete 20-field lineage matrix (2026-11-17)

The complete target-field inventory is in `PHASE4_PILOT_BUSINESS_CONFIG_FIELD_LINEAGE_MATRIX_2026-11-17.md`.

- The Crosswalk transformation text describes `config_status` as “active, draft, deprecated”, but this is not an independently verified source enum schema. Treat these as candidate legacy semantics, not a confirmed exhaustive allowed-value set. Do not hard-code mappings or transitions from this description alone.
- The legacy `config_updated_at` correspondence to `Pilot_Business_Config.Updated_At` conflicts with the target Data_Dictionary contract `System/Event Pipeline` + `SYSTEM_AUTO`. Do not copy the legacy timestamp into the target field by default. Decide whether to preserve it in source provenance/version history and stamp target Updated_At with the controlled import/update time.
- The 20 target fields must be handled individually. A Crosswalk MAPPED label does not override an OPEN target Data_Dictionary definition. In particular, Enabled_Domains_JSON, Domain_Configs_JSON, Data_Sources_JSON, Field_Mappings_JSON and Relation_Rules_JSON remain OPEN despite correspondence rows.
- The current ACTIVE parent definition for Business_Policies_JSON does not approve its nested JSON schema. Keep the proposed nested contract under schema review.
- Locale, Timezone, Price_Currency_Unit, Business_Policies_JSON, source provenance/verification and system validity timestamps have no direct legacy source column in the inspected 20-column mapping. Do not fabricate or seed values.

No part of this correction diff has been applied.


## 7. DEC-24 replacement — Price_Currency_Unit is internal inventory/price-derived

This section supersedes the earlier owner-supplied recommendation in the original row and any wording above that says the business owner supplies the unit.

### Proposed semantic diff

| Attribute | Last verified state | Required target meaning | Exact controlled token |
|---|---|---|---|
| Required | TRUE | Remain TRUE; a current base Config cannot be finalized for price-dependent use without a verified unit profile | No change |
| Nullable | FALSE (last verified snapshot) | Remain FALSE; do not fabricate a placeholder/default | No change |
| Status | ACTIVE | Remain ACTIVE as a field-definition status; this does not prove a value is populated or verified | No change |
| Source_Of_Truth | `Business Profile` | Internal verified inventory price field; or a designated price master reconciled to inventory if inventory stores quantity only | **OPEN — choose only from the live metadata's actual allowed vocabulary** |
| Update_Method | `MANUAL` | Operator-selected source + verified evidence + controlled Config Engine/system projection; never respondent-owned/manual Business Profile input | **OPEN — choose only from the live metadata's actual allowed vocabulary** |
| Example | `IRR` | Remove as a usable default/example unless explicitly labelled as documentation-only; ISO code alone cannot distinguish amount denomination | No runtime default |

### Value and source contract

- The business owner is never asked to provide currency, denomination, amount scale or a source locator.
- The operator selects the internal inventory/price source and inspects the exact price amount, currency, denomination, scale/precision, item key and effective metadata.
- If inventory stores quantity only, use the formally designated price master only after matching item/SKU, variant, applicable location/scope and effective period.
- Preserve a single active versioned money-unit profile per Business_ID/config revision in V1. Mixed or ambiguous denominations block price-dependent use; do not introduce per-item/per-branch unit matrices in V1.
- The candidate profile format and fail-closed behavior are defined in `PHASE1_PHASE4_AUTHORITATIVE_INVENTORY_MONEY_UNIT_AND_PRICE_VALIDATION_CONTRACT_DRAFT_2026-11-17.md`.
- The existing 20-field legacy Business_Config_Master Crosswalk remains unchanged. It contains no source column for this field; do not add a fabricated legacy mapping.
- The last verified source metadata is historical evidence only. Because the latest read-only Google Sheets revalidation failed with `EAI_AGAIN`, the exact current row, allowed vocabularies, column positions and row identifier must be refreshed before producing an apply-ready row diff.
- No metadata values, schema, Crosswalk mapping, permissions, Sheet rows, DB, credentials or workflow were changed by this proposal.
