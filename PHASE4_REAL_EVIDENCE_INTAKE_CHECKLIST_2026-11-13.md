# Phase 4 — Real Evidence Intake Checklist (2026-11-13)

## Purpose and release posture

This is the controlled hand-off from completed synthetic workflow tests to real, source-authorized configuration. It is **not** an import instruction and does not authorize provider requests, SMS, report lookup, production testing, workflow activation or HTTP-node enablement.

The internal tests prove the covered no-send workflow contracts. They do not establish real business/provider authorization.

### Known baseline

- Operational rows at the last direct audit: Business Config Registry 0; Outbound Line Registry 0; Message Template Registry 0.
- The last Crosswalk audit found 148 rows and all 148 denied both reads and writes. `MAPPED` is not an authorization.
- `Business_Profile` and `Pilot_Business_Config` had headers but no business records in that audit.
- Policy-scope schema v1.1 passed synthetic provenance checks in execution 5089; cleanup 5097 returned zero rows across the seven affected tables.
- Main parent, Sender Adapter, Poller and cleanup workflow were last confirmed inactive; all four Sandbox/Production send/report HTTP nodes were last confirmed disabled. This document changes none of those settings.

## Gate 0 — Source authority and Crosswalk (first; hard blocker)

Do not copy Sheet data into an operational registry until all items below are satisfied.

- Identify the owner-approved canonical source row for the exact Business_ID.
- Add explicit current-source Crosswalk records for `Business_Profile` and `Pilot_Business_Config`.
- Add explicit projection mappings to `Phase4_Business_Config_Registry`, `Phase4_Outbound_Line_Registry` and `Phase4_Message_Template_Registry`.
- Obtain owner authorization for each required `Read_Allowed` and `Write_Allowed`. A legacy mapping, `Mapping_Status=MAPPED`, or Data_Dictionary `ACTIVE` status does not grant permission.
- Freeze source of truth, exact field-level purpose, transformations, approver and update procedure.
- Keep unresolved/OPEN fields OPEN; do not coerce similarly named fields or infer values.

Evidence package: owner approval for each mapping; source tab/record IDs; approved source/target field list; versioned schema and deterministic conversion rules; named owner and approval timestamp.

**Gate 0 remains blocked** while any required permission is false, absent or ambiguous.

## Gate 1 — Business Config Registry

Target: `Phase4_Business_Config_Registry` — ID `0nH231oWMq0blXVe`.

Required registry envelope:
- Exactly one row for the exact `Business_ID`.
- `Enabled=true`, `Verified=true`, `Verification_Status=verified`.
- Non-empty `Config_Version`, `Source_System`, `Source_Record_ID`.
- `Config_JSON` parses as one object and has `enabled=true`.
- `Config_JSON.config_version` exactly matches registry `Config_Version`.
- Valid `Effective_At` / `Expires_At`; current and not expired.

The current runtime consumes these configuration concepts:
- `enabled`, `config_version`, `locale`, `timezone`;
- `message_drafting_enabled`, `require_human_review`, `semantic_review_enabled`;
- `message_policy` (tone, maximum characters, required content, prohibited claims/phrases);
- `templates[]`, `followup_rules[]`, `max_actions_per_event`;
- `quiet_hours`, `frequency_cap`, `limits`, `lifecycle_management`.

This is a runtime-key inventory, not a claim that every nested production field schema is already owner-approved. Freeze requiredness, types/defaults, timezone format, scheduling semantics, quiet hours, frequency caps and versioning before import. Do not copy synthetic test JSON to the operational registry.

Source evidence: owner-approved Business_Profile and Pilot_Business_Config records; approved locale/timezone and business hours; explicit lifecycle purposes, timings, caps and quiet-hour policy; immutable source IDs; verifier and verification time. Do not project confidential/internal fields into external retrieval without separate field permission.

## Gate 2 — SMS.ir Outbound Line Registry

Target: `Phase4_Outbound_Line_Registry` — ID `uByqzTGQxja9NmVl`.

### Identity and method eligibility

Evidence must establish:
- `Business_ID`, `Provider_Name=sms.ir`, exact `Provider_Environment`, `Provider_Account_Reference`;
- `Channel=sms`, `Line_Purpose=outbound_sms`, `Provider_Line_Reference`;
- actual line number/reference and current line status;
- `Enabled`, `Verified`, `Verification_Status`, effective/expiry;
- either bulk: `Bulk_Eligible` plus exact `Provider_Line_Number`; or Verify/pattern: `Pattern_Eligible` plus verified sender identity matching the line reference;
- `Source_System` and `Source_Record_ID` pointing to the actual verified source record.

Sandbox and Production are distinct environments; never project one environment's evidence as the other.

### Commercial and policy evidence

Obtain actual evidence for:
- `Provider_Plan_Approved` / `Plan_Reference`;
- `Provider_Approval_Reference`;
- `Message_Policy_Approved` / `Message_Policy_Approval_Reference`;
- `Optout_Policy_Verified` / `Optout_Policy_Reference`;
- `Report_Lookup_Approved` / `Report_Approval_Reference`;
- `Delivery_State_Map_Verified` / `Delivery_State_Map_Reference`;
- `Report_Poll_Interval_Seconds` and `Report_Rate_Limit_Per_Minute`, only after account-specific limits are confirmed.

An account line inventory proves line presence only. It does not prove plan, service-line eligibility, permitted message scope, opt-out approval or report entitlement.

### Required Message_Policy_Scope_JSON v1.1 contract

The object must be backed by a real approval and exact evidence record:
- `schema_version="1.1"`, `approval_status="approved"`;
- `approval_reference` exactly equals `Message_Policy_Approval_Reference`;
- exact `business_id`, `provider_name="sms.ir"`, `provider_environment`;
- `provider_line_reference` exactly equals the selected row's `Provider_Line_Reference`;
- `evidence_source_system` and `evidence_source_record_id` exactly equal that row's `Source_System` and `Source_Record_ID`;
- `evidence_verified=true`, `evidence_verification_status="verified"`, non-empty `evidence_document_reference`, non-empty `evidence_verified_by`;
- valid non-future `evidence_verified_at` and `approved_at`; if `expires_at` is supplied it must be valid and future;
- non-empty `approved_audience` and `approved_content_purpose`;
- `approved_message_classes[]`, `approved_trigger_event_types[]`, `approved_channels[]` listing only explicitly approved values.

Every Queue item's `Provider_Message_Class`, `Event_Type` and `Channel` must match its allow-lists. Generic phrases such as “notifications” or “customer updates” do not substitute for an explicit audience and purpose. The v1.1 check proves metadata/provenance consistency, not cryptographic document authenticity. A human must inspect the original source evidence and confirm its real scope.

Provider evidence package: authenticated panel evidence for account/environment, API-key type label (never the secret), actual line reference/number and status; plan/Verify entitlement; actual service-line/operator approval and line-class terms if required; exact permitted audience and message purposes/classes; opt-out/suppression process; account-level Production report permission and poll constraints.

SMS.ir's published service-line requirements differ by line class and operator. Do not generalize one operator's document list, guarantee, eligibility or timeline to another line.

## Gate 3 — Message Template Registry

Target: `Phase4_Message_Template_Registry` — ID `0zoXTkcnglyQoQNK`.

Require one exact row per approved message variant across:
`Business_ID`, `Message_Class`, `Trigger_Event_Type`, `Channel`, `Locale`, `Provider_Name`, `Provider_Environment`.

The Resolver contract also requires:
- exactly one match; no duplicate/ambiguous exact keys;
- `Enabled=true`, `Verified=true`, `Verification_Status=verified`;
- `Approval_Status=approved`, non-empty `Approval_Reference`;
- `Message_Template_Key`, `Config_Version`, `Source_System`, `Source_Record_ID`;
- valid effective/expiry timestamps;
- supported `Content_Mode` and `Provider_Method`;
- valid `Parameter_Schema_JSON` with unique names and required values; valid `Provider_Constraints_JSON`;
- for approved provider templates: positive numeric `Provider_Template_ID`, actual provider template/version and sender-identity binding;
- exact sender line reference where required;
- SMS opt-out reference and `Fallback_Policy=do_not_fallback`.

Keep business catalogue `Template_ID` distinct from provider numeric `Provider_Template_ID`. Get the actual provider ID and version from the authenticated panel. Parameter names must exactly match the panel pattern keys without surrounding `#`.

### Plan entitlement ambiguity

The public pricing page lists the Basic/free tier with one API key and two Fast Send templates; the REST status table includes code 119 saying an upgrade is needed for personalized templates. These official statements are not fully harmonized. Verify exact account entitlement in the authenticated panel before assuming custom Verify template access or buying an upgrade.

## Gate 4 — Contact Permission and inbound opt-out

- Permission must be explicit, current, valid for the exact business/channel and traceable to a consent/source record.
- Unknown, missing, pending, expired, revoked or ambiguous permission fails closed.
- Re-read permission immediately before any future send.
- Finalized inbound keywords remain **«شروع» = opt-in/join** and **«توقف» = opt-out/stop**. Do not revert to previous test words.
- «توقف» suppresses eligible future messages before queue/dispatch. A later «شروع» is a new consent event and must not erase prior history.
- Verify suppression-list behavior and reconciliation from opt-out events to current contact permission.

## Gate 5 — Delivery report contract

Official SMS.ir REST documentation confirms `GET /v1/send/{messageId}`, integer MessageId and nullable `DeliveryState` / `DeliveryDateTime`. Its official state table maps:
- 1 delivered to handset;
- 2 not delivered to handset;
- 3 processing at telecom;
- 4 not reached telecom;
- 5 reached telecom;
- 6 error;
- 7 blacklist.

Phase 4 mapping: 1=delivered; 3/5=pending; 2/4/6/7=failed; null, 8 and unlisted values=unknown/fail-closed. Do not retain raw Mobile or MessageText.

The official Sandbox section says responses are simulated and sending reports are not stored. Sandbox report polling is not a viable acceptance test and remains locked. It does not prove Production report access.

Still obtain account-specific Production GET entitlement, retention/availability, expected report latency, polling interval and per-minute rate. The official Verify contract says POST; the Sandbox example labels its method GET despite including a JSON body, so keep POST canonical.

## Gate 6 — Controlled release authorization

Only after Gates 0–5 have evidence and registry readbacks:
1. Reconcile exact IDs and confirm one unique eligible row for each required key.
2. Run only necessary non-sending validation; do not repeat synthetic tests already passed unless a changed graph/schema creates a new hypothesis.
3. Show the owner the exact planned Production request, destination, template, body/parameters and data exposure.
4. Obtain explicit owner approval for the exact Production test using only the owner's own number.
5. Only then consider one controlled send/report test. This does not authorize broader rollout.
6. Keep all workflows inactive and provider POST/GET nodes disabled until explicit release authorization.

## Evidence that can be shared safely

Redacted exports/screenshots or document references: approved Business_Profile and Pilot_Business_Config rows; Crosswalk owner/permission decisions; plan/entitlement and sender-line detail; service-line/operator approval and message-purpose scope; Fast Send pattern page showing ID/text/parameter names; opt-out and Production report permission/limits.

Never share API keys, passwords, auth cookies, private tokens or unredacted customer phone lists in chat/GitHub. Redact personal IDs, phone numbers and unrelated business secrets.

## Fastest safe execution order

1. Clear Gate 0 (Crosswalk/source authority).
2. Freeze schema and populate Business Config from an authorized business source.
3. Verify SMS.ir account, plan, actual line and exact service/message scope; then prepare Outbound Line Registry v1.1.
4. Verify actual Fast Send template entitlement, capture provider templates, then populate exact Message Template Registry rows.
5. Verify active contact consent and «شروع»/«توقف» handling.
6. Confirm Production report access/rate limits and obtain explicit owner authorization for one final controlled test.

No placeholder or synthetic-looking operational rows should be added to make the system appear complete. A missing evidence field remains a legitimate fail-closed blocker.

## References

- SMS.ir REST API: https://sms.ir/rest-api/
- SMS.ir pricing: https://sms.ir/pricing/
- SMS.ir service-line requirements: https://sms.ir/خدماتی-سازی-خطوط/
- Integrated Due Worker acceptance: https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/blob/main/PHASE4_DUE_WORKER_INTEGRATED_ACCEPTANCE_2026-11-11.md
- Source/registry crosswalk audit: https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/blob/main/PHASE4_SMSIR_REGISTRY_SOURCE_CROSSWALK_AUDIT_2026-11-10.md

## Current release posture

Internal synthetic workflow checks are complete for covered contracts; real evidence intake is not. Keep the three operational registries empty until source authority and business/provider evidence exist. Keep workflows inactive, all four SMS.ir POST/GET nodes disabled, the Poller caller allow-list restricted to the Sender Adapter, and static manual-send authorization false.


## Live read-only lock and registry check — 2026-11-13

A fresh n8n read-only inspection on 2026-11-13 confirmed:

- Main parent `4WbjLyw6AWo229Ym`: inactive.
- Sender Adapter `zYwfMU6WC4HgqDc2`: inactive.
- Delivery Report Poller `2rlMlzo1YZHG0Swq`: inactive.
- Synthetic cleanup `ck8X79cZQWV8FbLp`: inactive.
- Sender Sandbox POST and Production POST HTTP nodes: both disabled.
- Poller Sandbox GET and Production GET HTTP nodes: both disabled.
- Poller `callerPolicy=workflowsFromAList`; `callerIds` contains only Sender Adapter `zYwfMU6WC4HgqDc2`.
- Main parent's live code still contains `manual_send_authorized=false`.
- Direct table reads returned 0 rows in Business Config Registry, Outbound Line Registry and Message Template Registry.

This was read-only. No workflow was executed or activated, no HTTP node was enabled, no table row was inserted/updated/deleted, and no SMS.ir API request was sent.


## 2026-11-13 — Gate 0 static workbook forensic findings (live refresh unavailable)

The stored Library workbook `Phase4_Metadata_Import(2).xlsx` (modified 2026-11-08 07:24 UTC) was inspected read-only. Its sheets contain 148 Crosswalk data rows and 276 Data_Dictionary rows. This is a stored snapshot, not a live Sheet refresh. The metadata-summary workflow failed at the first Google Sheets read on executions 5098 and 5099, and the separate Business Knowledge Source Audit failed at `Read Business_Profile Only` on execution 5100; all three returned the same DNS error. No Sheet data was changed.

### Crosswalk facts from the stored snapshot

- All 148 rows have `Read_Allowed=false` and `Write_Allowed=false`: 110 `OPEN/LOW`, 38 `MAPPED` (36 HIGH, 2 MEDIUM).
- Source tabs: `CRM_Final` 49, `Customer_State` 58, `product` 8, `Services` 11, `Business_Config_Master` 20, `Business Profile` 2.
- Zero rows have source tab exactly `Business_Profile` or `Pilot_Business_Config`; zero rows target a `Phase4_*_Registry`.
- `Business_Config_Master` has 20 fields: 14 MAPPED/HIGH and 6 OPEN/LOW. The two `Business Profile` rows (`Key`, `Value`) remain OPEN because they require a deliberate pivot.
- Seven of those 14 MAPPED Business_Config_Master fields target OPEN Data_Dictionary fields: `Business_Description`, `Service_Area`, `Enabled_Domains_JSON`, `Domain_Configs_JSON`, `Field_Mappings_JSON`, `Relation_Rules_JSON`, `Data_Sources_JSON`.
- `response_tone` maps to INTERNAL `Brand_Tone`; it is not an external-AI allowlist. `business_type`, `business_goals`, the greeting/emoji/offer flags and `indexer_configs` remain OPEN for distinct schema reasons.

### Data_Dictionary facts

- 49 business fields: Business_Profile 7 ACTIVE / 22 OPEN; Pilot_Business_Config 8 ACTIVE / 12 OPEN.
- Business_Profile privacy: 2 PUBLIC, 25 INTERNAL, 2 CONFIDENTIAL. Pilot_Business_Config: all 20 INTERNAL.
- ACTIVE means a field contract exists; it does not grant read/write access or external retrieval permission.
- Only Public_Business_Name and Business_Category are PUBLIC in Business_Profile. Legal_Business_Name and Prohibited_Claims_JSON are CONFIDENTIAL.

### Required owner decision — minimum Gate 0 scope

Do not bulk-enable legacy rows. The owner must decide the canonical source for Business_ID, current business profile and Pilot config; approve exact field-level read/write permissions separately; resolve the seven OPEN destination contracts; approve privacy/use purposes; and approve a separate deterministic projection into the three Phase 4 operational registries. The old Crosswalk currently contains no such Registry projection.

The last direct live audit found zero Business_ID rows in Business_Profile and Pilot_Business_Config, while the latest direct reads still show 0 operational rows in each of the three Phase 4 registries. The live metadata summary could not be refreshed due to Google Sheets DNS failure, so re-read the live sheet before any eventual mutation.

No workbook, Sheet, Crosswalk permission, Registry row, workflow activation or Provider I/O was changed in this review.


## Recommended Gate 0 decision path (proposal only; no live change)

**Recommended default:** use the named canonical tabs `Business_Profile` and `Pilot_Business_Config` as the authoritative business profile/config sources once the owner confirms this choice. Do not use legacy `Business_Config_Master` as a production source only because its old rows say MAPPED.

Create a new 49-field Crosswalk slice matching the 29 + 20 current canonical headers, initially all `OPEN` with `Read_Allowed=false` and `Write_Allowed=false`. This is schema documentation only; it grants no permission. Then:
- approve exact field-level read and write separately;
- approve purpose and privacy separately (only two Business_Profile fields are PUBLIC; the rest are INTERNAL/CONFIDENTIAL);
- resolve Data_Dictionary contracts before mapping any OPEN target;
- define the three separate projections to Business Config, Outbound Line and Message Template Registries.

Keep the legacy 14 MAPPED / 6 OPEN Business_Config_Master rows disabled unless the owner explicitly reconfirms the legacy tab as canonical. The 7 MAPPED source fields whose Data_Dictionary targets remain OPEN stay blocked regardless.

**Single owner decision needed to proceed:** confirm whether the official source of truth should be the two canonical tabs `Business_Profile` + `Pilot_Business_Config` (recommended), or whether `Business_Config_Master` is still authoritative. No live Sheet or Registry changes will be made before this is decided and permission scope is approved.


## 2026-11-13 — Business source authority decision resolved by owner direction

The owner directed the source choice to follow Phase 1 and to apply one common rule set to both tabs. The design decision is therefore:

- `Business_Profile` is canonical for descriptive/profile facts.
- `Pilot_Business_Config` is canonical for structured operational configuration and its lifecycle/version fields.
- Both use the same tenant-bound, deny-by-default, field-level governance: exact Business_ID/source binding; separate read/write permissions; separate purpose/consumer approval; Data_Dictionary/privacy checks; exact headers/types; provenance; explicit transformations; version/conflict handling; and fail-closed behavior.
- Business_ID comes from the trusted source/tenant binding, not either tab or an LLM/body value. Both tabs must agree with the binding.
- There must be exactly one active Pilot_Business_Config per Business_ID. Ambiguous profile duplicates are rejected, never resolved by first-match.
- Any exact duplicate field has one canonical owner only; the other tab may be a read-only projection. No implicit bidirectional sync and no dual writers.
- Legacy Business_Config_Master remains migration/history only, with all legacy Crosswalk permissions denied.
- A new 49-field Crosswalk slice will be prepared from the exact live headers, all OPEN/read=false/write=false initially. Data_Dictionary ACTIVE does not grant access. External-AI permission remains separate.
- The Business Config, Outbound Line and Message Template Registry projections remain three distinct explicit contracts.

This resolves the earlier owner-choice question for the design. It does **not** enable source permissions or authorize writes. Live Google Sheets re-read remains blocked by DNS errors; retry only after connectivity recovers. No sheet, Crosswalk, registry, workflow or provider state was changed.

Full governance contract: [PHASE4_BUSINESS_SOURCE_GOVERNANCE_CONTRACT_V1_2026-11-13.md](PHASE4_BUSINESS_SOURCE_GOVERNANCE_CONTRACT_V1_2026-11-13.md).


## Addendum — Phase 1 authority alignment correction (2026-11-13)

- Phase 1 spec 109/111 treats Business_Config_Master as the logical configuration-source candidate; Business_Profile Key/Value authority was unresolved. Spec 115's 10-key parity finding was limited to the supplied comparison and treated Business_Profile as a read-only legacy projection. It does not prove a 29-field live profile source.
- Phase 4 keeps identical governance rules for Business_Profile and Pilot_Business_Config, but distinct intended roles. Pilot_Business_Config is the normalized successor target for the Phase 1 config concept; it is not yet a verified live source. No parallel BCM/Pilot source, dual writer or automatic fallback.
- 49 fields (29 + 20) are staged from the 2026-11-08 Data_Dictionary snapshot only. Do not import them into the live Crosswalk until exact live headers, workbook/tab binding and physical column positions are freshly read.
- All 49 candidate fields remain OPEN; Read=false; Write=false; External-AI=false. Data_Dictionary ACTIVE is not permission.
- Read-only n8n schema check found Business Config Registry timestamp columns are string-typed while Data_Dictionary defines TIMESTAMP; explicit RFC3339 serialization is required. Business Config, Outbound Line and Message Template registries each currently have 0 rows.
- Current live Google Sheet source row counts remain UNKNOWN because DNS blocked reads. No Sheet, Crosswalk, Registry, workflow or provider state was mutated.
- Corrected contract: [PHASE4_BUSINESS_SOURCE_GOVERNANCE_CONTRACT_V1_1_2026-11-13.md](PHASE4_BUSINESS_SOURCE_GOVERNANCE_CONTRACT_V1_1_2026-11-13.md). Field matrix: [PHASE4_BUSINESS_FIELD_AUTHORITY_MATRIX_DRAFT_2026-11-13.md](PHASE4_BUSINESS_FIELD_AUTHORITY_MATRIX_DRAFT_2026-11-13.md).


## Addendum — Business Config Registry projection map (2026-11-13)

- Read-only live schema: 11 columns (Business_ID, Config_Version, Config_JSON, Enabled, Verified, Source_System, Source_Record_ID, Effective_At, Expires_At, Updated_At, Verification_Status).
- The 3 timestamp fields are n8n string columns although Data_Dictionary defines TIMESTAMP; RFC3339 serialization/parser contract and read-back proof are mandatory.
- Config_JSON must be a fixed allowlisted projection with field-level approvals; never dump the source row, include credentials, or parse arbitrary JSON-looking text.
- Enabled and Verified are derived under separate deterministic gates; do not cast Status or Source_Verified directly.
- The Business Config Registry currently has 0 rows. No projection or write was executed.
- Detailed draft: [PHASE4_BUSINESS_CONFIG_REGISTRY_PROJECTION_MAP_DRAFT_2026-11-13.md](PHASE4_BUSINESS_CONFIG_REGISTRY_PROJECTION_MAP_DRAFT_2026-11-13.md).


## Live read-only source-audit retry — 2026-11-14 (execution 5101)

- Workflow: Phase 4 — Business Knowledge Source Audit (Read Only), ID QH3UpAIMnbA5EB6m.
- Trigger: manual; intended range reads only for Business_Profile, Pilot_Business_Config and Data_Dictionary; no Qdrant writes.
- Result: ERROR at first Google Sheets node, Read Business_Profile Only. n8n reported credential-invalid and: "The credential Google Sheets account needs to be reconnected." This explicitly indicates OAuth access could not be refreshed because access may have been revoked, refresh token expired, or account password/permissions changed.
- Workflow did not reach Pilot_Business_Config or Data_Dictionary. No source values or rows were written; no Registry or Qdrant operation was reached.
- Current gate: reconnect the existing Google Sheets account credential in n8n, then rerun one read-only source/metadata audit. Do not treat this failure as a new DNS result and do not keep retrying the stale credential.
- Separate acceptance evidence remains PASS: PH4-SMSIR-DELIVERY-REPORT-CONTRACT-2026-11-10-02, 18/18, no Provider call or real SMS; do not rerun it.


## 2026-11-14 — Current live checks

- Workflow states verified: main Phase4 parent, sender adapter, delivery report poller and cleanup are all inactive. Sender Sandbox/Production POST and Poller Sandbox/Production GET nodes are disabled.
- Operational tables read by exact ID returned count 0: Business Config Registry, Outbound Line Registry, Message Template Registry, Contact Permissions, Followup Action Queue, Message Attempts, Delivery Receipts and Manual Recovery Queue.
- Acceptance/evidence Data Table reads failed twice with MCP UNAVAILABLE / Connection failed (one retry after wait). No data mutation occurred. Treat contents of those evidence tables as unverified in this pass.
- Existing SMS.ir report contract acceptance Test_Run_ID PH4-SMSIR-DELIVERY-REPORT-CONTRACT-2026-11-10-02 was independently read earlier and is PASS 18/18; it remains closed and should not be repeated.
- Separate blocker: execution 5101 of Business Knowledge Source Audit failed on Google Sheets OAuth credential-invalid before reading the first source sheet.
- Next: wait for n8n MCP connectivity recovery and reconnect Google Sheets account OAuth; then perform one read-only metadata/source audit. No provider call, real send, activation or registry write.


## Live Gate 0 re-audit after Google Sheets recovery — 2026-11-14

Connectivity is restored. The existing Google Sheets account credential successfully completed these read-only executions:

- QH3UpAIMnbA5EB6m execution 5102 — Business_Profile and Pilot_Business_Config source audit: both tabs returned 0 business data rows; Data_Dictionary read succeeded; no customer tabs, Sheet writes or Qdrant writes.
- uplBvYZyrXXwZJsw execution 5104 — live metadata summary: Data_Dictionary 276 rows; Schema_Crosswalk 148 rows.

Live field contract:
- Business_Profile: 29 fields; 7 ACTIVE, 22 OPEN; privacy 2 PUBLIC, 25 INTERNAL, 2 CONFIDENTIAL.
- Pilot_Business_Config: 20 fields; 8 ACTIVE, 12 OPEN; all 20 INTERNAL.
- Crosswalk: 110 OPEN and 38 MAPPED, but every one of 148 rows has Read_Allowed=false and Write_Allowed=false. MAPPED is not a grant. Data_Dictionary ACTIVE is not a grant. No external-AI permission is inferred.

Gate 0 remains blocked for substantive reasons, not connectivity: there are no business rows in either canonical source tab and there is no field-level source permission. Keep both domains deny-by-default; do not bulk-enable old Crosswalk rows or import synthetic content. Obtain/confirm real source rows and exact field-level read/write/purpose approvals, then construct the 49-field Crosswalk slice from the exact live headers, initially OPEN/read=false/write=false. The agreed source split remains Business_Profile for profile facts and Pilot_Business_Config for structured configuration; no legacy fallback or dual writer.

A secondary existing batch-read workflow disables manual execution persistence (saveManualExecutions=false), so its unpersisted execution 5103 is not used as evidence and was not retried. No workflow settings were changed.

No Sheet/Crosswalk/Registry writes, Qdrant writes, Provider API calls, SMS, activation, publish or runtime/database changes occurred. Preserve the previous all-disabled Provider and workflow release gates.

## Persisted acceptance evidence reconciliation — 2026-11-14

Read-only inspection of existing evidence tables confirmed these synthetic suites already pass; do not rerun without a specific graph/schema change:
- Outbound sender: 10/10.
- Message template resolver: latest pass; the earlier 5/5 suite also passed.
- Delivery report normalizer: 18/18; all states covered, code 1 alone means delivered, PII excluded.
- Delivery report poll integration: 10/10; hard-lock run 5042: 1/1.
- Inbound command: 25/25; inbound processor: latest 8/8; inbound sender resolver: latest 15/15.
- Inbound line routing: 5/5; receive-ID precision: 4/4; receipt dedup conflict: pass.
- PostgreSQL claim/lease, atomic idempotency, inbox ledger setup/final audit and cleanup all have persisted success evidence. Latest cleanup verified clean with zero remaining rows; raw message/phone columns are absent.

Additional interpretation:
- The initial PostgreSQL schema probe found the target schema absent at 12:15Z on 2026-11-09. The later ledger setup passed at 19:31Z and final audit passed on 2026-11-10; the earlier observation predates setup and is not a live blocker.
- Production SMS.ir diagnostic records show endpoint access (HTTP 200/API status 1) and no recent records. Owner inbound live probe found 0 records and did not recognize/match the owner's number; raw message and phone were not stored. This is not evidence of outbound send entitlement, service-line approval, personalized template entitlement or report-GET authorization.
- Inbound Line Registry and Inbound Invitation Registry are empty. No live inbound opt-in/STOP event is present in the evidence tables.
- Production report GET entitlement, report retention/latency and rate/poll limits remain unverified. Poller remains locked.

No test workflow was rerun during this review. Preserve all provider POST/GET nodes disabled and all workflows inactive. Proceed only through the Gate 0–6 evidence sequence in NEXT_ACTION.md.

## External AI permission gap confirmed from live metadata schema — 2026-11-14

- Data_Dictionary has no explicit External_AI_Allowed field (17 columns total). Schema_Crosswalk has Read_Allowed and Write_Allowed but no dedicated external-model/purpose approval field (16 columns total). Consumer and Notes are not a permission grant.
- Treat source read, source write and external-model processing as three separate permissions. PUBLIC / ACTIVE / MAPPED never means external LLM or embedding is allowed.
- Before Qdrant indexing, retrieval, or external LLM/embedding, require a separately governed exact field allowlist and purpose/recipient/processor approval including tenant, provider/destination, retention/region, effective/expiry, approver and evidence reference.
- Apply the exact same policy envelope to Business_Profile and Pilot_Business_Config; preserve their distinct field ownership and no-dual-writer rule.
- Do not populate Source_Header_Exact, Source_Column_Index or Source_Column_Letter from assumed names. The existing batch-read execution 5103 is not persisted; require independently retrievable header evidence before mapping the 49 fields.

## Minimum required source data for first business record — 2026-11-14

A minimum valid row needs seven required values across the two canonical tabs:
- Business_Profile: Business_ID, Public_Business_Name, Business_Category.
- Pilot_Business_Config: same Business_ID, Config_Version, Status, Price_Currency_Unit.

Business_ID is the trusted tenant-bound identity and must be identical in both records. Pilot_Business_Config has a business-scoped primary key and exactly one active config per Business_ID. Status is described as active/suspended/expired but allowed enum values are not specified; do not guess. Optional/confidential fields are not needed in the first row. These values do not grant source read/write or external-AI use.