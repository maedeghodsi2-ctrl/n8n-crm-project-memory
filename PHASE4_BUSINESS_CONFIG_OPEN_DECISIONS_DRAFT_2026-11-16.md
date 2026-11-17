# Phase 4 Business Configuration — Open Decisions and Proposed Resolutions

**Date:** 2026-11-16  
**Status:** DESIGN PROPOSAL — NOT OWNER-APPROVED / NOT IMPLEMENTED  
**Basis:** Live selected-sheet headers and Data_Dictionary metadata read on 2026-11-16; Phase 1 deployment/configuration contract; Phase 4 Business Source Governance Contract v1.1; Business Config Registry projection draft.

This document turns known schema gaps into explicit proposals. It does not authorize Sheet/Data_Dictionary/Crosswalk/Registry writes, data migration, customer-data reads, Qdrant indexing, external-AI processing, SMS, or workflow activation.

## 1. Canonical source boundary

Keep the Phase 1 → Phase 4 configuration lineage explicit:

- `Business_Profile` is the intended future owner of descriptive business/profile facts after its physical source binding and profile migration are verified.
- `Pilot_Business_Config` is the intended normalized configuration successor/target for the Phase 1 `Business_Config_Master` logical configuration. The migration/cutover has not been proven.
- `Business_Config_Master` remains historical/migration evidence. Do not dual-write, automatically fall back, or run it and `Pilot_Business_Config` as parallel runtime authorities.
- The trusted control-plane tenant/source binding supplies Business_ID. Neither Sheet row nor caller/LLM content may establish or select tenant identity.

Apply the same security/governance rules to both tabs, while preserving distinct ownership.

## 2. Timezone — one operational owner

**Observed gap:** `Timezone` exists in both tabs and both Data_Dictionary contracts are OPEN with no approved source owner/update method.

**Proposal:**
- Make `Pilot_Business_Config.Timezone` the sole canonical operational timezone for business scheduling, quiet hours, time-window checks and local-date interpretation.
- Keep `Business_Profile.Timezone` OPEN and unused by runtime. It may be removed in a later schema revision or retained only as a non-authoritative legacy display field; it must not be a second writer or fallback.
- Require an IANA timezone identifier (for example `Europe/Berlin`) and reject ambiguous abbreviations/offset-only values when civil-time rules are needed.
- Store event/commit instants in UTC with explicit RFC3339 offsets. Convert to local time only at business-policy boundaries using the one canonical timezone.
- Missing, invalid or ambiguous timezone blocks operations that require local scheduling; do not silently use server timezone.

**Data_Dictionary follow-up:** define the exact data type/format, source owner, update method, validation rule, privacy class and consumer. Do not alter either existing field until approved.

## 3. Price_Currency_Unit — reconcile source ownership

**Observed gap:** `Pilot_Business_Config.Price_Currency_Unit` is required and present, but its Data_Dictionary `Source_Of_Truth` says `Business Profile`; there is no corresponding currency column in the 29-field `Business_Profile` schema.

**Proposal:**
- Keep `Pilot_Business_Config.Price_Currency_Unit` as the single canonical field for the configured currency unit used by the business's price interpretation/display rules.
- Correct its Data_Dictionary source owner to the business configuration owner/admin (exact owner label to be standardized), not an absent Business_Profile field.
- Do not add a second currency field to Business_Profile in this release. A future requirement for legal/registered currency facts must be separately modeled and distinguished from the configured price-display/computation unit.
- Validate the unit against a controlled currency-code standard selected by the owner; do not infer a currency from locale, address, symbol or example values.
- Preserve the exact unit code in data; display formatting is a separate presentation transformation.

This is a proposal to correct metadata ownership, not a live schema change.

## 4. Pilot_Business_Config.Status — finite lifecycle

**Observed evidence:** the Data_Dictionary description says the field represents active, suspended or expired configuration state; the example value is `ACTIVE`. The exact enum is not separately recorded.

**Proposed enum:**
- `ACTIVE`
- `SUSPENDED`
- `EXPIRED`

Rules:
- Only exact `ACTIVE` can be considered for activation, and only after the independent verification, uniqueness, source-binding, effective-time and permission gates pass.
- `SUSPENDED` and `EXPIRED` are non-operational.
- Any missing, blank, misspelled or unknown value fails closed. Do not normalize arbitrary tokens into ACTIVE.
- `Expires_At` is checked independently. An ACTIVE label never overrides an elapsed expiry instant.
- Status does not grant a source read/write, external-AI, Qdrant, message-template, sender-line or SMS permission.

Approval of this enum and its transitions is still required.

## 5. Verification fields — do not cast strings

**Observed gap:** `Business_Profile.Verified` and `Pilot_Business_Config.Source_Verified` are STRING in the current Data_Dictionary metadata. The tabs also contain `Verification_Status`, `Verified_By` / provenance fields, and verification timestamps.

**Proposal:**
- Do not cast current string values to Boolean or infer verification from a non-empty value.
- Prefer a next schema revision in which the derived flag is BOOLEAN (or remove the redundant flag and use the explicit status only).
- Keep `Verification_Status` as a separate finite state with explicit verifier, evidence reference and verification timestamp.
- Verification must be produced by a trusted verifier, not by a row author, workflow caller, LLM, or a status copied from another tab.
- A missing or stale verifier/evidence record is unverified and blocks the relevant projection.
- The precise verification enum, freshness/expiry policy and whether both Boolean flags remain in the schema are still OPEN.

Do not modify the current Data_Dictionary type until the next revision is approved.

## 6. Business_Policies_JSON — bounded v1 proposal

**Observed gap:** `Business_Policies_JSON` is marked ACTIVE as a JSON field, but its nested contract is not defined. The runtime/projection drafts expect policy controls, while `Response_Style_JSON` remains OPEN.

**Proposed boundary:** Business_Policies_JSON contains operational communication and lifecycle policy only. It is not a free-form configuration dump and does not grant channel, provider, data-source, external-AI or customer-record permissions.

### 6.1 Proposed v1 JSON shape

```json
{
  "schema_version": "1.0",
  "message_controls": {
    "message_drafting_enabled": false,
    "require_human_review": true,
    "semantic_review_enabled": false,
    "max_characters": null,
    "required_content": []
  },
  "scheduling": {
    "quiet_hours": {
      "enabled": false,
      "start_local": null,
      "end_local": null
    },
    "frequency_cap": {
      "enabled": false,
      "max_messages": null,
      "window_seconds": null
    }
  },
  "lifecycle_management": {
    "enabled": false,
    "max_actions_per_event": 0
  }
}
```

### 6.2 Field rules

- `schema_version` is mandatory and must match an explicitly supported schema.
- `message_drafting_enabled` defaults FALSE; it controls draft generation only, not delivery.
- `require_human_review` defaults TRUE. It must not be relaxed by a model or customer input.
- `semantic_review_enabled` is a feature/configuration flag only; it does not authorize external AI or third-party data transfer.
- `max_characters` must be null only when the applicable policy does not impose this cap; otherwise it must be a positive integer within provider/channel constraints. Exact maximum limits remain channel/template specific.
- `required_content` is a bounded list of policy requirements, not a free-form prompt or message template.
- If `quiet_hours.enabled=true`, both local start/end times and the approved `Pilot_Business_Config.Timezone` must be valid. Missing timezone blocks scheduling.
- If `frequency_cap.enabled=true`, `max_messages` and `window_seconds` must both be positive integers. A cap must never be interpreted as permission to send.
- If `lifecycle_management.enabled=false`, no lifecycle action is eligible. If true, the independent event/rule, consent, content, timing, provider and human-approval gates still apply.
- `max_actions_per_event=0` means zero automated actions; positive values require a separately approved range and rule contract.

### 6.3 Explicit exclusions

Do not put the following in Business_Policies_JSON v1:
- API keys, credentials, provider account IDs, source locators, workbook/tab IDs, n8n workflow IDs or credential IDs.
- `templates[]`; use the independently governed Message Template Registry.
- Provider sender-line eligibility, SMS.ir plan/line approval, report GET entitlement or sending permission; these require provider evidence and their own registries.
- Customer consent or contact permissions; resolve them from the contact-level permission authority.
- `Data_Sources_JSON` or source read/write authorization; logical source labels never grant resource access.
- `Prohibited_Claims_JSON`; this is a separate Business_Profile field with a distinct compliance owner/privacy class.
- Tone/style as an independent policy authority. Keep it out until `Response_Style_JSON` has its own approved schema and one-owner mapping.
- `followup_rules[]` until an explicit lifecycle rule source/schema and event relation contract are approved. Do not create a second competing rule authority.

This v1 JSON contract is a proposal. Existing ACTIVE status on the parent field does not approve the nested structure or any source/processor permission.

## 7. Current config versus version history

**Observed structure:** `Pilot_Business_Config.Business_ID` is declared PRIMARY_KEY and `Config_Version` is NON_UNIQUE. The current physical design therefore supports one current configuration row per Business_ID, not multiple historical versions side by side.

**Proposal:**
- Keep `Pilot_Business_Config` as the current-state snapshot: one authoritative current row per Business_ID.
- Keep `Config_Version` as the version of that current snapshot; changes must advance the version and compare against an expected prior version.
- Preserve prior versions in a separate append-only history/audit ledger with a unique key `(Business_ID, Config_Version)`, immutable serialized snapshot/fingerprint, recorded time, change reason, actor/approver reference and evidence reference.
- Do not store prior revisions as duplicate rows in the current tab and do not change the Business_ID primary key simply to make history fit.
- The physical location of the history ledger (separate protected Sheet tab versus approved PostgreSQL control-plane table) remains OPEN. Prefer the control-plane transaction/audit mechanism where atomic version checks and append-only guarantees can be proven; do not assume Google Sheets alone provides a transactional compare-and-swap.
- No automated current-row write may occur until the history append, version conflict check, rollback and read-back are designed and tested together. There must be no half-completed "history saved but current row not changed" or the reverse.

## 8. Cross-field validation contract

A candidate current configuration is not usable unless all of the following are true:
1. Trusted tenant/source binding resolves exactly one Business_ID.
2. Exactly one current configuration row exists and its Business_ID matches the trusted binding.
3. `Config_Version` is present and passes the approved version format; no stale writer can overwrite a newer version.
4. `Status` is exactly `ACTIVE`.
5. `Effective_At` is valid and not in the future; `Expires_At` is absent only where the approved policy allows it, otherwise it is valid and in the future.
6. `Timezone` is valid for any operation that uses local schedules.
7. `Price_Currency_Unit` is present and validates against the approved currency-code policy when price values are used.
8. Every included JSON field parses against its own versioned schema; unknown keys and wrong types fail.
9. Verification status, verifier identity, evidence reference and freshness pass the approved verifier contract.
10. Field-level source-read permission, target-write permission and external-AI permission remain separate. No successful config resolution implies permission for those operations.

## 9. Decisions still requiring owner approval

- Approve `Pilot_Business_Config.Timezone` as canonical and leave `Business_Profile.Timezone` unused/OPEN.
- Approve `Pilot_Business_Config.Price_Currency_Unit` as canonical and correct the Data_Dictionary source owner.
- Approve the three-value `Status` enum and its lifecycle transitions.
- Approve BOOLEAN vs status-only treatment of verification flags.
- Approve Business_Policies_JSON v1 nested schema and exclusions.
- Approve the append-only configuration-history model and its physical home/retention policy.
- Approve the controlled currency-code validation policy and timezone format.

## 10. Implementation posture

No schema, source row, Data_Dictionary, Crosswalk, registry or workflow was changed by this proposal. Do not seed example business values or synthetic test values into operational records.

After owner approval, the implementation sequence is:
1. Update the Data_Dictionary contract/version only.
2. Build/review the exact current-source field inventory and field-ownership mapping, all access flags initially false.
3. Define the version-history location and write/recovery transaction.
4. Complete isolated synthetic read/validation/rollback acceptance without provider calls.
5. Only then consider narrowly scoped source/registry permissions.

All Phase 4 workflows remain inactive; the four SMS.ir POST/GET nodes remain disabled; manual send authorization remains FALSE.


---

## 11. Phase 1 ownership reconciliation — 2026-11-17

This section supersedes the earlier premature recommendations in Sections 2, 3 and 9 for immediately assigning physical field ownership.

Source reconciliation: see `PHASE1_PHASE4_CONFIG_OWNERSHIP_RECONCILIATION_2026-11-17.md`.

### 11.1 Price_Currency_Unit

- Phase 1 establishes the logical owner as the **Business Profile / Behavior Configuration** data plane and explicitly retains `Business_Config_Master` as the starting source for that plane.
- `Price_Currency_Unit` is described in the Phase 1 contract as a response-style/policy setting “where explicitly defined”.
- `Pilot_Business_Config.Price_Currency_Unit` is a required, ACTIVE Data_Dictionary field and a physical header, but exact lineage from `Business_Config_Master` and source cutover to the Pilot tab are not proven.
- The current Data_Dictionary source label remains `Business Profile`; do not change it to `Pilot_Business_Config` until the owner defines whether Source_Of_Truth means logical owner or physical table and the legacy→target mapping/cutover is evidenced.
- Do not add a duplicate currency field to the `Business_Profile` physical tab, do not dual-write and do not infer the actual currency from the example `IRR`.

### 11.2 Timezone

- The reviewed Phase 1 deployment configuration contract does not define a Timezone field or assign its owner.
- `Business_Profile.Timezone`, `Pilot_Business_Config.Timezone` and `Pilot_Contacts.Timezone` are all OPEN in the live Data_Dictionary and have no defined source owner.
- Keep their scopes distinct: candidate business operating timezone in `Pilot_Business_Config`; candidate contact/recipient timezone in `Pilot_Contacts`; `Business_Profile.Timezone` remains OPEN/non-authoritative with no fallback.
- The business-local vs recipient-local scheduling rule must be explicitly approved before Phase 4 uses any Timezone field. Never use server timezone or infer a timezone from country/phone/locale.

### 11.3 Status field distinction

The Data_Dictionary row for `Pilot_Business_Config.Status` has its **field-definition** status set to ACTIVE. This does not approve its **runtime value enum**. The proposed `ACTIVE` / `SUSPENDED` / `EXPIRED` values remain candidates requiring owner approval; unknown/missing values fail closed and expiry is checked separately.


## 12. Additional Phase 1 reconciliation — Crosswalk and control-plane boundaries (2026-11-17)

See `PHASE1_PHASE4_CONFIG_OWNERSHIP_RECONCILIATION_2026-11-17.md`, Sections 8–11. This section supersedes any earlier assumption that all Pilot fields are migrated directly from `Business_Config_Master`.

### 12.1 Price_Currency_Unit and Timezone are not legacy-mapped

The inspected 20-row Crosswalk mapping for `Bale_CRM_Test.Business_Config_Master` contains no source column for `Price_Currency_Unit` or `Timezone`. Therefore:
- `Pilot_Business_Config.Price_Currency_Unit` is currently a required, ACTIVE, manually updated target field, but it has no verified legacy source mapping. Treat it as a new owner-supplied Business Behavior Configuration setting unless a separate source is evidenced. The Data_Dictionary Source_Of_Truth label remains unresolved; do not silently map it to a missing Business_Profile column.
- Timezone is absent from the reviewed Phase 1 contract and the inspected legacy Crosswalk. It is a new setting requiring a scoped owner decision, not a migrated legacy field.

### 12.2 Data_Sources_JSON is not an authorization registry

The Crosswalk row for legacy `data_sources` currently maps it to `Pilot_Business_Config.Data_Sources_JSON`, but its current transformation wording (“Authoritative external connection registry JSON”) conflicts with Phase 1. If retained, this field may contain only logical aliases for display/mapping. Exact workbooks, tabs, source principals, credential bindings, allowed fields and access grants belong in the separate Business Resource/Source Binding Registry. The target Data_Dictionary field is currently OPEN; no runtime use is authorized.

### 12.3 Config_Status versus Business lifecycle

The Crosswalk maps legacy `config_status` to `Pilot_Business_Config.Status` and defines legacy values as `active`, `draft`, `deprecated`. This conflicts with the current Data_Dictionary description of active/suspended/expired. The previous assumed migration enum `ACTIVE/SUSPENDED/EXPIRED` is withdrawn.

Candidate configuration-lifecycle values preserving legacy semantics are `ACTIVE`, `DRAFT`, `DEPRECATED`. Do not equate `DRAFT` with `SUSPENDED` or `DEPRECATED` with `EXPIRED`. Business-level lifecycle (including suspension/expiry) is a separate control-plane registry concern under the Phase 1 contract. The exact target enum, transitions and any migration mapping remain OPEN and require approval.

### 12.4 Business_ID is a control-plane reference, not Sheet authority

Phase 1 assigns canonical Business_ID and business lifecycle status to the PostgreSQL control-plane registry. Sheet `Business_ID` columns are reference/foreign-key values only. The Business Admin may initiate onboarding, but the trusted control plane allocates/verifies the canonical identity. Do not let a sheet row, caller body or LLM establish tenant identity. Reconcile the current Data_Dictionary source-owner label `Business Admin` and the GLOBAL vs BUSINESS_SCOPED scope descriptions before using either sheet value operationally.

No source rows, Data_Dictionary, Crosswalk, registry, workflow, permissions or runtime were changed by this addendum.


## 13. Pilot target field-lineage review — 2026-11-17

The complete 20-field target matrix is in `PHASE4_PILOT_BUSINESS_CONFIG_FIELD_LINEAGE_MATRIX_2026-11-17.md`.

Two further qualifications apply:
- Crosswalk Transformation_Rule describes legacy `config_status` using active/draft/deprecated, but no separate authoritative source enum schema was inspected. Those terms are candidate semantics only; the target enum and transition rules remain OPEN.
- Crosswalk maps legacy `config_updated_at` to `Updated_At`, but the target Data_Dictionary says `Updated_At` is generated by `System / Event Pipeline` using `SYSTEM_AUTO`. Do not directly overwrite the target timestamp with the legacy value; decide a provenance/history field or one-time import rule.

Crosswalk correspondence never overrides an OPEN target field definition. In particular, the target JSON fields Enabled_Domains_JSON, Domain_Configs_JSON, Data_Sources_JSON, Field_Mappings_JSON and Relation_Rules_JSON remain OPEN until their nested schema/validation contracts are approved.


## 14. Superseding JSON boundary review — 2026-11-17

The narrower seven-field JSON boundary proposal is now in `PHASE4_BUSINESS_CONFIG_JSON_CONTRACT_BOUNDARIES_DRAFT_2026-11-17.md`. It supersedes the earlier broad sample in Section 6.1 wherever they conflict.

In particular:
- `Business_Policies_JSON` v1 is limited to allowed contact windows and bounded frequency caps; it no longer includes draft-generation toggles, semantic review or lifecycle actions.
- `Response_Style_JSON` is the separate location for the legacy greeting/emoji/offer-help preferences, if their mapping is approved.
- `Enabled_Domains_JSON` is feature/domain configuration, not a source or workflow permission.
- `Data_Sources_JSON` is logical aliases only; actual source resource and authorization remains in the Phase 1 control-plane Source Binding / Resource Registry.
- `Domain_Configs_JSON`, `Field_Mappings_JSON` and `Relation_Rules_JSON` each require their own versioned schema; arbitrary code, SQL, prompts or executable expressions are excluded.
- Every nested schema remains a draft. Parent Data_Dictionary ACTIVE status for Business_Policies_JSON does not approve its nested schema; all other affected JSON target fields remain OPEN.


## 15. Superseding configuration revision/history design — 2026-11-17

See `PHASE4_BUSINESS_CONFIG_REVISION_LIFECYCLE_AND_HISTORY_DRAFT_2026-11-17.md`.

- `Business_ID` is the current table primary key, so `Pilot_Business_Config` holds one current row per business; it cannot store multiple revisions in duplicate rows.
- Separate business/deployment lifecycle (control-plane) from configuration revision lifecycle. The current `Status` description and legacy Crosswalk description conflict; no final enum is approved.
- Candidate revision states are proposed only for a separate immutable revision ledger. Do not put DRAFT/APPROVED states into the current single-row projection without a separate staging/revision model.
- Preferred design is a PostgreSQL control-plane transaction for immutable revision history + one current pointer, with Google Sheets as an admin staging/read-only projection. This is a design recommendation, not a choice of physical DB/schema or authorization to create tables.
- A two-write Google Sheets history+current update is not proven atomic. Do not rely on it for version compare-and-swap or concurrent updates.
- Preserve legacy `config_updated_at` as provenance/history; target `Updated_At` remains system-generated.
- Retention, ledger schema/location, exact states, Config_Version format, rollback and approval model remain open. No M005 duration is inferred.
