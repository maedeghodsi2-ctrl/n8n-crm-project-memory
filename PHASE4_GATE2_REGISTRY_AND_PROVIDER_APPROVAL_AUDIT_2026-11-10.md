> **SUPERSEDED CONTINUATION NOTICE — 2026-11-11:** This was the first-pass Gate 2 audit. The authoritative expanded audit and continuation evidence are now in [PHASE4_SMSIR_REGISTRY_SOURCE_CROSSWALK_AUDIT_2026-11-10.md](PHASE4_SMSIR_REGISTRY_SOURCE_CROSSWALK_AUDIT_2026-11-10.md), including executions 5025 (Resolver → Attempt), 5032 (Sandbox report hard lock), and 5034 (Poller → Receipt 10/10 regression), plus remaining live-readback caveats. Do not use this file's earlier "next action" as current status.

# Phase 4 — Gate 2 Registry, Source Permission and SMS.ir Approval Audit (2026-11-10)

## Result

**Gate 2 is BLOCKED for production registry population, but the technical contract is now mapped.** No real source rows were read, no operational registry rows were inserted, and no provider HTTP request was made during this audit.

## Live Google Sheets / metadata evidence

- Corrected metadata-only Business Source Readiness execution: **5021**, SUCCESS.
- Requested ranges were limited to:
  - `Business_Profile!A1:AC1` and `Business_Profile!A2:A1000` (headers and Business_ID values only)
  - `Pilot_Business_Config!A1:T1` and `Pilot_Business_Config!A2:A1000` (headers and Business_ID values only)
  - `Data_Dictionary` fields `Table_Name`, `Field_Name`, `Source_Of_Truth`, `Privacy_Class`, `Status`
- Read-only counts:
  - `Business_Profile`: 29 columns, **0 data rows**
  - `Pilot_Business_Config`: 20 columns, **0 data rows**
  - 49 Data Dictionary fields for these two tables: **15 ACTIVE / 34 OPEN**
- Metadata contract read: execution **5022**, SUCCESS; 276 Data Dictionary rows and 148 Schema_Crosswalk rows.
- Crosswalk permission counts: **110 OPEN / 38 MAPPED**, and **all 148 have Read_Allowed=False and Write_Allowed=False**.
- A row being `MAPPED` is not a read/write permission. No `Business_Config_Master`, `Business Profile` key/value rows or other source values were read.
- The runtime registry tables below have no corresponding Data Dictionary entries in the 276-row dictionary snapshot. The runtime table schemas are live n8n contracts, not currently documented as canonical Data Dictionary tables.

## Business_Config_Master field crosswalk (metadata only)

All 20 listed source mappings are currently blocked for reading and writing by the Crosswalk permission flags.

| Source field | Current canonical target | Mapping | Confidence / issue |
|---|---|---|---|
| `business_id` | `Pilot_Business_Config.Business_ID` | MAPPED | HIGH; tenant key |
| `business_name` | `Business_Profile.Public_Business_Name` | MAPPED | HIGH |
| `business_type` | `Business_Profile.Business_Category` | OPEN | LOW; commercial entity type is not industry category |
| `business_category` | `Business_Profile.Business_Category` | MAPPED | HIGH |
| `business_summary` | `Business_Profile.Business_Description` | MAPPED | HIGH |
| `business_areas` | `Business_Profile.Service_Area` | MAPPED | HIGH |
| `business_goals` | `Business_Profile.Notes` | OPEN | LOW; strategic goals are not general profile facts |
| `supported_domains` | `Pilot_Business_Config.Enabled_Domains_JSON` | MAPPED | HIGH; JSON array |
| `response_tone` | `Business_Profile.Brand_Tone` | MAPPED | HIGH; INTERNAL privacy class |
| `greeting_enabled` | `Pilot_Business_Config.Response_Style_JSON` | OPEN | LOW; JSON contract required |
| `emoji_enabled` | `Pilot_Business_Config.Response_Style_JSON` | OPEN | LOW; JSON contract required |
| `offer_help` | `Pilot_Business_Config.Response_Style_JSON` | OPEN | LOW; JSON contract required |
| `domain_configs` | `Pilot_Business_Config.Domain_Configs_JSON` | MAPPED | HIGH |
| `field_mappings` | `Pilot_Business_Config.Field_Mappings_JSON` | MAPPED | HIGH |
| `relation_rules` | `Pilot_Business_Config.Relation_Rules_JSON` | MAPPED | HIGH |
| `indexer_configs` | `Pilot_Business_Config.Domain_Configs_JSON` | OPEN | LOW; indexer config is not general domain config |
| `data_sources` | `Pilot_Business_Config.Data_Sources_JSON` | MAPPED | HIGH |
| `config_version` | `Pilot_Business_Config.Config_Version` | MAPPED | HIGH |
| `config_status` | `Pilot_Business_Config.Status` | MAPPED | HIGH |
| `config_updated_at` | `Pilot_Business_Config.Updated_At` | MAPPED | HIGH |

The remaining Business_Profile key/value source tab has `Key` / `Value` rows that require pivoting and remain OPEN. It is not an authorized substitute for the canonical Business_Profile tab.

## Live operational Registry state

All three current operational registries were read back from n8n and are empty:

| Registry | n8n table ID | Rows | Runtime purpose |
|---|---|---:|---|
| `Phase4_Business_Config_Registry` | `0nH231oWMq0blXVe` | **0** | Exactly one verified, effective business config per Business_ID |
| `Phase4_Outbound_Line_Registry` | `uByqzTGQxja9NmVl` | **0** | Sender/account/line eligibility, message/opt-out policy, plan and report approval |
| `Phase4_Message_Template_Registry` | `0zoXTkcnglyQoQNK` | **0** | Exact approved provider-template contract and variable schema |

### Business Config Registry runtime contract

The lifecycle resolver requires exactly one row by Business_ID. It fail-closes on duplicates, missing rows, disabled/unverified rows, missing provenance, invalid Config_JSON, or version mismatch.

The live due-worker dispatch normalizer additionally expects `Config_JSON.delivery_adapter` with:
- provider `sms.ir`, explicit SMS channel, enabled/verified state and `verification_status=verified`
- environment `sandbox` or `production`
- method `bulk` or `verify`
- a matching outbound line row and exact environment-specific credential name
- currently, for Verify, provider template ID, template verification flag and sender-identity reference

The source Data Dictionary does not currently define this nested `delivery_adapter` structure. The runtime schema and canonical source contract therefore need an explicit crosswalk/owner decision before a real config row is created.

### Outbound Line Registry runtime contract

The live sender and Poller validate, among other things:
- Business_ID, SMS.ir provider, environment, SMS channel, outbound purpose and exact Provider_Account_Reference / Provider_Line_Reference
- Enabled, Verified, verification status, effective and expiry times, source-system/source-record provenance
- Bulk_Eligible or Pattern_Eligible, provider plan approval/reference, provider approval/reference
- message-policy approval/reference, opt-out policy verification/reference
- for report polling: Report_Lookup_Approved/reference, Delivery_State_Map_Verified/reference, positive poll interval and rate limit

A number returned by a generic line-list endpoint must not be promoted to this registry as proof of service-line status, Bulk eligibility, Pattern approval, message-class permission or report access.

### Message Template Registry / Resolver contract

The resolver selects exactly one row by Business_ID, Message_Class, Trigger_Event_Type, Channel, Locale, Provider_Name and Provider_Environment. It also requires:
- Enabled=true, Verified=true, Verification_Status=verified
- Approval_Status=approved plus a non-empty Approval_Reference
- effective / non-expired dates and source provenance
- supported content mode and provider method
- valid JSON parameter schema and provider constraints
- provider template ID/version and sender-identity binding for approved provider templates
- sender-line reference, SMS opt-out policy reference and explicit `do_not_fallback`

## Runtime integration gap found

The 501-node lifecycle parent calls the SMS.ir Sender Adapter but does **not** call the Message Template Resolver. The standalone Template Resolver is referenced by its acceptance harness only.

For Verify/Pattern dispatch, the current due-worker code reads `provider_template_id`, `provider_template_verified` and sender-identity values from `Config_JSON.delivery_adapter`, while a separate Message Template Registry and Resolver already exist. This duplicates template authority and can allow the Config_JSON copy to drift from the approved template row.

Required engineering resolution before enabling Verify:
1. Build an inactive/no-I/O integration candidate that calls the existing Template Resolver with an exact business/event/channel/locale/provider key.
2. Pass only the resolver's verified `selected_template` into the Attempt builder.
3. Remove or ignore duplicated provider-template approval fields in Config_JSON; do not allow an unverified fallback.
4. Keep the existing sender static lock and both POST nodes disabled throughout the candidate tests.

Bulk dispatch does not require the provider-template resolver, but still requires a verified Bulk line, message policy, plan, recipient consent, and explicit operational config.

## Acceptance evidence already available — do not repeat

| Acceptance | Latest evidence | Result |
|---|---|---:|
| Message Template Resolver | `PH4-MESSAGE-TEMPLATE-RESOLVER-2026-11-10-02` | **5/5 PASS** |
| SMS.ir outbound sender contract | `PH4-SMSIR-OUTBOUND-SENDER-LOCKED-2026-11-10-02` | **10/10 PASS** |
| Parent Attempt no-send handoff | `PH4-SMSIR-PARENT-ATTEMPT-NO-SEND-2026-11-10-01` | **1/1 PASS** |
| Outbound line + consent static-lock gate | `PH4-SMSIR-OUTBOUND-REGISTRY-CONSENT-LOCK-2026-11-10-02` | **1/1 PASS** |
| SMS.ir delivery-state contract | `PH4-SMSIR-DELIVERY-REPORT-CONTRACT-2026-11-10-02` | **18/18 PASS** |
| Poller → Receipt Reconciler integration | `PH4-SMSIR-POLL-RECEIPT-INTEGRATION-2026-11-10-02` | **10/10 PASS** |

All listed tests were synthetic/contract tests. None called the Provider or sent a real SMS.

## Provider API research — preliminary, non-official source

A public community-maintained SMS.ir API guide explicitly says it is an independent, non-official extraction of the provider panel documentation; the official panel could not be fetched during this session. Treat the following as preliminary until cross-checked against the owner's SMS.ir panel or support response:

- `POST /v1/send/bulk` uses `lineNumber`, `messageText`, `mobiles[]` and optional `sendDateTime`. The guide warns that a dedicated line not activated as a service line may not reach recipients who have blocked advertising SMS.
- `POST /v1/send/verify` uses a pre-defined `templateId` and named parameters; the guide describes it for OTP, invoices and higher-priority templated messages via service lines.
- `GET /v1/send/{messageId}` returns the delivery snapshot, including Mobile and MessageText as well as DeliveryState / DeliveryDateTime. The Poller must continue to discard raw mobile/message fields and correlate only the exact persisted Attempt and Message_ID.
- The same guide describes Sandbox responses as simulated and says send reports are not retained in the Sandbox. If confirmed by the provider, Sandbox cannot prove the real per-message delivery-report endpoint; the final report test must be a separately approved, owner-controlled live message to the owner's own number.

Source: https://github.com/marsxx2/sms-ir-api/blob/main/docs/smsir-full.md (community-maintained; not official SMS.ir documentation).

## Safety snapshot

- Main lifecycle parent `4WbjLyw6AWo229Ym`: inactive.
- Outbound Sender `zYwfMU6WC4HgqDc2`: inactive; Sandbox and Production POST nodes disabled.
- Delivery Report Poller `2rlMlzo1YZHG0Swq`: inactive; Sandbox and Production GET nodes disabled.
- Provider Receipt Reconciler `H1yPYnB5CYSSmrNz`: inactive; one Execute Workflow Trigger; no Provider I/O.
- No registry rows added; no Google Sheet rows changed; no SMS.ir GET/POST invoked during this audit.

## Next action

**Build the isolated no-I/O Due Worker → Template Resolver → Attempt-contract integration candidate**, with synthetic registry fixtures only, to eliminate duplicated provider-template authority and prove exact key/identity/parameter binding. Keep the lifecycle parent unchanged until the candidate passes.

Separately blocked on owner/provider evidence:
1. Crosswalk Read_Allowed permission for the specific source fields needed by the selected Business Config.
2. Outbound line/service status and allowed message class/method for this account.
3. Plan and provider sender approval reference.
4. Message policy and opt-out policy approval references.
5. Delivery-report lookup authorization, rate limit/poll interval and provider delivery-state mapping confirmation.
