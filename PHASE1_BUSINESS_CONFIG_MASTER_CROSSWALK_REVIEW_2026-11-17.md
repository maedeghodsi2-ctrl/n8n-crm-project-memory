# Phase 1 Business_Config_Master → Phase 4 Pilot Schema Crosswalk Review

**Date:** 2026-11-17  
**Status:** READ-ONLY MAPPING REVIEW — NO APPROVAL / NO IMPLEMENTATION  
**Evidence:** Selected workbook `Phase4_Synthetic_Test_Data_Pack — Native Google Sheets`, `Schema_Crosswalk` tab, read through inactive workflow `Phase 4 — Metadata Contract Summary (Read Only)`, execution `5104`. The 20 records below are the Crosswalk rows where `Source_Tab=Business_Config_Master`.

## 1. Summary

- Legacy source: `Bale_CRM_Test.Business_Config_Master`.
- Crosswalk source mappings returned: **20** (columns 1–20).
- Existing mapping labels: **14 MAPPED**, **6 OPEN**.
- Every row retains `Read_Allowed=FALSE` and `Write_Allowed=FALSE`.
- No legacy source column maps to `Price_Currency_Unit` or any Timezone field.
- Mapping status MAPPED describes a proposed schema correspondence only; it does not authorize reads, writes, migrations, external processing or runtime consumption.

## 2. Complete current mapping inventory

| # | Legacy source header | Current canonical target | Current mapping | Confidence | Reconciliation note |
|---:|---|---|---|---|---|
| 1 | `business_id` | `Pilot_Business_Config.Business_ID` | MAPPED | HIGH | Reference must be validated against the PostgreSQL control-plane's canonical Business_ID; never use as caller/LLM tenant authority |
| 2 | `business_name` | `Business_Profile.Public_Business_Name` | MAPPED | HIGH | Public trading name; compatible with the Phase 1 Profile plane |
| 3 | `business_type` | `Business_Profile.Business_Category` | OPEN | LOW | Keep OPEN: commercial organizational form is not necessarily the industry/category |
| 4 | `business_category` | `Business_Profile.Business_Category` | MAPPED | HIGH | Industry vertical classification |
| 5 | `business_summary` | `Business_Profile.Business_Description` | MAPPED | HIGH | Business description/mission; field itself remains subject to dictionary status |
| 6 | `business_areas` | `Business_Profile.Service_Area` | MAPPED | HIGH | Geographic service coverage |
| 7 | `business_goals` | `Business_Profile.Notes` | OPEN | LOW | Strategic objectives/KPI directives are not general notes; keep OPEN |
| 8 | `supported_domains` | `Pilot_Business_Config.Enabled_Domains_JSON` | MAPPED | HIGH | Functional module/domain list; target dictionary field currently OPEN |
| 9 | `response_tone` | `Business_Profile.Brand_Tone` | MAPPED | HIGH | Conversational persona/voice; bounded profile projection still required |
| 10 | `greeting_enabled` | `Pilot_Business_Config.Response_Style_JSON` | OPEN | LOW | JSON contract required |
| 11 | `emoji_enabled` | `Pilot_Business_Config.Response_Style_JSON` | OPEN | LOW | JSON contract required |
| 12 | `offer_help` | `Pilot_Business_Config.Response_Style_JSON` | OPEN | LOW | JSON contract required |
| 13 | `domain_configs` | `Pilot_Business_Config.Domain_Configs_JSON` | MAPPED | HIGH | Domain-specific configuration; schema/version contract still required before use |
| 14 | `field_mappings` | `Pilot_Business_Config.Field_Mappings_JSON` | MAPPED | HIGH | Dynamic schema field mapping dictionary; must remain validated configuration, not arbitrary executable input |
| 15 | `relation_rules` | `Pilot_Business_Config.Relation_Rules_JSON` | MAPPED | HIGH | Cross-table relational rules; bounded schema and validator still required |
| 16 | `indexer_configs` | `Pilot_Business_Config.Domain_Configs_JSON` | OPEN | LOW | Semantic mismatch: indexer settings are not equivalent to domain config; do not merge |
| 17 | `data_sources` | `Pilot_Business_Config.Data_Sources_JSON` | MAPPED | HIGH | **Correct the meaning**: aliases only, not an authoritative source connection/authorization registry |
| 18 | `config_version` | `Pilot_Business_Config.Config_Version` | MAPPED | HIGH | Config version reference; update/history concurrency mechanism remains open |
| 19 | `config_status` | `Pilot_Business_Config.Status` | MAPPED | HIGH | **Lifecycle conflict**: legacy transformation says active/draft/deprecated; Pilot dictionary description says active/suspended/expired |
| 20 | `config_updated_at` | `Pilot_Business_Config.Updated_At` | MAPPED | HIGH | Config publication/update timestamp; authoritative timestamp generation needs controlled system process |

## 3. Required corrections before any use

### 3.1 Business_ID is only a reference

Phase 1 assigns canonical Business_ID and business lifecycle status to the PostgreSQL control-plane registry, derived from verified channel/account identity. The legacy value and Sheet fields may be used as migration/reference keys only after exact equality and canonical registry binding are verified. The current `Business Admin` Source_Of_Truth label and the differing GLOBAL/BUSINESS_SCOPED dictionary scopes need explicit semantics.

### 3.2 data_sources must remain logical aliases

The current Crosswalk Transformation_Rule says “Authoritative external connection registry JSON” and Notes say “Allowed data source bindings”. Those statements contradict the Phase 1 contract. The legacy `data_sources` values are logical source/domain aliases. The target `Data_Sources_JSON`, if retained, cannot contain operational workbook IDs, tab IDs, source principals, OAuth credentials, allowed fields, access modes or provider grants. The actual Source Binding / Resource Authorization Registry is a separate control-plane authority.

### 3.3 config_status is not business lifecycle

The Crosswalk's legacy enum `active/draft/deprecated` must not be silently transformed into the Data_Dictionary description `active/suspended/expired`. Proposed configuration-lifecycle codes preserving the legacy semantics are `ACTIVE/DRAFT/DEPRECATED`, pending owner approval and exact lifecycle rules. Business-level suspension/expiry remains separately owned by the control-plane.

### 3.4 Price_Currency_Unit and Timezone are not legacy mappings

There is no source column in these 20 Crosswalk rows for either field:
- `Pilot_Business_Config.Price_Currency_Unit` is an ACTIVE, required target with no legacy `Business_Config_Master` mapping. Under DEC-24 it is derived by the platform/operator from the verified internal inventory price field, or a designated price master reconciled to inventory when inventory stores quantity only. The respondent does not supply it. The last verified `Source_Of_Truth=Business Profile` / `Update_Method=MANUAL` metadata is stale against this decision; replace the logical owner and update path only after reading the live allowed metadata vocabulary. Keep Read/Write permissions FALSE until separate approval.
- `Business_Profile.Timezone`, `Pilot_Business_Config.Timezone` and `Pilot_Contacts.Timezone` are separate OPEN definitions. Decide business-operating versus contact-local timezone semantics; never treat one as a fallback for another.

## 4. Target Data_Dictionary checks

The live Data_Dictionary records currently show:
- `Pilot_Business_Config.Data_Sources_JSON`, `Enabled_Domains_JSON`, `Domain_Configs_JSON`, `Field_Mappings_JSON`, `Relation_Rules_JSON` and `Response_Style_JSON` are OPEN.
- `Pilot_Business_Config.Status` field definition is ACTIVE, but this does not approve the exact values/enums.
- `Pilot_Business_Config.Price_Currency_Unit` was last observed ACTIVE/Required/Manual, with `Source_Of_Truth=Business Profile` and example `IRR`. Under DEC-24 the field is populated only from an operator-verified internal inventory/price source. `IRR` remains documentation-only and is not a usable currency/denomination default.
- Business_Profile and Pilot_Business_Config each have zero data rows in the last read-only source audit; no real business value was used to infer these mappings.

## 5. Governance and implementation posture

- Do not edit the 20-row Crosswalk or any Data_Dictionary entry as part of this review.
- Preserve all 148 Crosswalk Read_Allowed and Write_Allowed flags as FALSE.
- Keep External-AI permission separate; the current Crosswalk schema has no `External_AI_Allowed` field.
- No source row, Registry, Qdrant, customer record, workflow, credential, provider endpoint, SMS.ir endpoint, database, Docker or runtime is changed.
- Before any physical update, approve the logical owner, exact source-to-target mapping, JSON schemas, enum transitions and control-plane reference model. Then prepare a minimal diff for review and read back the selected workbook/tab.

## 6. Source contracts

- `PHASE1_BUSINESS_DEPLOYMENT_CONFIGURATION_CONTRACT_2026-11-11.md`: three data planes, canonical Business_ID ownership, Business_Config_Master as first-plane starting source, and explicit separation of logical `data_sources` aliases from operational source binding.
- `PHASE1_PHASE4_CONFIG_OWNERSHIP_RECONCILIATION_2026-11-17.md`: detailed field ownership, timezone/currency findings, lifecycle/control-plane conflicts.


## 5. DEC-24 — Crosswalk consequence

The 20-column legacy `Business_Config_Master` mapping remains unchanged and retains `Read_Allowed=FALSE` / `Write_Allowed=FALSE`. `Price_Currency_Unit` has no legacy source column; that fact does not mean the owner supplies it. The new authority is the operator-verified internal inventory/price master under DEC-24. No Crosswalk row is created for an inventory source unless a distinct, exact source schema is independently inspected and authorized.
