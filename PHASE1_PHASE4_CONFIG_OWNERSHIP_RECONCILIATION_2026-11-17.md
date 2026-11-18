# Phase 1 ↔ Phase 4 Configuration Ownership Reconciliation

**Date:** 2026-11-17  
**Status:** DESIGN RECONCILIATION — NOT OWNER APPROVAL / NOT IMPLEMENTED  
**Scope:** Phase 1 business configuration contract vs Phase 4 Business_Profile / Pilot_Business_Config field ownership. No source data, schema, permission or runtime changes.

## 1. Sources inspected

1. `PHASE1_BUSINESS_DEPLOYMENT_CONFIGURATION_CONTRACT_2026-11-11.md` (GitHub blob SHA `44e8cbfd87b0d182e53ea7c86fe8d96d05184423`).
2. Live Google Sheets workbook selected via the n8n Google Sheets resource picker: `Phase4_Synthetic_Test_Data_Pack — Native Google Sheets`.
3. Selected `Data_Dictionary` tab (Google sheet ID `1565046222`), read in existing inactive read-only audit workflow `QH3UpAIMnbA5EB6m`, execution `5106`, 276 rows returned.
4. The same read-only audit confirmed `Business_Profile` and `Pilot_Business_Config` each returned zero data rows. No source field values were present to infer an actual business setting.

## 2. Phase 1 contract — what it does and does not say

The Phase 1 deployment configuration contract separates three data planes:

1. Business Profile / Behavior Configuration.
2. Business Resource and Authorization Registry.
3. Business Workflow Deployment Manifest.

It explicitly says that `Business_Config_Master` remains the starting source for the first plane, not the authority for the other two. Its section 3.1 lists the existing logical configuration groups (`domain_configs`, `field_mappings`, `relation_rules`, `indexer_configs`) and includes “response style and policy fields, such as the configured currency unit where explicitly defined”.

**Currency implication:** `Price_Currency_Unit` belongs logically to the Business Profile / Behavior Configuration plane. It is not a source-binding, credential, provider-authorization or deployment-manifest field. The Phase 1 contract does not prove the exact physical field lineage from the legacy `Business_Config_Master` record into the newer `Pilot_Business_Config` tab.

**Timezone implication:** the reviewed Phase 1 deployment configuration contract contains no `Timezone` field and does not assign a timezone owner. Therefore, Phase 1 cannot be cited as evidence that either `Business_Profile.Timezone` or `Pilot_Business_Config.Timezone` is already canonical.

## 3. Verified Data_Dictionary evidence (execution 5106)

| Table | Field | Required | Dictionary Status | Source_Of_Truth | Description / note |
|---|---|---:|---|---|---|
| `Business_Profile` | `Timezone` | False | OPEN | blank | Requires data-contract confirmation |
| `Pilot_Business_Config` | `Timezone` | False | OPEN | blank | Requires data-contract confirmation |
| `Pilot_Contacts` | `Timezone` | False | OPEN | blank | Separate contact-scoped field; semantics not approved |
| `Pilot_Business_Config` | `Price_Currency_Unit` | True | ACTIVE | Business Profile | “Default currency unit for pricing and financial reports”; example IRR; update method MANUAL |
| `Pilot_Business_Config` | `Status` | True | ACTIVE | Config Engine | Description: active/suspended/expired business-rule state; example ACTIVE; update method UPSERT |

Additional verified facts:
- `Price_Currency_Unit` is one of the 20 `Pilot_Business_Config` headers.
- There is no `Price_Currency_Unit` header among the 29 `Business_Profile` headers.
- `Business_Profile.Timezone` and `Pilot_Business_Config.Timezone` are both OPEN with no source owner.
- `Pilot_Contacts.Timezone` is a third, separate field and must not be confused with the business's operating timezone.
- The `Status` row's Data_Dictionary `Status=ACTIVE` means the field definition is accepted in the dictionary; it does **not** approve the field's exact runtime value enum or transition logic. The description/sample support the proposed three states but do not themselves constitute an approved enum.
- The example value `IRR` is documentation only; it is not an actual business value. Both business tabs have zero data rows.

## 4. Corrected ownership recommendations

### 4.1 Price_Currency_Unit

Apply DEC-24 and separate the three meanings that were previously conflated:

1. **Configuration custodian / plane:** the field remains in the Business Profile / Behavior Configuration plane and its existing storage target remains `Pilot_Business_Config.Price_Currency_Unit`. This describes where the approved business configuration projection is stored; it does not make the business profile or respondent the source of the price amount.
2. **Authoritative data source:** the platform/operator-verified internal inventory price field is authoritative when it contains the sale price and explicit denomination/scale metadata. If inventory stores quantity only, the operator-designated price master is authoritative only after exact item/SKU/variant/location/effective-period reconciliation to inventory.
3. **Update path:** an operator selects and verifies the actual source; the controlled Config Engine/system creates or updates the approved configuration revision. The business respondent does not supply or override currency, denomination or amount scale.
4. **Legacy source boundary:** the inspected 20-column `Business_Config_Master` Crosswalk contains no source mapping for this field. Do not invent one. The internal inventory/price source is a distinct, separately inspected and authorized source, not a missing legacy Business_Config_Master column.
5. **Data_Dictionary correction:** the last verified `Source_Of_Truth=Business Profile` and `Update_Method=MANUAL` no longer reflect DEC-24. Change their semantics so the field's value is sourced from the verified internal inventory/price authority and is written through a controlled operator/Config-Engine path. First clarify whether `Source_Of_Truth` records authority or logical configuration plane. If it records authority, the approved value must identify the internal inventory/price authority; if it records only logical plane, a separate source-provenance contract must unambiguously bind the value to the inventory/price master. The exact allowed token must be read from the live Data_Dictionary; do not invent one.
6. Keep `Required=True` / `Nullable=False` and the existing target field. Do not add a duplicate currency field to `Business_Profile`.
7. Do not treat `Example_Value=IRR` as a real configured currency or as enough information to distinguish Rial from Toman. Use the strict versioned money-unit profile contract; no default is allowed.
8. V1 supports one active, verified unit profile per Business_ID/config revision. Mixed/ambiguous denominations block price use rather than creating per-item/per-branch complexity.

### 4.2 Timezone

Keep all three Timezone fields OPEN until their separate meanings and source mappings are approved.

Proposed semantic separation:
- `Pilot_Business_Config.Timezone`: candidate **business operating timezone**, used only by approved business-level scheduling, local service windows and lifecycle timing.
- `Pilot_Contacts.Timezone`: candidate **contact/recipient timezone**, used only where policy explicitly schedules relative to the individual recipient.
- `Business_Profile.Timezone`: currently redundant/undefined. Keep OPEN and non-authoritative; no fallback to it.

For a future Phase 4 schedule, the system must state which clock governs each policy (business-local or recipient-local). It must never silently substitute server timezone or infer a zone from country, phone number or locale. Where civil-time rules are required, use an approved IANA timezone identifier; store event instants in UTC and convert at the policy boundary.

The proposed target remains `Pilot_Business_Config.Timezone`, but this is a Phase 4 design recommendation only, not an approved Phase 1 fact or current runtime source.

### 4.3 Status

Keep the proposed values `ACTIVE`, `SUSPENDED`, `EXPIRED` as a sensible candidate based on the dictionary description and example, but do not describe them as approved values yet. The dictionary's field-definition `Status=ACTIVE` and the business-row `Status` value are two different meanings.

Missing/unknown runtime status must continue to fail closed. Expiry timestamps remain independently enforced.

## 5. Required evidence before resolving ownership

Before updating Data_Dictionary ownership or permitting runtime consumption, obtain and record:

1. Exact source field/group and current version from the actual `Business_Config_Master` source (or an owner-confirmed redacted schema/value mapping if that source is no longer accessible).
2. Explicit mapping from that source to `Pilot_Business_Config.Price_Currency_Unit`, including transformation/null behavior.
3. Owner-confirmed cutover statement naming the effective source of truth and whether old-source fallback is prohibited.
4. For Timezone, an explicit decision about business-local vs contact-local scheduling semantics, with exact field ownership for each.
5. Exact controlled enum/validation schema and update authority for the affected field(s).

Until these are evidenced, keep the affected Timezone fields OPEN, do not alter Price_Currency_Unit Source_Of_Truth, do not dual-write, and do not select a fallback source.

## 6. Impact on Phase 4 draft

This reconciliation supersedes only the premature ownership bullets in `PHASE4_BUSINESS_CONFIG_OPEN_DECISIONS_DRAFT_2026-11-16.md`:
- `Price_Currency_Unit` remains stored in the Behavior Configuration plane, but its authoritative value is derived from the operator-verified internal inventory/price master under DEC-24. It has no legacy `Business_Config_Master` source mapping. The old `Business Profile` / `MANUAL` metadata semantics are superseded.
- Business timezone ownership is not established by Phase 1; `Pilot_Business_Config.Timezone` remains a candidate target, not an approved canonical field.
- The Timezone fields in Business_Profile, Pilot_Business_Config and Pilot_Contacts are distinct scopes unless an explicit schema decision says otherwise.

All other proposals (Status enum, verification-flag representation, JSON contract, config history and transaction model) remain unapproved.

## 7. Safety / implementation posture

No Google Sheet, Data_Dictionary, Schema_Crosswalk, Registry, customer row, Business_Config_Master source row, Qdrant collection, workflow, credential, SMS.ir endpoint, PostgreSQL schema, Docker or runtime was changed by this review. Existing deny-by-default permissions and all Phase 4 no-send/no-activation controls remain unchanged.


## 8. Additional Schema_Crosswalk findings (execution 5104)

The existing `Schema_Crosswalk` tab was read through the inactive read-only workflow `uplBvYZyrXXwZJsw`, execution `5104`. All 148 rows were returned. The 20 source mappings for `Bale_CRM_Test.Business_Config_Master` show:

| Legacy source column | Current Crosswalk target | Mapping status | Reconciliation |
|---|---|---|---|
| `business_id` | `Pilot_Business_Config.Business_ID` | MAPPED | Must remain a checked reference only; Phase 1 assigns canonical Business_ID authority to PostgreSQL control-plane registry |
| `data_sources` | `Pilot_Business_Config.Data_Sources_JSON` | MAPPED | **Conflicts with Phase 1 wording**: current Transformation_Rule says “Authoritative external connection registry JSON” and Notes say “Allowed data source bindings”, but Phase 1 says these are logical aliases only |
| `config_status` | `Pilot_Business_Config.Status` | MAPPED | **Lifecycle enum conflict**: transformation describes `active/draft/deprecated`, while the current Data_Dictionary description says `active/suspended/expired` |
| `config_version` | `Pilot_Business_Config.Config_Version` | MAPPED | Compatible in principle with versioned configuration; the current snapshot/history write protocol is still unresolved |
| `greeting_enabled`, `emoji_enabled`, `offer_help` | `Pilot_Business_Config.Response_Style_JSON` | OPEN | Kept OPEN pending a bounded JSON schema |
| `indexer_configs` | `Pilot_Business_Config.Domain_Configs_JSON` | OPEN | Semantic mismatch already acknowledged; do not merge indexer settings into domain config without a separate mapping decision |

No Crosswalk row was found for `Price_Currency_Unit` or `Timezone` in the 20 source fields. This reinforces that neither has a proven legacy mapping from `Business_Config_Master`.

All 148 Crosswalk records still have `Read_Allowed=FALSE` and `Write_Allowed=FALSE`. The observed mapping statuses do not authorize data access or migration.

## 9. Corrected Data_Sources_JSON boundary

Phase 1 explicitly states that legacy `data_sources` values are logical labels/aliases, not operational source locators or authorizations. It separately places exact spreadsheet/document IDs, tab IDs, source principals, schemas and record-ID fields in the Business Resource and Authorization Registry / source-binding records.

Therefore:
- `Pilot_Business_Config.Data_Sources_JSON`, if retained, may hold only logical domain/source aliases for backward-compatible display or mapping during transition.
- It must not hold or resolve the authoritative workbook ID, tab ID, OAuth credential, source principal, access mode, allowed-field grant or source connection.
- Its consumer and transformation rule must not describe it as an “authoritative external connection registry”.
- Exact resource access remains exclusively in the independently governed Source Binding / Resource Authorization Registry and its server-side resolver.
- The existing Crosswalk row is MAPPED but the target Data_Dictionary field is OPEN, which is not permission to consume the current mapping. Correct the Crosswalk wording/status through a separately reviewed metadata change only after the owner approves it; do not mutate the live row in this phase.

## 10. Corrected Status and Business_ID boundaries

### 10.1 Configuration status versus business lifecycle

The Phase 1 contract separates:
- Business_ID and **business lifecycle status**, owned by the PostgreSQL control-plane registry; and
- versioned Business Behavior Configuration, which includes configuration version/status.

The live Crosswalk maps legacy `config_status` to `Pilot_Business_Config.Status` and describes its legacy values as `active`, `draft`, `deprecated`. The Pilot Data_Dictionary describes that same target field as active/suspended/expired.

These are not safely interchangeable. Do not map `draft` to `SUSPENDED` or `deprecated` to `EXPIRED` without an explicit lifecycle transition table. The prior three-value Phase 4 proposal `ACTIVE/SUSPENDED/EXPIRED` is withdrawn as an assumed migration enum. Preserve the legacy semantics until the owner approves a target configuration-lifecycle contract. If the business needs operational suspension/expiry, model the business lifecycle separately in the control-plane rather than overloading configuration revision status.

### 10.2 Business_ID

Phase 1 states that canonical `Business_ID` and business lifecycle status are owned by the PostgreSQL control-plane registry and resolved from verified channel/account identity. Business Profile/Config sheets may carry a controlled reference for joins, but:
- neither a Sheet cell, inbound body nor LLM output establishes tenant identity;
- the Business Admin may request/onboard a business, but the trusted control-plane registry allocates/verifies the canonical key;
- `Business_Config_Master.business_id` and the two current Sheet `Business_ID` fields must be reconciled as references during migration, not treated as independent identity authorities;
- the differing Data_Dictionary scope rules (`GLOBAL` on Business_Profile and `BUSINESS_SCOPED` on Pilot_Business_Config) must not create two competing identities; document the shared external control-plane key and the exact foreign-key/reference meaning.

The current Data_Dictionary Source_Of_Truth value `Business Admin` should not be changed until the owner confirms whether it describes the request initiator or the canonical identity authority. Phase 1's canonical authority is the control-plane registry.

## 11. Updated decision posture

The following prior assumptions are superseded:
- Do not treat `Pilot_Business_Config.Status` as an already-approved `ACTIVE/SUSPENDED/EXPIRED` migration enum.
- Do not treat `Data_Sources_JSON` as the source-authorization registry.
- Do not treat Sheet `Business_ID` values as canonical tenant authority.
- Do not assign Price_Currency_Unit a proven legacy mapping; none exists in the inspected 20-column Crosswalk mapping.
- Do not assign Timezone a Phase 1 source; it is absent from the reviewed Phase 1 contract and the inspected Business_Config_Master mapping.

Before any metadata or source write, the architecture review must approve: (a) the Business_ID reference model against the control-plane; (b) separate business/config lifecycle states and an exact migration enum map; (c) logical-only semantics for Data_Sources_JSON vs source bindings; (d) DEC-24 inventory/price authority, controlled update path and exact allowed metadata tokens for Price_Currency_Unit; and (e) business vs contact timezone semantics.


## 12. Qualification — legacy config enum and timestamp evidence (2026-11-17)

The complete target field inventory is in `PHASE4_PILOT_BUSINESS_CONFIG_FIELD_LINEAGE_MATRIX_2026-11-17.md`.

- The existing Crosswalk Transformation_Rule text for `config_status` describes active/draft/deprecated. No separate source-side enum schema or exhaustive allowed-value list was independently inspected. Therefore these are candidate legacy semantics only, not a confirmed runtime enum. Any target enum, case mapping and transition table remains OPEN.
- The Crosswalk correspondence `config_updated_at` → `Updated_At` conflicts with the target Data_Dictionary definition of `Updated_At` as `System / Event Pipeline` / `SYSTEM_AUTO`. Preserve the old timestamp as provenance/history or define a bounded one-time import rule; do not blindly copy it into the system-generated current timestamp.
- Crosswalk MAPPED does not make a target OPEN JSON field approved. The target definitions for Enabled_Domains_JSON, Domain_Configs_JSON, Data_Sources_JSON, Field_Mappings_JSON and Relation_Rules_JSON remain OPEN.


## 13. DEC-24 update — logical storage vs. value authority

The Business Profile / Behavior Configuration plane is the configuration custodian, not the authoritative producer of the monetary amount. `Pilot_Business_Config.Price_Currency_Unit` stores the approved, versioned projection. The internal inventory/price master is the authority for currency identity, actual source denomination and amount scale. The operator verifies the exact source; the Config Engine controls the projection/update.

The respondent-facing V3 questionnaire and confirmation summary must not ask the business owner for currency or unit. A claimed mismatch is recorded as a discrepancy for operator review only. No live source connection or permission is inferred from DEC-24.

The legacy `Business_Config_Master` Crosswalk stays exactly as inspected; no row is fabricated for the inventory source. Exact Data_Dictionary `Source_Of_Truth` and `Update_Method` tokens remain unresolved until the live tab can be read. The last revalidation attempt failed with DNS `EAI_AGAIN`; therefore no apply-ready row ID or exact token can be certified.
