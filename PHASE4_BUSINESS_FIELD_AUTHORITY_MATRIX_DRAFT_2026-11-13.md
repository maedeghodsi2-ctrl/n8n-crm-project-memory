# Phase 4 — Business Field Authority Matrix (staging draft)

**Date:** 2026-11-13  
**Status:** DESIGN / STAGING ONLY — NOT A LIVE CROSSWALK, NOT AN ACCESS GRANT  
**Input evidence:** Library snapshot `Phase4_Metadata_Import(2).xlsx`, modified 2026-11-08; `Data_Dictionary` contains 29 `Business_Profile` fields and 20 `Pilot_Business_Config` fields. This is a stored snapshot, not a live Google Sheets read.  
**Scope:** The 49-field schema inventory only. No commercial source values or row data are reproduced.

## 1. Phase 1 authority alignment

The Phase 1 contracts establish the following, and the Phase 4 mapping must preserve it:

- Phase 1 logical configuration entity is `Business_Config_Master`, with an exact resolver and exactly one active configuration for a Business_ID. The single-row audit was evidence of the observed sample only, not a multi-tenant production proof.
- Phase 1 found the `Business_Profile` Key/Value tab's authority and overlap unresolved. The ten-key typed-parity comparison found logical value parity for the supplied comparison only; for the two list fields, JSON arrays in `Business_Config_Master` were the structured configuration candidate, while `Business_Profile` was treated as a read-only legacy projection. That result does not approve a global migration or a new 29-column source.
- Phase 4's `Pilot_Business_Config` is therefore treated as the **target successor/normalized operational-config contract** for the Phase 1 configuration concept, not as proof that it is already the live source of truth. The old `Business_Config_Master` must not run beside it as a fallback or competing writer. Cutover requires exact source binding, migration reconciliation, one active row per Business_ID, version control and explicit owner approval.
- The 29-field `Business_Profile` Data_Dictionary contract is a future profile schema candidate. It is not evidence that the old Key/Value tab already has those 29 physical headers or approved row values.

References:
- `phase-specification/109_PHASE1_CANONICAL_FAST_STATE_SCHEMA_V2_RECONCILIATION_2026-11-02.md`
- `phase-specification/111_PHASE1_OWNER_AUDIT_RECONCILIATION_AND_LIFECYCLE_DECISIONS_2026-11-02.md`
- `phase-specification/115_BUSINESS_PROFILE_BCM_TYPED_VALUE_PARITY_2026-11-02.md`

## 2. One identical governance policy for both Phase 4 tabs

Both tabs use the same controls; their domain roles differ:

1. Bind every operation to a trusted tenant/source binding. Business_ID in a row is a consistency value only, never the authority to choose the tenant, workbook, tab, credential, consumer or target.
2. Deny by default. Every candidate field begins `Mapping_Status=OPEN`, `Read_Allowed=false`, `Write_Allowed=false`. External-AI/LLM use is a third, independent permission and starts denied.
3. Match exact live workbook, tab, header, column position and canonical field. Duplicate, missing, blank or changed headers block the complete read/projection; no header-name guessing.
4. Require data type, required/nullability, privacy, source owner, consumer, purpose, transformation, provenance, lifecycle and conflict policy per field.
5. Data_Dictionary `ACTIVE` means only that a schema contract exists. It does not grant source access, registry projection, LLM access, Qdrant indexing or write permission. `PUBLIC` also does not automatically grant external retrieval. Confidential fields do not flow to external AI.
6. Normalize only with an explicitly named field-specific deterministic rule. Preserve ordered list order. Do not globally coerce arbitrary text to JSON or split arbitrary strings.
7. Business_Config resolution returns exactly one active config for a Business_ID. Zero or multiple active rows, expired config, unknown status, version conflict or source mismatch blocks. Never select first row.
8. Writes require per-field approval, defined mutation semantics, expected-version compare/conflict handling, owner and target approval, rollback/recovery and read-back assertions.
9. No implicit cross-tab synchronization or dual writers. Any projection is explicit, versioned and one-way.
10. A DNS error, timeout, empty/incomplete response, partial pagination, schema drift, permission error, unknown source binding or failed read-back is a failed/unknown source state—not an empty dataset. It must not trigger delete, fallback, replacement or partial registry writes.

## 3. Intended field ownership boundary (not yet activated)

- `Business_Profile`: profile facts and descriptive attributes only. This is the intended owner domain for profile-only data after the physical source binding and profile migration are proven.
- `Pilot_Business_Config`: machine-readable operational settings, policy/configuration JSON, and engine-managed configuration lifecycle. This is the intended normalized target for the Phase 1 `Business_Config_Master` logical configuration.
- `Business_Config_Master`: Phase 1 incumbent configuration candidate / migration evidence. Do not use it as a parallel runtime source after cutover, and do not use it as an automatic fallback before cutover.
- `Business_Profile` legacy Key/Value data: legacy evidence only until key authority, row mapping and migration are verified. It is not a 29-column live source by inference.

### Known field collisions / unresolved ownership

- `Business_ID`: the trusted tenant binding is authoritative. The Data_Dictionary snapshot also disagrees on scope (`GLOBAL` in Business_Profile vs `BUSINESS_SCOPED` in Pilot_Business_Config); reconcile this in the dictionary. Both tab values must match the binding.
- `Timezone`: present in both tables, both OPEN, no Source_Of_Truth or Update_Method. Keep both denied until one canonical owner and any one-way projection are explicitly selected.
- `Source_System`, `Source_Record_ID`, `Verification_Status`: same header names in both tables, but they are per-record provenance; do not copy them across tabs as if they represented the same source record.
- `Business_Profile.Verified` and `Pilot_Business_Config.Source_Verified`: both STRING in this dictionary snapshot. Do not cast either to boolean or treat them as equivalent.
- `Price_Currency_Unit`: exists in Pilot_Business_Config, while Data_Dictionary names `Business Profile` as its source of truth; no corresponding Business_Profile field exists. This source-path mismatch stays OPEN.
- `Profile_Version` and `Config_Version` are distinct lifecycle versions and must not be synchronized.
- The same policy applies to both tabs, but identical controls do not mean identical field owners.

## 4. Field inventory — 29 Business_Profile fields

The rows below reproduce schema metadata only from the 2026-11-08 snapshot. "ACTIVE" and "OPEN" are Data_Dictionary schema statuses, not Crosswalk statuses or access permissions.

| Field | Type | Required | Nullable | Uniqueness | Scope | Data Dictionary Source_Of_Truth | Update_Method | Privacy | DD Status | Field-level rule / unresolved issue |
|---|---|---|---|---|---|---|---|---|---|---|
| Business_ID | STRING | TRUE | FALSE | PRIMARY_KEY | GLOBAL | Business Admin | MANUAL | INTERNAL | ACTIVE | Trusted tenant binding only; tab value is a consistency check |
| Public_Business_Name | STRING | TRUE | FALSE | NON_UNIQUE | BUSINESS_SCOPED | Business Profile | MANUAL | PUBLIC | ACTIVE | Profile-field candidate; source binding and field-level read purpose still required |
| Legal_Business_Name | STRING | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | Business Profile | MANUAL | CONFIDENTIAL | ACTIVE | Confidential profile field; deny external-AI flow |
| Business_Category | STRING | TRUE | FALSE | NON_UNIQUE | BUSINESS_SCOPED | Business Profile | MANUAL | PUBLIC | ACTIVE | Profile-field candidate; PUBLIC is not an automatic external-AI grant |
| Business_Description | STRING | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | OPEN | OPEN | INTERNAL | OPEN | Schema target only; source and update contract missing |
| Products_And_Services | STRING | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | OPEN | OPEN | INTERNAL | OPEN | Schema target only; source and update contract missing |
| Service_Area | STRING | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | OPEN | OPEN | INTERNAL | OPEN | Schema target only; source and update contract missing |
| Website_URL | STRING | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | OPEN | OPEN | INTERNAL | OPEN | Schema target only; source and update contract missing |
| Public_Contact_Channel | STRING | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | OPEN | OPEN | INTERNAL | OPEN | Schema target only; purpose and disclosure scope missing |
| Public_Contact_Details | STRING | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | OPEN | OPEN | INTERNAL | OPEN | Schema target only; purpose and disclosure scope missing |
| Brand_Tone | STRING | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | Business Profile | MANUAL | INTERNAL | ACTIVE | Profile-field candidate; external model use is a separate approval |
| Supported_Languages | STRING | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | OPEN | OPEN | INTERNAL | OPEN | Schema target only; source and update contract missing |
| Timezone | STRING | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | OPEN | OPEN | INTERNAL | OPEN | Collision with Pilot_Business_Config.Timezone; ownership unresolved |
| Business_Hours_JSON | JSON | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | OPEN | OPEN | INTERNAL | OPEN | JSON schema and authoritative source missing; no free-form parsing |
| Approved_Facts_JSON | JSON | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | Business Profile | MANUAL | INTERNAL | ACTIVE | Profile facts candidate; approval/provenance schema and consumer scope still required |
| Approved_Claims_JSON | JSON | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | OPEN | OPEN | INTERNAL | OPEN | Claims schema and approval authority missing |
| Prohibited_Claims_JSON | JSON | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | Compliance Officer | MANUAL | CONFIDENTIAL | ACTIVE | Confidential compliance data; never external-AI flow |
| Return_Policy | STRING | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | OPEN | OPEN | INTERNAL | OPEN | Schema target only; policy owner and evidence missing |
| Warranty_Policy | STRING | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | OPEN | OPEN | INTERNAL | OPEN | Schema target only; policy owner and evidence missing |
| Service_Policy | STRING | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | OPEN | OPEN | INTERNAL | OPEN | Schema target only; policy owner and evidence missing |
| Privacy_Policy_URL | STRING | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | OPEN | OPEN | INTERNAL | OPEN | Schema target only; authoritative URL and validation missing |
| Source_System | STRING | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | OPEN | OPEN | INTERNAL | OPEN | Provenance metadata; must describe this profile record only |
| Source_Record_ID | STRING | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | OPEN | OPEN | INTERNAL | OPEN | Provenance metadata; stable source ID and binding missing |
| Verified | STRING | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | OPEN | OPEN | INTERNAL | OPEN | Type is STRING; do not cast to boolean or infer verification |
| Verification_Status | STRING | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | OPEN | OPEN | INTERNAL | OPEN | Verification state machine and evidence contract missing |
| Verified_By | STRING | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | OPEN | OPEN | INTERNAL | OPEN | Verifier identity/evidence contract missing |
| Verified_At | STRING | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | OPEN | OPEN | INTERNAL | OPEN | Timestamp format and authoritative verifier event missing |
| Profile_Version | STRING | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | OPEN | OPEN | INTERNAL | OPEN | Profile version semantics/conflict rule missing |
| Notes | STRING | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | OPEN | OPEN | INTERNAL | OPEN | Generic notes are not an approved substitute for business goals or claims |


## 5. Field inventory — 20 Pilot_Business_Config fields

| Field | Type | Required | Nullable | Uniqueness | Scope | Data Dictionary Source_Of_Truth | Update_Method | Privacy | DD Status | Field-level rule / unresolved issue |
|---|---|---|---|---|---|---|---|---|---|---|
| Business_ID | STRING | TRUE | FALSE | PRIMARY_KEY | BUSINESS_SCOPED | Business Admin | MANUAL | INTERNAL | ACTIVE | Trusted tenant binding only; config row must match it |
| Config_Version | STRING | TRUE | FALSE | NON_UNIQUE | BUSINESS_SCOPED | Config Engine | UPSERT | INTERNAL | ACTIVE | Engine-managed version; use expected-version conflict control |
| Status | STRING | TRUE | FALSE | NON_UNIQUE | BUSINESS_SCOPED | Config Engine | UPSERT | INTERNAL | ACTIVE | Engine-managed lifecycle; not interchangeable with greeting/emoji/offer toggles |
| Locale | STRING | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | OPEN | OPEN | INTERNAL | OPEN | Schema target only; source and canonical owner missing |
| Timezone | STRING | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | OPEN | OPEN | INTERNAL | OPEN | Collision with Business_Profile.Timezone; ownership unresolved |
| Price_Currency_Unit | STRING | TRUE | FALSE | NON_UNIQUE | BUSINESS_SCOPED | Business Profile | MANUAL | INTERNAL | ACTIVE | Dictionary says Business Profile owns it, but no matching profile field exists; source path unresolved |
| Response_Style_JSON | JSON | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | OPEN | OPEN | INTERNAL | OPEN | Requires a versioned response-style schema before legacy toggles can map |
| Enabled_Domains_JSON | JSON | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | OPEN | OPEN | INTERNAL | OPEN | Structured operational config; do not populate from unverified legacy values |
| Domain_Configs_JSON | JSON | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | OPEN | OPEN | INTERNAL | OPEN | Structured operational config; distinct from indexer_configs |
| Data_Sources_JSON | JSON | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | OPEN | OPEN | INTERNAL | OPEN | Source bindings must be registry-derived and trusted; no caller-selected IDs |
| Business_Policies_JSON | JSON | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | Policy Admin | UPSERT | INTERNAL | ACTIVE | Policy-admin candidate; exact policy schema and approval still required |
| Field_Mappings_JSON | JSON | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | OPEN | OPEN | INTERNAL | OPEN | Structured operational mapping; explicit schema/version and allowlist required |
| Relation_Rules_JSON | JSON | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | OPEN | OPEN | INTERNAL | OPEN | Structured operational mapping; explicit schema/version and allowlist required |
| Source_System | STRING | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | OPEN | OPEN | INTERNAL | OPEN | Provenance metadata; must describe this config record only |
| Source_Record_ID | STRING | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | OPEN | OPEN | INTERNAL | OPEN | Provenance metadata; stable source ID and binding missing |
| Source_Verified | STRING | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | OPEN | OPEN | INTERNAL | OPEN | Type is STRING; distinct from Verified until semantics proven |
| Verification_Status | STRING | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | OPEN | OPEN | INTERNAL | OPEN | Verification state machine and evidence contract missing |
| Effective_At | TIMESTAMP | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | System / Event Pipeline | SYSTEM_AUTO | INTERNAL | ACTIVE | System-owned timestamp; Registry stores string, so explicit RFC3339 conversion/validation needed |
| Expires_At | TIMESTAMP | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | System / Event Pipeline | SYSTEM_AUTO | INTERNAL | ACTIVE | System-owned timestamp; Registry stores string, so explicit RFC3339 conversion/validation needed |
| Updated_At | TIMESTAMP | FALSE | TRUE | NON_UNIQUE | BUSINESS_SCOPED | System / Event Pipeline | SYSTEM_AUTO | INTERNAL | ACTIVE | System-owned timestamp; Registry stores string, so explicit RFC3339 conversion/validation needed |


## 6. Proposed 49-field Crosswalk slice — not ready to import

The 49 fields above form a schema-staging list only. The current snapshot does **not** prove the exact live source workbook ID, header row, physical column index/letter, formulas, hidden/protected state, current Business_ID values, or current row counts for the two tabs. Therefore:

- Do not create live Crosswalk rows from the snapshot alone.
- Once live Google Sheets reads recover, verify the exact physical headers and workbook/tab binding. Only then create 49 Crosswalk rows with source workbook/tab/column facts copied from the live read.
- Until that read succeeds, each of the 49 candidates is conceptually `OPEN / Read=false / Write=false / External-AI=false`; no 49-row import is authorized by this staging document.
- Existing 148 Crosswalk rows remain unchanged. The 20 legacy `Business_Config_Master` rows (14 MAPPED/HIGH and 6 OPEN/LOW in the 2026-11-08 snapshot) remain read/write denied. Historical MAPPED labels do not establish current authority.

## 7. Explicit registry projection boundaries

Fresh read-only n8n schema inspection on 2026-11-13 found these actual table shapes and zero rows in each:

### Business Config Registry
`Business_ID`, `Config_Version`, `Config_JSON`, `Enabled`, `Verified`, `Source_System`, `Source_Record_ID`, `Effective_At`, `Expires_At`, `Updated_At`, `Verification_Status`.

Candidate mapping only (not enabled):
- Business_ID ← trusted tenant binding.
- Config_Version ← exact Pilot_Business_Config.Config_Version, after migration/cutover and active-version rules pass.
- Config_JSON ← deterministic allowlisted projection of approved operational config fields only; no blind whole-row JSON.
- Enabled ← explicit lifecycle rule across Status, Effective_At, Expires_At; do not copy Status as boolean.
- Verified/Verification_Status and source lineage ← only after evidence contract; do not cast string flags.
- Effective/Expires/Updated timestamps ← validate and serialize to the Registry's current STRING columns using a single documented RFC3339 format. Data_Dictionary types are TIMESTAMP, so this mismatch requires an explicit conversion test.

### Outbound Line Registry
This is populated only from verified provider-line evidence: provider account, line reference/number, provider environment, line purpose, service/pattern eligibility, opt-out policy, report-lookup capability and provider approval evidence. Business profile/config fields do not establish telecom-provider permissions.

### Message Template Registry
This is populated only from verified provider template evidence: provider template ID/version, exact message class, trigger event, parameters/schema, template body/content mode, sender line/identity binding, effective/expiry, opt-out policy and approval reference. Business profile/config fields do not establish a provider-approved template.

The three Registry projections are separate. Never infer provider line or template approval from a Business_Profile or Pilot_Business_Config field.

## 8. Current evidence and blockers

- The 2026-11-08 workbook snapshot has 29 + 20 = 49 Data_Dictionary fields; it is not a live source refresh.
- Three fresh read-only n8n Data Table inspections on 2026-11-13 found zero rows in Business Config, Outbound Line and Message Template registries.
- Google Sheets read-only executions 5098, 5099 and 5100 failed at initial read nodes with a DNS resolver error. The 2026-11-10 live business-tab audit found zero Business_ID rows at that time; current live row counts remain UNKNOWN.
- No Sheet, Crosswalk, Data_Dictionary, Registry row, n8n workflow, provider credential or SMS.ir setting was changed. No HTTP request, message send, publish or activation occurred.

## 9. Next sequence

1. Restore Google Sheets read connectivity; do not keep retrying the same DNS fault without a connectivity change.
2. Re-read live headers, physical positions, workbook ID, Business_ID counts, duplicate/blank keys, formulas, protections and Data_Dictionary rows.
3. Verify the Phase 1-to-Phase 4 configuration cutover source: exactly one selected active source per Business_ID, no dual-read fallback, and migration reconciliation from the Phase 1 Business_Config_Master candidate to the Pilot_Business_Config target if that is the approved cutover.
4. Build the 49 live Crosswalk rows only from verified physical metadata; all remain OPEN/read-denied/write-denied at creation.
5. Resolve dictionary OPEN fields and collisions; approve exact field read purposes. External-AI grants remain separate.
6. Test the deterministic Business Config Registry projection in an isolated synthetic target, including JSON schema, timestamp serialization, version conflict and read-back.
7. Keep Outbound Line / Message Template evidence intake separate and keep all SMS delivery paths locked until their own release gate.

**Safety state:** Main Due Worker, Sender Adapter, Poller and Cleanup remain inactive. Sender Sandbox/Production POST and Poller Sandbox/Production GET nodes remain disabled. Manual-send authorization remains false. No real SMS or provider HTTP call.
