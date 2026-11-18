# Phase 4 Pilot_Business_Config — Complete Field Lineage Matrix

**Date:** 2026-11-17  
**Status:** READ-ONLY RECONCILIATION — DESIGN ONLY — NOT APPROVED / NOT IMPLEMENTED  
**Evidence:** Selected workbook and exact Data_Dictionary / Schema_Crosswalk tabs using existing Google Sheets OAuth credential and n8n resource pickers. Data_Dictionary execution 5104/5106 returned all 276 rows; Crosswalk execution 5104 returned all 148 rows. No business source values were read in these executions.

## 1. What is being reconciled

The target `Pilot_Business_Config` Data_Dictionary contains exactly 20 fields. The legacy Crosswalk inventory contains 20 columns for `Bale_CRM_Test.Business_Config_Master`. These are **not** a one-to-one set: some legacy columns map to Business_Profile rather than Pilot_Business_Config, some map to the same JSON target, and several target fields have no legacy source mapping.

The Crosswalk currently shows 14 MAPPED and 6 OPEN source mappings. A MAPPED label is only a correspondence claim. It does not mean the target field definition is ACTIVE, its JSON schema is approved, the source is authorized, or a value is safe to migrate.

## 2. Complete target-field matrix — all 20 Pilot fields

| # | Pilot_Business_Config field | Current Data_Dictionary state | Legacy Business_Config_Master source / Crosswalk | Reconciliation / disposition |
|---:|---|---|---|---|
| 1 | `Business_ID` | STRING, required, ACTIVE; Source_Of_Truth=`Business Admin`; MANUAL; BUSINESS_SCOPED | `business_id` → target MAPPED / HIGH | Treat only as a reference to the canonical Business_ID owned by the PostgreSQL control-plane registry. Validate exact match; never let Sheet/caller/LLM establish tenant authority. Clarify why the profile counterpart is GLOBAL while this is BUSINESS_SCOPED. |
| 2 | `Config_Version` | STRING, required, ACTIVE; Config Engine; UPSERT; BUSINESS_SCOPED | `config_version` → target MAPPED / HIGH | Logical mapping is compatible. Keep one current row per Business_ID; define expected-version compare-and-swap and separate append-only history before any write. |
| 3 | `Status` | STRING, required, field-definition ACTIVE; Config Engine; UPSERT; description says active/suspended/expired | `config_status` → target MAPPED / HIGH; Crosswalk text says active/draft/deprecated | Semantic conflict. Distinguish configuration revision lifecycle from business lifecycle. The Crosswalk wording suggests legacy active/draft/deprecated, but is not a complete enumerated source contract. Do not approve either enum by assumption. Business suspension/expiry remains a separate control-plane lifecycle. |
| 4 | `Locale` | STRING, optional, OPEN; no source/update owner | No legacy source mapping | New owner-supplied setting if needed. Define whether BCP-47 locale is required and how it differs from channel locale. Do not infer from phone number, country or language of one message. |
| 5 | `Timezone` | STRING, optional, OPEN; no source/update owner | No legacy source mapping | New setting, not a legacy migration. Candidate for business-operating timezone only; decide whether the field is needed. Keep separate from `Pilot_Contacts.Timezone`. Do not infer from address, country, phone or server timezone. |
| 6 | `Price_Currency_Unit` | Last verified: STRING, required, ACTIVE; Source_Of_Truth=`Business Profile`; MANUAL; BUSINESS_SCOPED; example IRR | No legacy `Business_Config_Master` source mapping | Under DEC-24, this is an operator/system-derived projection from the verified internal inventory price field, or a designated price master reconciled to inventory when inventory stores quantity only. The respondent's claim is never authoritative. Keep required/non-nullable. Source_Of_Truth and Update_Method must be changed semantically, but exact controlled tokens require a successful read of the live Data_Dictionary. V1 uses one active versioned profile per Business_ID/config revision; mixed/ambiguous units block price use. No source column or Crosswalk mapping is added. |
| 7 | `Response_Style_JSON` | JSON, optional, OPEN; no source/update owner | `greeting_enabled`, `emoji_enabled`, `offer_help` → target OPEN / LOW; all three Crosswalk rows OPEN | Candidate migration only after a versioned JSON contract. Preserve exact booleans/null semantics; reject unknown keys. This field is not message-template, send-permission or provider configuration. |
| 8 | `Enabled_Domains_JSON` | JSON, optional, OPEN; no source/update owner | `supported_domains` → target MAPPED / HIGH | Correspondence plausible, but destination schema and allowlisted domain values remain OPEN. A list of enabled business features is not a source-binding or permission grant. |
| 9 | `Domain_Configs_JSON` | JSON, optional, OPEN; no source/update owner | `domain_configs` → target MAPPED / HIGH; `indexer_configs` → target OPEN / LOW | Only domain_configs has a plausible mapping. Do not merge indexer_configs into it. Define schema/version and reject arbitrary executable config. |
| 10 | `Data_Sources_JSON` | JSON, optional, OPEN; no source/update owner | `data_sources` → target MAPPED / HIGH | Correct meaning to logical domain/source aliases only. It must not contain or authorize actual workbook/tab IDs, credentials, principals, source connections, allowed fields or access modes. Those belong in the independent Source Binding / Resource Authorization Registry. |
| 11 | `Business_Policies_JSON` | JSON, optional, field-definition ACTIVE; Policy Admin; UPSERT; description says allowed contact hours, sending limits and time windows | No legacy source mapping | Parent field definition is ACTIVE, but nested schema is not. Design a narrow versioned policy schema for contact windows/quiet hours/frequency limits only; it cannot grant consent, provider line/template eligibility, sending authority, source access or external-AI permission. |
| 12 | `Field_Mappings_JSON` | JSON, optional, OPEN; no source/update owner | `field_mappings` → target MAPPED / HIGH | Correspondence plausible, but field-map schema, source domains, allowed destination keys and validation remain OPEN. This is declarative mapping metadata, not executable code or a source grant. |
| 13 | `Relation_Rules_JSON` | JSON, optional, OPEN; no source/update owner | `relation_rules` → target MAPPED / HIGH | Correspondence plausible, but relation schema, type constraints, evaluation order and failure behavior remain OPEN. Do not let an LLM execute or modify these rules. |
| 14 | `Source_System` | STRING, optional, OPEN; no source/update owner | No legacy mapping | Record-level provenance candidate. Define whether it names the original config source or last import source; do not use it to resolve credentials or resources. |
| 15 | `Source_Record_ID` | STRING, optional, OPEN; no source/update owner | No legacy mapping | Record-level source provenance candidate. Never use it as tenant identity or physical source locator. |
| 16 | `Source_Verified` | STRING, optional, OPEN; no source/update owner | No legacy mapping | Do not cast to Boolean or infer from non-empty. Either define a controlled status contract or remove the redundant flag in a future schema revision. |
| 17 | `Verification_Status` | STRING, optional, OPEN; no source/update owner | No legacy mapping | Separate trusted verifier state with verifier/evidence/time. Define enum and freshness. Must not be asserted by source-row author, workflow caller or LLM. |
| 18 | `Effective_At` | TIMESTAMP, optional, ACTIVE; System/Event Pipeline; SYSTEM_AUTO | No legacy mapping | System-controlled validity start; do not populate from arbitrary legacy timestamps without a separate transform and timezone/UTC rule. |
| 19 | `Expires_At` | TIMESTAMP, optional, ACTIVE; System/Event Pipeline; SYSTEM_AUTO | No legacy mapping | System-controlled expiry instant; evaluated separately from config Status. No legacy source mapping was found. |
| 20 | `Updated_At` | TIMESTAMP, optional, ACTIVE; System/Event Pipeline; SYSTEM_AUTO | `config_updated_at` → target MAPPED / HIGH | Timestamp ownership conflict. Crosswalk calls this legacy config publication/update time, while dictionary says target Updated_At is system-generated. Decide whether to preserve legacy time in provenance/history and stamp new Updated_At at import/update, or explicitly define a one-time migration rule. Do not blindly copy the legacy timestamp into the system-owned field. |

## 3. Migration groups

### 3.1 Candidate direct/correspondence mappings — still gated

- `business_id` → `Business_ID` (reference only; canonical identity from control-plane).
- `config_version` → `Config_Version`.
- `supported_domains` → `Enabled_Domains_JSON` (target schema remains OPEN).
- `domain_configs` → `Domain_Configs_JSON` (target schema remains OPEN).
- `field_mappings` → `Field_Mappings_JSON` (target schema remains OPEN).
- `relation_rules` → `Relation_Rules_JSON` (target schema remains OPEN).
- `data_sources` → `Data_Sources_JSON` only as logical aliases (target schema remains OPEN; Crosswalk transformation text needs correction).
- `config_status` → `Status` only after configuration-lifecycle semantics and enum are approved.
- `config_updated_at` → provenance/history or a tightly defined one-time migration rule; not an automatic overwrite of system-owned Updated_At.

### 3.2 Candidate transformations — not direct field copies

- `greeting_enabled`, `emoji_enabled`, `offer_help` → a versioned `Response_Style_JSON` only after null/default/boolean behavior is specified.
- `indexer_configs`: remains OPEN and separate; do not place into Domain_Configs_JSON without a distinct target and schema decision.
- Legacy `business_type`: remains OPEN; not equivalent to `business_category`.
- Legacy `business_goals`: remains OPEN; not equivalent to general profile notes.

### 3.3 New/current fields with no legacy source

- `Locale`
- `Timezone`
- `Price_Currency_Unit` (no legacy mapping; sourced from the verified internal inventory/price authority under DEC-24)
- `Business_Policies_JSON`
- `Source_System`
- `Source_Record_ID`
- `Source_Verified`
- `Verification_Status`
- `Effective_At`
- `Expires_At`

No synthetic or sample value should be seeded into these fields as if it belonged to a real business.

## 4. Cross-plane ownership rules

1. **Behavior configuration:** Business Profile / Behavior Configuration owns customer-facing business facts, response behavior and bounded operational configuration. Phase 1 keeps `Business_Config_Master` as the starting source for this plane, but the exact migration cutover must be evidenced.
2. **Business identity/lifecycle:** PostgreSQL control-plane Business Registry owns canonical Business_ID and business activation/suspension/expiry. Sheet keys are references only.
3. **Resource authorization:** source connection, exact workbook/tab locators, source principal, static credential binding, schema/record-ID and allowlisted fields belong to the separate Source Binding / Resource Authorization Registry.
4. **Deployment:** template release, business-specific workflow IDs/versions, active/published state and capacity policy references belong in the deployment manifest.
5. A field in Business_Config must not be interpreted as permission to access any resource, call any external AI, use Qdrant, send SMS or activate a workflow.

## 5. Additional unresolved decisions — beyond the previous correction diff

Before any live metadata write, owner/schema review must decide:

- Is `Locale` needed at the business level, or is it always resolved per channel/contact/request?
- Is the business Timezone actually required for Phase 4 scheduling, and which schedules are business-local vs recipient-local?
- Does `Status` represent configuration revision lifecycle only? What exact allowed values and transitions are required?
- Where should legacy `config_updated_at` be preserved while `Updated_At` remains system-owned?
- What exact JSON schema versions are approved for Response_Style, Enabled_Domains, Domain_Configs, Data_Sources aliases, Business_Policies, Field_Mappings and Relation_Rules?
- What provenance should populate Source_System / Source_Record_ID / verification fields on initial migration, and which authority is allowed to verify them?
- What is the atomic version update/history mechanism and physical ledger home?

## 6. Safety posture

- All live Crosswalk Read/Write flags remain FALSE.
- No `External_AI_Allowed` field is fabricated.
- No source data rows, customer rows, business values, Sheets, Data_Dictionary, Crosswalk, registries, workflows, credentials, Qdrant collections, provider/SMS.ir endpoints, PostgreSQL schema, Docker or runtime were changed.
- No completed synthetic acceptance suite was rerun.


## 6. DEC-24 — Price_Currency_Unit source-of-truth update

The initial read-only lineage snapshot recorded `Source_Of_Truth=Business Profile` and `Update_Method=MANUAL`; those are no longer the desired semantics. The field remains required/non-nullable, but the authoritative value comes from the operator-verified internal inventory/price master. Use inventory's actual price field and unit when complete; otherwise use a formally designated price master reconciled to exact SKU/variant/location/effective period. Do not ask the business owner or add a legacy Business_Config_Master Crosswalk row. Exact Data_Dictionary controlled labels/tokens and row ID remain unverified because the latest read-only sheet revalidation failed with `EAI_AGAIN`; do not apply a metadata edit until a successful read.
