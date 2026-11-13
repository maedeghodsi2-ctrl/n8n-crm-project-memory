# Phase 4 — Business / SMS.ir Registry Source Crosswalk Audit (2026-11-10)

## Result

**Gate 2 is blocked on source authority and field-level authorization.** The runtime registry tables exist and their consumers are implemented, but they contain no operational rows. The current canonical source tabs also contain no Business records, and the existing Schema_Crosswalk grants no reads or writes.

No n8n workflow, Google Sheet, operational registry, Qdrant collection, SMS.ir endpoint, or sender state was changed during this audit. The only n8n executions were read-only metadata inspection:

- Business-source metadata-only read: execution `5021`.
- Data Dictionary + Schema_Crosswalk read-only inspection: execution `5022`.

All workflows referenced below remain inactive. The sender POST nodes and poller GET nodes remain disabled.

## 1. Live source and registry inventory

### Canonical Google Sheet tabs

Spreadsheet: `1yP0RIszbpC1poyGEsdLu-POoGC3Hw4wesEA_W0Ej4PY`

| Tab | Header fields | Current Business_ID rows | Finding |
|---|---:|---:|---|
| `Business_Profile` | 29 | 0 | Header exists; no business record |
| `Pilot_Business_Config` | 20 | 0 | Header exists; no config record |

Execution 5021 used a narrowed read-only batchGet containing only the two tabs' header rows and Business_ID columns, plus metadata columns from Data_Dictionary. It did not request customer, contact, event, purchase, transaction, endpoint or long-text tabs. The helper workflow's manual/success/error execution retention is disabled.

### Operational registry tables

| Registry | n8n Data Table ID | Current rows | Status |
|---|---|---:|---|
| `Phase4_Business_Config_Registry` | `0nH231oWMq0blXVe` | 0 | Schema exists; no operational business config |
| `Phase4_Outbound_Line_Registry` | `uByqzTGQxja9NmVl` | 0 | Schema exists; no approved sender line |
| `Phase4_Message_Template_Registry` | `0zoXTkcnglyQoQNK` | 0 | Schema exists; no approved template |

The counts above were read directly from the tables, not inferred from workflow code or an earlier report.

**Do not confuse the separate `Business_Config` test-pack tab with `Pilot_Business_Config`.** Execution `5020` observed two explicitly synthetic rows there (`BIZ-TEST-01` and `BIZ-TEST-02`; `BIZ-TEST-03` was intentionally absent). They are fixture data, not owner-approved business records and must never be projected into operational registries.

## 2. Data Dictionary findings

The read-only metadata audit returned 276 Data_Dictionary rows and 148 Schema_Crosswalk rows.

For the two current Business source tabs, 49 Data_Dictionary fields are defined:

| Table | Fields | ACTIVE | OPEN |
|---|---:|---:|---:|
| `Business_Profile` | 29 | 7 | 22 |
| `Pilot_Business_Config` | 20 | 8 | 12 |
| **Total** | **49** | **15** | **34** |

Important active Business_Profile fields:

- `Business_ID` — source of truth: Business Admin; INTERNAL.
- `Public_Business_Name` — Business Profile; PUBLIC.
- `Legal_Business_Name` — Business Profile; CONFIDENTIAL.
- `Business_Category` — Business Profile; PUBLIC.
- `Brand_Tone` — Business Profile; INTERNAL.
- `Approved_Facts_JSON` — Business Profile; INTERNAL.
- `Prohibited_Claims_JSON` — Compliance Officer; CONFIDENTIAL.

Important active Pilot_Business_Config fields:

- `Business_ID` — Business Admin.
- `Config_Version` and `Status` — Config Engine.
- `Price_Currency_Unit` — Business Profile.
- `Business_Policies_JSON` — Policy Admin.
- `Effective_At`, `Expires_At`, `Updated_At` — System / Event Pipeline.

Fields including `Locale`, `Timezone`, `Response_Style_JSON`, `Enabled_Domains_JSON`, `Domain_Configs_JSON`, `Data_Sources_JSON`, `Field_Mappings_JSON`, `Relation_Rules_JSON`, `Source_System`, `Source_Record_ID`, `Source_Verified` and `Verification_Status` are currently OPEN in Data_Dictionary.

**Important distinction:** ACTIVE in Data_Dictionary describes a field contract. It does not grant permission to read/write that field, prove that the current Sheet contains an approved value, or authorize copying it into a provider registry.

## 3. Crosswalk audit

The 148 existing Schema_Crosswalk rows have these permission counts:

| Read_Allowed | Write_Allowed | Mapping_Status | Rows |
|---|---|---|---:|
| False | False | OPEN | 110 |
| False | False | MAPPED | 38 |
| **Total** | | | **148** |

Thus, all 148 mappings currently deny both reads and writes. A `MAPPED` status, including HIGH-confidence legacy mappings, is not a permission grant.

The current Crosswalk does not contain source-tab entries named exactly `Business_Profile` or `Pilot_Business_Config`, and it contains no canonical mapping to the three `Phase4_*_Registry` tables.

The business-related legacy mappings point to old source tabs:

- `Business_Config_Master` → selected fields in `Business_Profile` and `Pilot_Business_Config`.
- `Business Profile` (space; key/value form) → `Business_Profile.Notes`, still OPEN and requiring row-to-column pivoting.

Examples of old Business_Config_Master mappings:

| Legacy source column | Target | Mapping | Reason / limit |
|---|---|---|---|
| `business_id` | `Pilot_Business_Config.Business_ID` | MAPPED / HIGH | Strict tenant key; no read/write permission |
| `business_name` | `Business_Profile.Public_Business_Name` | MAPPED / HIGH | Public name; no read/write permission |
| `business_category` | `Business_Profile.Business_Category` | MAPPED / HIGH | Industry category; no read/write permission |
| `business_summary` | `Business_Profile.Business_Description` | MAPPED / HIGH | Target Data_Dictionary field remains OPEN |
| `business_areas` | `Business_Profile.Service_Area` | MAPPED / HIGH | Target remains OPEN |
| `response_tone` | `Business_Profile.Brand_Tone` | MAPPED / HIGH | Target is INTERNAL; not external-AI permission |
| `supported_domains` | `Pilot_Business_Config.Enabled_Domains_JSON` | MAPPED / HIGH | Target remains OPEN |
| `domain_configs` | `Pilot_Business_Config.Domain_Configs_JSON` | MAPPED / HIGH | Target remains OPEN |
| `field_mappings` | `Pilot_Business_Config.Field_Mappings_JSON` | MAPPED / HIGH | Target remains OPEN |
| `relation_rules` | `Pilot_Business_Config.Relation_Rules_JSON` | MAPPED / HIGH | Target remains OPEN |
| `data_sources` | `Pilot_Business_Config.Data_Sources_JSON` | MAPPED / HIGH | Target remains OPEN |
| `config_version` | `Pilot_Business_Config.Config_Version` | MAPPED / HIGH | Target ACTIVE; still no read/write permission |

Other legacy columns are explicitly OPEN (for example `business_type` is not the same as `business_category`; `business_goals` is not general Notes; `greeting_enabled`, `emoji_enabled` and `offer_help` do not define a JSON schema; and `indexer_configs` is not `domain_configs`). These should not be silently coerced.

## 4. Runtime Business Config contract

The lifecycle parent `4WbjLyw6AWo229Ym` reads `Phase4_Business_Config_Registry` by exact `Business_ID`. Its resolver fails closed on missing or duplicate rows and checks:

- exact Business_ID; one unique row;
- `Enabled=true`, `Verified=true`, `Verification_Status=verified`;
- non-empty `Config_Version`, `Source_System` and `Source_Record_ID`;
- `Config_JSON` parses as an object and contains `enabled=true`;
- JSON `config_version` matches the registry `Config_Version`;
- effective/expiry timestamps are valid and currently applicable.

The runtime's current Phase 4 configuration consumers reference the following top-level fields:

- `enabled`, `config_version`, `locale`, `timezone`;
- `message_drafting_enabled`, `require_human_review`, `semantic_review_enabled`;
- `message_policy` (tone, max_characters, required_content, prohibited_claims / prohibited_phrases);
- `templates[]`, `followup_rules[]`, `max_actions_per_event`;
- `quiet_hours`, `frequency_cap`, `limits`, `lifecycle_management`.

A minimal JSON fixture exists in synthetic-only tests, but it is test evidence, not an approved production configuration. It must not be copied into an operational registry.

### Candidate source-to-runtime mapping (design only; not authorized)

| Runtime field | Candidate source | Current contract status | Missing decision |
|---|---|---|---|
| `Business_ID` | Business_Profile / Pilot_Business_Config | ACTIVE | Add current canonical Crosswalk and owner-approved permission |
| `Config_Version` | Pilot_Business_Config.Config_Version | ACTIVE | Authorize source and registry projection |
| `enabled` / registry `Enabled` | Pilot_Business_Config.Status | ACTIVE enum, but different type | Owner-approved status-to-boolean conversion and fail-closed enum |
| `locale` | Pilot_Business_Config.Locale | OPEN | Define locale source and allowed format |
| `timezone` | Pilot_Business_Config.Timezone | OPEN | Define timezone source and IANA validation |
| `message_policy` | Business_Policies_JSON and/or Response_Style_JSON | One ACTIVE JSON field; Response_Style OPEN | Freeze nested schema and separate commercial policy from stylistic preferences |
| `quiet_hours`, `frequency_cap`, `max_actions_per_event` | Business_Policies_JSON | ACTIVE field, nested contract unspecified | Explicit JSON schema, defaults and owner approval |
| `templates[]` | Not safely supplied by the current Business tabs | No authorized source | Resolve only from the approved Message Template Registry |
| `followup_rules[]` | Domain_Configs_JSON / future rule source | OPEN | Define event, rule, schedule and template relation contract |
| provenance / verification | Source_System, Source_Record_ID, Source_Verified, Verification_Status | OPEN | Define trusted importer, approver, proof and immutable source identity |
| effective/expiry timestamps | Pilot_Business_Config time fields | ACTIVE | Approved source update process; system timestamps only |

The Business_Profile allowlist is not automatically an LLM allowlist. In particular, `Brand_Tone` is INTERNAL and `Prohibited_Claims_JSON` is CONFIDENTIAL; no new external retrieval or embedding permission is granted by this audit.

## 5. SMS.ir Outbound Line Registry — evidence contract

The live sender adapter `zYwfMU6WC4HgqDc2` requires exactly one eligible row for the requested Business_ID, provider, environment, channel and purpose. Its verifier checks the following evidence families:

1. **Identity and tenancy:** `Business_ID`, `Provider_Name=SMS.ir`, `Provider_Environment`, `Provider_Account_Reference`, `Channel=sms`, `Line_Purpose=outbound_sms`, `Provider_Line_Reference`.
2. **Line/method eligibility:** `Enabled`, `Verified`, `Verification_Status`, effective/expiry timestamps, and either `Bulk_Eligible` plus exact `Provider_Line_Number`, or `Pattern_Eligible` plus a verified Verify template sender identity that matches the line reference.
3. **Commercial/provider approvals:** `Provider_Plan_Approved` + `Plan_Reference`; `Provider_Approval_Reference`; `Message_Policy_Approved` + `Message_Policy_Approval_Reference`.
4. **Consent and report governance:** `Optout_Policy_Verified` + `Optout_Policy_Reference`; `Report_Lookup_Approved` + `Report_Approval_Reference`; `Delivery_State_Map_Verified` + `Delivery_State_Map_Reference`; approved `Report_Poll_Interval_Seconds` and `Report_Rate_Limit_Per_Minute`.
5. **Provenance:** non-empty `Source_System` and `Source_Record_ID`.

These fields are not derivable from Business_Profile or Pilot_Business_Config. A provider account's available-line list is useful for observation but is not, by itself, a document proving that a specific business has the requested legal/service-line approval, plan, opt-out policy or reporting entitlement. The current official SDK repository describes `getLineNumbers()` as returning the account's available line numbers; it does not replace the separate business/provider evidence fields. See [SMS.ir TypeScript SDK](https://github.com/IPeCompany/SmsPanelV2.TypeScript).

The official SMS.ir-facing account/panel evidence still needed includes the actual account/environment, sender line reference and number, line/service status, plan eligibility and any operator/service-line approval or opt-out policy evidence. No such evidence was present in the current registries.

## 6. SMS.ir Message Template Registry — evidence contract

The existing Template Resolver `4l2JbTOmHPWlC0hV` requires one exact match across:

`Business_ID`, `Message_Class`, `Trigger_Event_Type`, `Channel`, `Locale`, `Provider_Name`, `Provider_Environment`.

It then verifies:

- `Enabled=true`, `Verified=true`, `Verification_Status=verified`;
- `Approval_Status=approved`, non-empty `Approval_Reference`;
- `Message_Template_Key`, `Config_Version`, `Source_System`, `Source_Record_ID`;
- valid `Effective_At` / `Expires_At`;
- supported `Content_Mode` and `Provider_Method`;
- valid `Parameter_Schema_JSON` (unique named parameters) and `Provider_Constraints_JSON`;
- for `approved_provider_template`: provider template ID/version and sender identity binding;
- for `bulk` / `like_to_like`: explicit sender line reference;
- for controlled free text: body plus SMS sender line;
- SMS opt-out policy reference and explicit `Fallback_Policy=do_not_fallback`.

The registry must therefore be supplied from two distinct sources: (a) owner-approved customer-facing content, locale, event/message classification, policy and parameter schema; and (b) the actual SMS.ir panel-approved Verify/pattern ID, version, sender binding and provider approval. Do not infer provider template approval from a synthetic template fixture or from a message that happened to pass a local contract test.

## 7. Provider documentation and Sandbox limitation

The IPeCompany repository describes its TypeScript package as the official SMS.ir SDK and documents:

- Bulk, like-to-like and Verify sending methods;
- Verify template ID and named parameters;
- `reportMessage(messageId)` for a message's delivery status;
- `getLineNumbers()` for the account's available sending lines.

See [IPeCompany/SmsPanelV2.TypeScript](https://github.com/IPeCompany/SmsPanelV2.TypeScript), especially its API reference sections for send, report and settings methods.

An additional API guide at [marsxx2/sms-ir-api](https://github.com/marsxx2/sms-ir-api/blob/main/docs/smsir-full.md) explicitly identifies itself as independent and non-official. It states that Sandbox uses simulated responses and does not persist sending reports; it also lists the `GET /v1/send/{messageId}` response shape and delivery-state code table. This guide is a useful secondary lead, **not authoritative provider approval**. It also describes response fields such as mobile and message text, which the Poller must continue to exclude from its normalized result.

### Consequence for Phase 4 tests

- The 10/10 test recorded in `PHASE4_SMSIR_POLL_RECEIPT_INTEGRATION_2026-11-10.md` proves the synthetic response contract, exact Attempt/Message_ID correlation, Receipt persistence, Queue/Attempt reconciliation and cleanup.
- It did **not** call the provider and did **not** validate a real Sandbox or Production delivery report.
- Because the independent guide says Sandbox does not store reports, a real Poller GET against a Sandbox message should not be treated as a viable delivery-report acceptance test until SMS.ir confirms otherwise in the account panel/support.
- Real report acceptance requires a controlled, owner-authorized Production message on an approved line, a real provider Message_ID, approved report access/rate limits, no raw PII retention, and an explicit test authorization. The Production GET and both send POST nodes remain disabled.

The internal delivery-state mapping (1 delivered; 3/5 pending; 2/4/6/7 failed; 8/unknown fail-closed) remains the existing synthetic-tested contract. It is not converted into provider-approved operational evidence by this audit. The secondary guide lists these code meanings, but provider confirmation is still required before a Production acceptance test.

## 8. Existing synthetic acceptance evidence (no rerun)

The current acceptance ledgers were read back after the source audit:

| Consumer | Latest acceptance | Result | Coverage |
|---|---|---|---|
| SMS.ir Outbound Sender Adapter | `PH4-SMSIR-OUTBOUND-SENDER-LOCKED-2026-11-10-02` | 10/10 PASS | valid bulk/pattern contracts; consent, opt-out, stale-consent, recipient, line, attempt, template and sender-identity failure gates; static send lock held |
| Message Template Resolver | `PH4-MESSAGE-TEMPLATE-RESOLVER-2026-11-10-02` | 5/5 PASS | unique approved, unapproved, duplicate, expired and missing templates; cleanup verified |
| Poller → Receipt Reconciler | `PH4-SMSIR-POLL-RECEIPT-INTEGRATION-2026-11-10-02` | 10/10 PASS | exact Attempt/Message_ID correlation, authenticated-report contract, Receipt persistence, Queue/Attempt readback and cleanup |

All of these are synthetic-only contract tests. The sender test explicitly records `Provider_Called=false` and `Real_Send_Performed=false`; the template test records `Delivery_Status=not_sent`; the Poller test records `Provider_Called=false`, `Real_Send_Performed=false` and `Signature_Verified=false`.

Do not repeat these tests without a relevant graph/schema/contract change. Their PASS results do not provide real provider account approval or populate the operational registries.

## 9. Exact remaining work for Gate 2



1. **Business source:** obtain/complete the owner-authorized Business_Profile and Pilot_Business_Config records, including canonical Business_ID, config version/status, locale/timezone and policy/rule schemas. Keep unresolved fields OPEN.
2. **Crosswalk authorization:** add explicit current-tab rows for Business_Profile and Pilot_Business_Config; add canonical registry projection rows for the three operational registries; owner-authorize Read_Allowed/Write_Allowed only after the data purpose and source ownership are agreed. A MAPPED label alone is insufficient.
3. **Business Config projection:** freeze the JSON schema and deterministic transforms (especially Status→Enabled, policy JSON nesting, follow-up rule structure, effective/expiry handling and provenance). Add schema contract tests before any production row is written.
4. **Provider account/line proof:** obtain the actual SMS.ir account/environment, approved sending line and line purpose, plan approval, relevant service-line/operator documents if applicable, message-policy approval and opt-out policy evidence.
5. **Report proof:** obtain provider/account confirmation that per-message report lookup is available in that environment, the approved polling interval/rate limit, and an approved versioned delivery-state map. Confirm Sandbox's report-storage behavior directly with SMS.ir before any Sandbox report lookup test.
6. **Template proof:** obtain the actual panel-approved template(s), numeric provider template ID, version, named parameter schema, sender identity binding, locale/event/message class, and provider approval reference. Do not create synthetic-looking production records.
7. **Only then:** populate the three registries using the approved import path, read back every row, and run separate exact-match/duplicate/expired/missing acceptance cases. Keep workflows and provider HTTP nodes locked until the controlled provider gate is explicitly authorized.

## 10. Safety readback

- Business Config Registry: 0 rows.
- Outbound Line Registry: 0 rows.
- Message Template Registry: 0 rows.
- No Sheet or Registry mutation.
- No Qdrant write.
- No SMS.ir provider request.
- Lifecycle parent, Poller, Sender Adapter, and Provider Receipt Reconciler remain inactive.
- Poller Sandbox/Production GET and Sender Sandbox/Production POST nodes remain disabled.
- The 10/10 Poller-to-Receipt synthetic acceptance is preserved; do not repeat it unless the underlying graph, schema or contract changes.


### Earlier broad diagnostic execution retained

Execution `5020` was an earlier read-only diagnostic that used the previous broad Batch Read configuration. It read the synthetic test-pack tabs (including customer/purchase fixture rows) but did not mutate Sheets, registries or Qdrant. The corrected metadata-only configuration is execution `5021`; manual-execution and success/error payload retention have since been disabled for future runs. The n8n tool surface available during this audit has no execution-delete action, so the existing `5020` history record was not deleted by this session. Remove that execution in the n8n Executions UI if you do not want the old synthetic fixture payload retained in execution history.

## Evidence classification

- Registry counts and current workflow/table schemas: `LIVE_VERIFIED`.
- Execution 5021 (narrow metadata-only source read) and 5022 (Data Dictionary/Crosswalk read): `EXECUTION_VERIFIED`.
- SMS.ir SDK interface: secondary maintained SDK documentation; use it to understand method contracts, not to assert the user's account entitlement.
- Sandbox report-retention and detailed delivery-code table: `SECONDARY_NON_OFFICIAL`; obtain direct confirmation from SMS.ir before production reliance.
- Provider approvals, business-owned content and actual business records: `NOT_PRESENT / NOT_VERIFIED`.


## 11. Continuation — resolver-to-Attempt contract and Sandbox report hard lock (2026-11-11)

### Resolver → Attempt candidate

- New inactive/manual-only workflow: `Phase 4 — Due Worker → Template Resolver → Attempt Contract (Synthetic No I/O)`, ID `2ZGRIdpeutlr7k4K`.
- Execution **5025** completed successfully after correcting the acceptance-summary source mapping.
- The synthetic test inserted exactly one approved Verify template fixture into `Phase4_Message_Template_Registry`, called the existing Resolver `4l2JbTOmHPWlC0hV`, and required `template_resolution.status=verified`, `verified=true`, and `match_count=1`.
- The Attempt builder took provider template ID, method, sender identity and line identity from the Resolver's `selected_template`. The test deliberately supplied a contradictory stale Config_JSON snapshot (`provider_template_id=999999999`, unverified); the stale copy was ignored.
- The synthetic Attempt was inserted and read back with the exact resolved template ID/sender identity. Both Attempt and Template Registry fixtures were exact-deleted and read back as zero remaining. Acceptance readback passed: `PH4-DUE-WORKER-TEMPLATE-ATTEMPT-5025`, **1/1 PASS**.
- No SMS.ir HTTP request, real send or real recipient occurred.
- **Scope qualification:** this candidate proves the Resolver-to-Attempt contract in isolation. It has not yet been inserted into the 501-node lifecycle parent's actual Due Worker graph. The parent's current planner `Template_ID` and `Message_Class` semantics still need a typed mapping to the provider Message Template Registry key; do not equate those fields by name alone.

### Sandbox report hard lock

- New inactive/manual-only acceptance harness: `Phase 4 — SMS.ir Sandbox Report Poll Hard Lock Acceptance`, ID `6hIu91LvVbcWpP1J`.
- Poller `2rlMlzo1YZHG0Swq` now adds a fail-closed preflight reason `smsir_sandbox_delivery_reports_not_stored` for operational-style non-synthetic Attempts in `Provider_Environment=sandbox`. The synthetic report-contract scenario remains explicitly exempt; the Sandbox and Production GET nodes remain disabled.
- The Poller's workflow caller policy remains `workflowsFromAList`; the list was temporarily extended to the existing Sender Adapter and this dedicated manual acceptance harness only. It was not changed to `any` or a public caller policy. Remove the temporary harness ID from `callerIds` after the test ledger/cleanup readback is complete; retain the Sender Adapter only.
- Execution **5032**: **1/1 PASS**. A fake operational-style Sandbox Attempt (`Is_Synthetic_Test=false`) was stopped with the exact Sandbox-not-stored reason; no Provider call, Queue mutation, Attempt mutation, send or PII exposure occurred. The fake Attempt was deleted and readback confirmed zero leftovers.
- Execution 5027 was an interrupted first attempt caused by the restricted caller list; its exact residual Attempt was subsequently deleted and read back absent. Execution 5029 exposed a test harness input/readback problem and was retained as a failed attempt; execution 5031 only completed the one-time cleanup branch. The accepted run is 5032, not 5027 or 5029.
- The blocked Poller output in execution 5032 did **not** echo the Attempt_ID (it returned `attempt_id=null` / `test_scenario=missing_attempt` while preserving the Sandbox block reason). Therefore the test proves the no-provider Sandbox block but does not yet prove exact Attempt-ID echo/correlation on the blocked response. Correct the Execute Workflow input mapping and validator's blocked-result projection before treating that as a complete correlation-visibility acceptance.

### Poller graph safety correction and repeat acceptance

- The Poller operational result paths were separated from synthetic fixture cleanup: blocked, reconciled and unreconciled operational outcomes now return without evaluating nodes that reference the synthetic fixture builder. Synthetic cleanup remains behind explicit `synthetic_test=true` gates.
- The obsolete disconnected historical Sandbox GET example in `SMS.ir — Sandbox API Diagnostics` (`XHP7v96Yap1klDGw`) was disabled. The actual account diagnostics that previously succeeded were GET Credit and GET Lines; no Sandbox delivery-report GET was executed.
- Execution **5034** repeated the synthetic Poller → Provider Receipt Reconciler flow after the routing correction and returned **10/10 PASS**: exact Attempt/Message_ID contract, state 1 → delivered, receipt persistence, Queue/Attempt readback and zero-fixture cleanup; `signature_verified=false`, `provider_called=false`, `real_send_performed=false`.
- Execution 5034 inserted another acceptance record using the existing Test_Run_ID `PH4-SMSIR-POLL-RECEIPT-INTEGRATION-2026-11-10-02`. The Data Table readback for duplicate ledger rows has not yet completed; do not run this same acceptance again. Reconcile the ledger row count before updating the unique evidence record.
- Final n8n table/workflow readback was attempted after execution 5034 but the n8n MCP service timed out. Thus no new claim is made here about the latest global table counts, caller allow-list after cleanup, or current active-state readback beyond the successful node execution outputs.

### Current next steps

1. Reconnect to n8n and inspect the acceptance ledger for duplicate Test_Run_ID rows created by execution 5034; preserve the successful evidence and remove/mark redundant rows only after exact ID readback.
2. Correct the blocked-result Attempt_ID propagation and test that the operational Sandbox block is tied to the exact persisted Attempt. Keep provider lookup hard-locked.
3. Remove `6hIu91LvVbcWpP1J` from the Poller's temporary allowed-caller list; verify only `zYwfMU6WC4HgqDc2` remains.
4. Confirm zero leftovers in Attempts, Queue, Receipts, Outbound Line Registry and Template Registry; verify all relevant workflows are inactive and GET/POST nodes disabled.
5. After these internal checks, continue the actual Due Worker → Resolver mapping design. Do not wire the parent until event/message-class/template-key semantics are approved.

## 12. Provider documentation check (2026-11-11)

- The IPeCompany `SmsPanelV2.TypeScript` GitHub repository describes itself as the SMS.ir TypeScript SDK and documents `sendVerifyCode`, `reportMessage(messageId)`, and `getLineNumbers()`. This confirms the SDK surface includes per-message report and available-line methods, but the SDK alone does not establish the account's line eligibility or report entitlement: https://github.com/IPeCompany/SmsPanelV2.TypeScript
- The independent `marsxx2/sms-ir-api` guide explicitly identifies itself as unofficial and states that Sandbox responses are simulated, no actual SMS/credit deduction occurs, reports are not recorded, and the Sandbox Verify test uses the default template ID `123456` with parameter `Code`. Treat that as secondary evidence pending direct SMS.ir panel/support confirmation: https://github.com/marsxx2/sms-ir-api/blob/main/docs/smsir-full.md
- The user's earlier diagnostic executions (4059 and 4661/4662) support Sandbox API input/response simulation for credit/lines/Verify; they do not prove live message delivery or report retrieval. No GET historical Sandbox report execution was observed in those saved node traces.

## 13. Runtime follow-up — exact Attempt correlation and caller cleanup (2026-11-11)

- Restored n8n MCP read access and re-read the live Poller, Sender Adapter, parent Due Worker, Receipt Reconciler, Resolver, acceptance ledger and operational tables.
- Patched `Validate Exact Stored Attempt for Report Poll` to preserve the exact persisted `Attempt_ID` even when preflight blocks report lookup, and to emit `attempt_identity_verified`. The fail-closed return node now forwards that proof.
- Patched the Sandbox hard-lock harness to assert exact Attempt-ID echo and persisted identity proof. Manual execution **5036** passed **1/1**. Response: `blocked_no_provider_call`; exact sandbox block reason present; `attempt_id=TEST-PH4-SANDBOX-REPORT-ATTEMPT-5036`; `attempt_identity_verified=true`; no provider, queue, Attempt, send, signature, or raw-PII side effect. The fixture was deleted and read back with zero leftovers.
- Removed the temporary harness `6hIu91LvVbcWpP1J` from the Poller's allowed-caller list. Live readback confirms `callerPolicy=workflowsFromAList` and only Sender Adapter `zYwfMU6WC4HgqDc2` remains.
- Fresh structural readback: parent Due Worker, Sender Adapter, Poller, Receipt Reconciler, Resolver and Sandbox harness are all inactive. Both Sender Adapter POST nodes and both Poller GET nodes remain disabled.
- Live Data Table readback: Business Config, Outbound Line Registry, Message Template Registry, Attempts, Follow-up Queue and Receipts each contain 0 rows. The delivery-report acceptance ledger contains 8 rows. Two accepted 10/10 rows still share `PH4-SMSIR-POLL-RECEIPT-INTEGRATION-2026-11-10-02` (row IDs 4 and 7, different checked times/fixture IDs); this ledger duplicate is identified but not deleted yet. The earlier failed diagnostic row for 5029 remains as audit evidence.
- Parent Due Worker inspection confirms the actual 501-node path does **not** call the Message Template Resolver. Its planning/config path still uses `phase4_config.templates` and queue fields `Template_ID` / `Message_Purpose`. The Resolver registry instead keys on `Business_ID`, `Message_Class`, `Trigger_Event_Type`, `Channel`, `Locale`, `Provider_Name`, and `Provider_Environment`. Do not equate `Template_ID` with a provider template ID or `Message_Purpose` with message class. Parent integration remains pending an approved typed mapping and actual source records.
- No workflow was activated/published, no POST/GET node was enabled, and no real SMS.ir call or send occurred.

### Remaining work (ordered)

1. Reconcile the duplicate acceptance row by exact `Test_Run_ID` + `Checked_At` identity and read back exactly one retained 10/10 row; do not erase the 5029 failed diagnostic evidence.
2. Define the owner-approved mapping from lifecycle Rule/Event/Message Purpose to Resolver Message Class/Trigger Event Type, plus Locale and provider selection. Then add the Resolver to the real Due Worker path and test with synthetic source records only.
3. Supply authorized Business Config and provider-owned sender-line / plan / service eligibility / opt-out / report-permission evidence; populate operational registries only from those sources.
4. Add approved Production template ID/version, sender identity binding, parameter schema and approval reference.
5. Run one controlled Production send/report acceptance only after explicit owner authorization for a message to the owner's own number. Keep all workflows inactive until then.


## 13. Latest live n8n reconciliation and canonical Attempt contract (2026-11-11 10:25 UTC)

### Evidence ledger de-duplication — complete

- The duplicate row with system Data Table ID **4** was removed by exact filters (`id=4`, the canonical `Test_Run_ID`, PASS status, Test_Count=10, Passed=10, Failed=0).
- The post-delete readback returned exactly one row for `PH4-SMSIR-POLL-RECEIPT-INTEGRATION-2026-11-10-02`: system row ID **7**, PASS **10/10**, no Provider call and no real send. Row ID 7 is the later regression run 5034. The earlier duplicate row ID 4 is absent. The failed 5029 diagnostic row was preserved.
- The temporary cleanup nodes and extra Manual Trigger were removed from the template integration candidate after cleanup. It is back to a single manual trigger.

### Sandbox hard-lock exact Attempt correlation — complete

- Poller `2rlMlzo1YZHG0Swq` current validator returns the exact persisted Attempt_ID whenever one exact row is found, even when other eligibility gates (such as Sandbox report availability) block polling. It includes `attempt_identity_verified=true`.
- The Sandbox harness verifier now asserts both exact Attempt_ID echo and `attempt_identity_verified=true`; its acceptance Results_JSON records those two facts.
- Execution **5042**: **1/1 PASS**. Attempt `TEST-PH4-SANDBOX-REPORT-ATTEMPT-5042` was correlated exactly, then stopped with `smsir_sandbox_delivery_reports_not_stored`; zero Provider calls, mutations, real sends or PII exposure. Cleanup and acceptance readback passed; evidence row ID **9** is present in `Phase4_Delivery_Report_Poll_Acceptance`.
- Execution 5040 was an intermediate harness attempt: the Poller returned the correct Attempt_ID and identity flag, and the fixture was deleted; an acceptance-builder field pass-through assertion initially failed. The verifier pass-through was corrected and 5042 is the accepted evidence.

### Caller security / workflow state — confirmed by fresh live readback

- Poller caller policy remains `workflowsFromAList`, and the final `callerIds` is exactly `zYwfMU6WC4HgqDc2` (the Sender Adapter). The temporary Sandbox harness ID `6hIu91LvVbcWpP1J` was removed again after execution 5042.
- Poller is inactive; both Sandbox and Production report GET nodes remain disabled.
- Sender Adapter is inactive; both Sandbox and Production send POST nodes remain disabled.
- Lifecycle parent (501 nodes), Receipt Reconciler (72 nodes), and both synthetic test harnesses are inactive.
- No workflow activation/publish or Provider request occurred.

### Canonical Provider name in resolved Attempt — corrected

- Resolver emits provider key `sms.ir` as a lowercase canonical lookup value. The runtime Attempt contract requires `Provider_Name=SMS.ir` exactly.
- The synthetic candidate now normalizes the resolver key to the exact runtime value and explicitly asserts `Provider_Name === "SMS.ir"` after persisted Attempt readback.
- Execution **5044**: **1/1 PASS**. Exact one verified template resolution, stale unverified Config_JSON snapshot ignored, canonical provider name persisted, Attempt readback passed, and Template/Attempt fixtures cleaned/read back. No Provider call or send.
- Durable acceptance row `PH4-DUE-WORKER-TEMPLATE-ATTEMPT-5044` is row ID **6** in `Phase4_Message_Template_Resolver_Acceptance`.

### Current operational table counts — fresh live readback

All six following tables were confirmed at **zero rows**:

- `Phase4_Message_Attempts`
- `Phase4_Followup_Action_Queue`
- `Phase4_Delivery_Receipts`
- `Phase4_Outbound_Line_Registry`
- `Phase4_Message_Template_Registry`
- `Phase4_Business_Config_Registry`

Acceptance tables contain evidence only. Delivery Report Poll Acceptance has 8 rows after the duplicate removal; Message Template Resolver Acceptance has 6 rows after execution 5044.

### Remaining work

1. **Actual lifecycle Due Worker mapping is still unresolved.** The current synthetic candidate proves that a typed resolver key can produce a durable canonical Attempt, but the real 501-node parent still does not call the Template Resolver. The parent planner's `Template_ID` / `Message_Purpose` are not automatically equivalent to provider `Message_Class` / `Trigger_Event_Type`.
2. Agree the owner-approved typed mapping (rule/event/message purpose → business message class/provider trigger type, channel, locale, provider and environment) and define approved template parameter-value mapping. Only then integrate the Resolver into the real Due Worker path in an inactive candidate/draft.
3. Gate 2 remains blocked by zero authorized Business Config source rows and zero approved operational Business/Line/Template Registry records, plus absent owner/provider references for line/service status, plan, message class, opt-out policy and report entitlement.
4. Keep all workflows inactive and all HTTP GET/POST nodes disabled until a separately authorized Production test is prepared.
## 2026-11-11 live Due Worker Resolver wiring addendum

This section supersedes the older remaining-work statement in §12 that the lifecycle parent did not call the Message Template Resolver. A fresh full-graph readback of the current parent workflow shows the Resolver is already connected in the operational due-scan branch.

### Current parent graph
- Parent workflow: `n8n crm phase 4`, ID `4WbjLyw6AWo229Ym`, inactive; latest observed update `2026-11-11T13:40:00.055Z`.
- Live path: `Read Pending Follow-up Actions` → parallel Business Config / current Contact Permission / SMS.ir Outbound Line reads → `Attach Live Contact Permission Snapshot` → `Classify Due Actions — Dispatch Safety Gate` → `IF Any Due Actions?` → `Build Exact Template Resolver Request for Due Actions` → `Call Message Template Resolver for Due Action` → `Attach and Verify Resolved Template for Due Action` → `IF Live Dispatch Preflight Verified?`.
- Resolver request mapping is explicit: queue `Provider_Message_Class` → Resolver `Message_Class`; queue `Event_Type` → `Trigger_Event_Type`; plus `Business_ID`, `Channel`, `Locale`, `Provider_Name`, `Provider_Environment`. `Template_ID` and free-text `Message_Purpose` are not substituted for provider class or event type.
- The current graph places `Attach and Verify Resolved Template for Due Action` after the Resolver call and before `IF Live Dispatch Preflight Verified?`. This establishes graph order only; the full node code and exact IF predicate were not re-read in this pass because the n8n MCP connection failed during the follow-up inspection.
- Contact permission is rechecked after claim before the pre-send Attempt gate. The newly wired Resolver→attach→preflight→claim branch is not acceptance-tested yet; the next integrated run must assert both positive and negative preflight behavior from execution data.

### Evidence separated by scope
- Execution **5051** (2026-11-11 12:13 UTC) ran the main synthetic phone-purchase lifecycle path before the parent graph's 13:40 UTC update. `Build Follow-up Plan Proposal` produced three typed candidates:
  - `phone_purchase_day_1_thanks` → `lifecycle_post_purchase_thanks`
  - `phone_purchase_week_1_care` → `lifecycle_product_care_guidance`
  - `phone_purchase_month_1_checkin` → `lifecycle_post_purchase_checkin`
  Each carried `Provider_Name=SMS.ir`, `Provider_Environment=sandbox`, `Locale=en`. Queue persistence readback passed **3/3**, with zero provider-message-class or resolver-key errors. All three synthetic queue rows were then deleted; cleanup readback was zero.
- Execution **5054** passed **1/1** in the separate synthetic Due-Worker-to-Template-Resolver-to-Attempt candidate. Resolver match was unique and verified; Attempt template ID and sender identity came from `selected_template`; a stale unverified config snapshot was ignored; Attempt, template, and queue fixtures were cleaned. No Provider call or real send occurred. This candidate is not a runtime execution of the newly wired parent due-scan branch.
- Therefore the Planner→Queue field propagation and Resolver→Attempt contract each have evidence, and the current parent graph contains the live Resolver call. The newly wired parent due-scan→Resolver→preflight/claim path still needs one integrated synthetic execution.

### Current safe-test eligibility
A fresh table read found:
- `Phase4_Followup_Action_Queue`: **0** rows with `Action_Status=queued_pending_scheduler`.
- `Phase4_Business_Config_Registry`: **0** rows.
- `Phase4_Outbound_Line_Registry`: **0** rows.

No live due-scan test was started because it would have no due candidate. A valid integrated synthetic run requires an isolated due queue row, matching synthetic contact permission, a valid synthetic Business Config row, a synthetic sender-line identity (deliberately not provider-ready so the flow can only take the no-send path), and a matching verified synthetic template. The cleanup must cover every fixture table, and all provider GET/POST nodes must remain disabled.

### Remaining next action
Create a one-off, exact-ID synthetic due fixture and cleanup path; invoke only the inactive parent's `Schedule Trigger — Phase 4 Due Scan` in manual mode after confirming the queue contains no unrelated queued actions. Assert the Resolver is called, valid/missing-key cases take the correct preflight branch, no Provider I/O occurs, and the queue/Attempt lease and all fixtures are read back clean. Do not activate the parent or enable sender/report HTTP nodes.
## 2026-11-11 independent SMS.ir SDK and Sandbox documentation cross-check

### Source classification
- **Vendor-maintained SDK evidence:** `IPeCompany/SmsPanelV2.TypeScript` describes itself as the official SMS.ir TypeScript/JavaScript SDK. Its README documents `sendVerifyCode(mobile, templateId, parameters)`, `reportMessage(messageId)` for a single-message delivery report, report-pack methods, daily/live/archive report methods, and `getLineNumbers()`. It does not document Sandbox behavior in the README. Source: https://github.com/IPeCompany/SmsPanelV2.TypeScript
- **Vendor-maintained .NET SDK evidence:** `IPeCompany/SmsPanelV2.DotNet` demonstrates `GetReportAsync(messageId)` and exposes `MessageId`, `Mobile`, `MessageText`, `SendDateTime`, `LineNumber`, nullable `DeliveryState`, nullable `DeliveryDateTime`, and `Cost`. Its example documents the response shape, not account-specific Sandbox entitlement or delivery-state ownership. Source: https://github.com/IPeCompany/SmsPanelV2.DotNet
- **Unofficial/community-maintained API guide:** `marsxx2/sms-ir-api` says Sandbox uses a Sandbox API key, simulates requests and responses, sends no actual SMS, deducts no credit, stores no delivery reports, and exposes a default Verify template ID `123456` with parameter `Code`. This is useful corroborating implementation guidance only, **not provider-authoritative account policy**. Source: https://github.com/marsxx2/sms-ir-api/blob/main/docs/smsir-full.md

### Delivery-state map cross-check (unofficial guide only)
The community guide gives: 1 delivered, 2 not delivered to handset, 3 delivered to telecom, 4 not delivered to telecom, 5 delivered to operator, 6 failed, 7 blacklist, 8 unknown. The existing Phase 4 internal mapping (1 delivered; 2/4/6/7 failed/not delivered; 3/5 pending; 8/unknown fail closed) is conservative and consistent with those labels, but the code-to-state table has **not** been verified against a provider-owned current specification or provider support confirmation. Do not promote these codes to provider-authoritative mapping until that confirmation exists.

### Consequence for the current design
- Keep the Sandbox report hard-lock in Delivery Report Poller. Do not infer delivery from the synthetic Verify response or from a returned message ID.
- Keep `signature_verified=false` for authenticated report lookup; the single-message report method is documented by the vendor SDK, but neither the SDK README nor the sample proves a cryptographic signature exists on this polling response.
- Keep delivery-state transitions gated by a source-approved mapping reference. The current table mapping is acceptable only as an internal provisional/test contract, not as an approved production mapping.
- Production release still needs provider confirmation of the exact account's report lookup availability, report retention/latency, rate limits, line-specific entitlement, and the authoritative delivery-state map.

### Evidence URLs
- Vendor TypeScript SDK README: https://github.com/IPeCompany/SmsPanelV2.TypeScript
- Vendor .NET SDK README: https://github.com/IPeCompany/SmsPanelV2.DotNet
- Community Sandbox/API guide: https://github.com/marsxx2/sms-ir-api/blob/main/docs/smsir-full.md

No API calls were made to SMS.ir, no keys were used, no n8n workflows were changed, and no SMS was sent during this documentation cross-check.


### Vendor SDK route-level confirmation — 2026-11-11

A direct read of the vendor-maintained TypeScript SDK source file `src/report/reportMessage.ts` confirms the exact single-message lookup implementation:
- function parameter: `messageId: number`
- HTTP method: `GET`
- relative path: `/v1/send/{messageId}`
- response model fields include `messageId`, `mobile`, `messageText`, `sendDateTime`, `lineNumber`, `cost`, `deliveryState`, and `deliveryDateTime`.

This is stronger vendor-maintained evidence for the generic Production-capable report method than a third-party endpoint description. It does **not** establish Sandbox report retention, nor prove the user's specific Sandbox key can retrieve reports. The TypeScript implementation types `messageId` as a number; Phase 4 should continue to validate a positive integer/numeric Provider_Message_ID before constructing the path. Source: https://github.com/IPeCompany/SmsPanelV2.TypeScript/blob/main/src/report/reportMessage.ts

Vendor SDKs expose `deliveryState` as a numeric/nullable field but do not define the 1–8 code-to-meaning map in the checked files. Keep that mapping provisional pending vendor-owned status documentation or written provider confirmation.


## Integrated main Due Worker test contract — prepared, not executed

This is a preparation contract only. No fixture data was inserted because n8n MCP was unavailable and the cleanup branch had not been fully re-read. Do not treat this as an execution or PASS result.

### One isolated run, two resolver branches
Use two distinct synthetic Queue candidates under one unique `Business_ID`, with two synthetic Customer_IDs and unique Action_Candidate_IDs:
1. **Positive resolver branch:** a unique, enabled, verified, approved Message Template Registry row exists for the exact resolver key.
2. **Negative resolver branch:** no registry row exists for its deliberately distinct `Provider_Message_Class` (or an intentionally exact mismatch), so resolver status is not verified.

Both actions should be due, `Action_Status=queued_pending_scheduler`, `Delivery_Status=not_sent`, `Draft_Text` non-empty, `Requires_Review=false`, a consent reference present, and event/source provenance valid. Use no customer PII; only synthetic IDs and a reserved test destination value.

### Matching synthetic dependencies
- **Contact Permissions:** one unique current row for each `Business_ID + Customer_ID + Channel=sms`; `Consent_Status=granted`, `Opt_Out=false`, `Suppressed=false`, `Verified=true`, `Verification_Status=verified`, non-empty `Recipient_Reference` and synthetic destination, `Effective_At` in the past, `Valid_Until` in the future, and source identity `synthetic-test` + exact fixture Source_Record_ID.
- **Business Config Registry:** exactly one row for the test Business_ID; enabled and verified, non-empty version/source identity, effective and unexpired. Config JSON must have matching `config_version`, `enabled=true`, and `delivery_adapter` configured for SMS.ir / SMS / Sandbox / Verify, with provider, environment, method, allowed channel and credential-name reference matching the static locked adapter expectation. Do not put an API key in Config_JSON.
- **Outbound Line Registry:** exactly one matching SMS.ir + Sandbox + SMS + outbound_sms row. Give it a synthetic account and sender-line reference; mark the method eligibility and the rest of the line metadata coherent. Deliberately set exactly one provider runtime approval to false (for example `Message_Policy_Approved=false` with no approval reference), while keeping Business Config itself valid. This should force the controlled `no_sender_fail_closed` readiness rather than provider-send readiness. Do not invent a real provider line number or approval.
- **Message Template Registry:** one positive row with exact key `Business_ID + Message_Class + Trigger_Event_Type + Channel + Locale + Provider_Name=SMS.ir + Provider_Environment=sandbox`; `Enabled=true`, `Verified=true`, `Verification_Status=verified`, `Approval_Status=approved`, synthetic approval/provenance references, `Provider_Method=verify`, a positive numeric synthetic Provider_Template_ID, and `Sender_Identity_Reference` equal to the synthetic line reference. Define a small explicit parameter schema and pass only values matching it. No row should exist for the negative test's unique Message_Class.
- **Queue candidates:** include distinct explicit `Provider_Message_Class` values, `Event_Type`, locale, SMS.ir provider and Sandbox environment. Preserve `Template_ID` / `Message_Purpose` as separate business-layer fields; never map them by string coincidence into provider class or trigger event.

### Required assertions
- Before run: zero unrelated `queued_pending_scheduler` Queue rows; zero fixture rows for the exact unique IDs in all six affected tables (Queue, Contact Permissions, Business Config Registry, Outbound Line Registry, Message Template Registry, Attempts); parent and children inactive; provider POST/GET nodes disabled.
- Planner mapping is not re-executed here; test starts from Queue because Planner→Queue 3/3 evidence already exists in execution 5051.
- Positive candidate: exact resolver key correlation, exactly one verified template match, selected template identity used, provider config snapshot cannot override it; preflight may claim only the positive row.
- Negative candidate: zero/ambiguous resolver match yields `verified=false`, eligibility-to-claim false, no Attempt insert and no claim. It must take the fail-closed queue block branch.
- Positive candidate after claim: re-read contact permission, insert/read back the exact pre-send Attempt, then complete only `no_sender_finalization`; Attempt status becomes blocked-before-send and Queue is blocked/released. Assert Provider not called, Provider message ID empty, no Request start/finish evidence, `Delivery_Status=not_sent`.
- Both rows: no Provider GET/POST, no actual SMS, no delivery-receipt creation, no signature assertion. All queue/config/line/contact/template/attempt fixtures must be deleted and then independently read back as zero by exact fixture keys. Preserve the final acceptance evidence row only if it contains no PII and uses unique Test_Run_ID.

### Resume gate
n8n MCP must recover before any insertion. First re-read the complete cleanup-node code and connections, then confirm all exact-ID fixture filters and read-back paths. If cleanup cannot be proven complete, do not insert. After safe cleanup is verified, run one manual execution of `Schedule Trigger — Phase 4 Due Scan` in manual mode against the inactive parent. No workflow activation and no HTTP-node enablement.


## Superseding integrated Due Worker acceptance — execution 5064 (2026-11-11)

The earlier section titled **“Integrated main Due Worker test contract — prepared, not executed”** is a historical preparation note and is superseded by the actual main-parent synthetic acceptance on 2026-11-11.

- Parent workflow `4WbjLyw6AWo229Ym` execution **5064** passed the one-run/two-branch Due Scan → Contact Permission → Business Config/Outbound Line → Template Resolver → preflight/claim → Attempt/no-send path.
- Positive branch resolved exactly one verified template, passed current contact/consent recheck, persisted/read back the claim and Attempt, finalized the Attempt as `blocked_before_send`, and released the Queue claim with `Delivery_Status=not_sent`.
- Negative branch returned `blocked_template_not_found`, was durably blocked before claim, and created no Attempt.
- Corrective fixes from the first diagnostic run are documented in the acceptance report below; execution 5056 was not a pass.
- Cleanup execution **5070** passed; all seven matching table scopes (Queue, Attempts, Contact Permissions, Business Config Registry, Outbound Line Registry, Message Template Registry and Receipts) were independently read back at zero.
- No SMS.ir POST/GET, no actual SMS, no workflow activation or publish. Main parent, Sender Adapter and Poller remain inactive; all four HTTP nodes remain disabled; Poller caller list remains Sender Adapter only.

Full evidence: https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/blob/main/PHASE4_DUE_WORKER_INTEGRATED_ACCEPTANCE_2026-11-11.md

## Official SMS.ir API and service-line requirements — 2026-11-11

Official SMS.ir documentation was checked directly (not inferred from the community guide):

- The official REST API documents `POST /v1/send/verify`. `TemplateId` is an integer; the `Parameters` array uses the exact keys configured in the panel template, without the surrounding `#` markers. The response supplies an integer `MessageId` and cost. A template must first be defined in the panel's Fast Send area.
- The official per-message report method is `GET /v1/send/{messageId}`. It returns a nullable-byte `DeliveryState`, but the checked official section does not define the numeric state meanings. Keep the 1–8 map provisional pending provider-owned confirmation.
- The official service-line page describes operator/provider service-ization for messages to recipients who blocked promotional SMS, with documented audience and content-purpose commitments. It says the intended audience and service-message purpose must be specific, advertising content is not allowed on service lines, and opt-out/list maintenance and complaint handling matter. Exact requirements vary by line class and applicant; do not generalize one line-class checklist.
- Verify's technical support for custom templates does not prove the user's account/line is approved for every lifecycle message category. A generic `Message_Policy_Approved` boolean is insufficient unless its approval evidence explicitly covers the audience and message classes/content being sent.
- Public documentation cannot establish the private account's plan, service-line status, template authorization, Sandbox report retention, report availability/rate limits, or support-confirmed delivery-state map.

Detailed addendum: https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/blob/main/PHASE4_SMSIR_OFFICIAL_PROVIDER_REQUIREMENTS_2026-11-11.md

Release posture remains unchanged: only real, authorized provider/business records may populate operational registries; provider I/O and workflow activation stay locked pending account-specific approval and explicit owner release authorization.



## 2026-11-13 — Static Crosswalk workbook forensic re-read and Gate 0 correction

### Evidence source and live-refresh limitation

Read-only inspection of Library file `Phase4_Metadata_Import(2).xlsx` (modified 2026-11-08 07:24 UTC) found:
- `Schema_Crosswalk`: 149 worksheet rows, 148 data rows, columns A:O.
- `Data_Dictionary`: 277 worksheet rows, 276 data rows, columns A:P.

This is a stored workbook snapshot, **not a fresh read of the live Google Sheet**. The existing read-only `Phase 4 — Metadata Contract Summary (Read Only)` failed at `Read All Data Dictionary Fields` with Google Sheets DNS error `The DNS server returned an error, perhaps the server is offline` on executions 5098 and 5099. The separate read-only `Phase 4 — Business Knowledge Source Audit (Read Only)` also failed at `Read Business_Profile Only` with the same DNS error on execution 5100. No Sheet or n8n mutation was performed. Use the following figures as snapshot evidence until a live refresh succeeds.

### Exact Crosswalk snapshot distribution

- Permission counts: 110 rows `Read_Allowed=false / Write_Allowed=false / Mapping_Status=OPEN`; 38 rows `false / false / MAPPED`. Therefore **all 148 rows still deny reads and writes**.
- Confidence: 110 `OPEN/LOW`; 36 `MAPPED/HIGH`; 2 `MAPPED/MEDIUM`.
- Source-tab inventory: `CRM_Final` 49; `Customer_State` 58; `product` 8; `Services` 11; `Business_Config_Master` 20; `Business Profile` 2.
- The Crosswalk contains **zero** source rows whose `Source_Tab` is exactly `Business_Profile` or `Pilot_Business_Config`.
- It contains **zero** canonical targets in the `Phase4_*_Registry` namespace.
- The 2 `Business Profile` rows are legacy key/value mappings (`Key` and `Value`) to `Business_Profile.Notes`, both `OPEN/LOW` and requiring an explicit row-to-column pivot contract.

### Exact Business_Config_Master findings

20 legacy source columns:
- 14 `MAPPED/HIGH`, 6 `OPEN/LOW`.
- The 14 mapped source headers are `business_id`, `business_name`, `business_category`, `business_summary`, `business_areas`, `supported_domains`, `response_tone`, `domain_configs`, `field_mappings`, `relation_rules`, `data_sources`, `config_version`, `config_status`, `config_updated_at`.
- The 6 kept-open columns are `business_type`, `business_goals`, `greeting_enabled`, `emoji_enabled`, `offer_help`, and `indexer_configs`. The reasons are material: business type is not business category; goals are not general Notes; the three flags do not define the JSON schema for Response_Style; and `indexer_configs` is not `domain_configs`.
- Of the 14 `MAPPED` rows, **7 target fields are still `OPEN` in Data_Dictionary**: `Business_Profile.Business_Description`, `Business_Profile.Service_Area`, `Pilot_Business_Config.Enabled_Domains_JSON`, `Pilot_Business_Config.Domain_Configs_JSON`, `Pilot_Business_Config.Field_Mappings_JSON`, `Pilot_Business_Config.Relation_Rules_JSON`, and `Pilot_Business_Config.Data_Sources_JSON`. Do not project these seven until their field contracts and owners are activated.
- `response_tone` maps to `Business_Profile.Brand_Tone`, which Data_Dictionary classifies as `INTERNAL`. Its MAPPED status does not authorize external-AI retrieval/indexing.
- None of the 148 Crosswalk rows maps to a Phase 4 operational Registry target. The legacy source-to-canonical mapping and the canonical-to-Registry projection are separate contracts; both must be explicit.

### Data_Dictionary snapshot (49 Business fields)

- `Business_Profile`: 29 fields; 7 `ACTIVE`, 22 `OPEN`. Privacy: 2 `PUBLIC`, 25 `INTERNAL`, 2 `CONFIDENTIAL`.
- `Pilot_Business_Config`: 20 fields; 8 `ACTIVE`, 12 `OPEN`. All 20 are `INTERNAL`.
- A field being `ACTIVE` describes a schema contract only. It does not grant source read/write permission or external retrieval permission.
- `Legal_Business_Name` and `Prohibited_Claims_JSON` are `CONFIDENTIAL`; do not expose them to external AI. `Brand_Tone`, `Business_ID`, and Pilot config fields are `INTERNAL`; they require separate purpose/consumer approval even if the workflow needs them operationally.
- The only two PUBLIC fields in the Business_Profile dictionary are `Public_Business_Name` and `Business_Category`; this still does not grant the Crosswalk or Registry write permissions.

### Gate 0 consequence

Do **not** bulk-enable the 14 legacy `MAPPED` rows and do not flip all 148 permissions. Gate 0 requires a narrow, owner-approved reconstruction:

1. Choose the canonical authority for `Business_ID`, business profile facts, and operational config: either identify a current approved source tab/record or deliberately authorize a legacy source. The current `Business_Profile` and `Pilot_Business_Config` tabs had headers but zero Business_ID records in the last live audit (execution 5021); the current snapshot's Crosswalk does not contain these exact source-tab names.
2. Authorize `Read_Allowed` and `Write_Allowed` independently per exact source field and purpose. A source needed only for read must not automatically receive write permission.
3. Activate/resolve the 7 OPEN target field contracts before considering their old MAPPED source candidates.
4. Keep INTERNAL/CONFIDENTIAL data outside external retrieval unless separately authorized at field and purpose level.
5. Add separate, deterministic field-level mappings from approved canonical business/config fields into the actual Phase 4 operational Registry columns. None exists in the current Crosswalk snapshot.
6. Record owner, approver, purpose, transformation, source identity, target field, privacy class, permission decision, version and timestamp.

Current direct read of Phase 4 operational registries on 2026-11-13 still returned 0 rows each for Business Config, Outbound Line and Message Template. The main parent, Sender Adapter, Poller and cleanup workflow remain inactive; POST/GET nodes remain disabled; manual send authorization remains false.

This audit used the stored workbook and live n8n metadata only. It did not edit the workbook or Google Sheet, alter Crosswalk permissions, write an operational Registry row, or call SMS.ir.


## Recommended Gate 0 decision path (proposal; not owner-approved)

Based on the intended canonical tab names and the Data_Dictionary source-of-truth definitions, the least ambiguous default is:

1. Treat `Business_Profile` as the canonical business-profile source tab and `Pilot_Business_Config` as the canonical operational-config source tab, once the owner confirms these are the intended authoritative records.
2. Do **not** reuse `Business_Config_Master` as a production source merely because 14 legacy mappings are marked MAPPED. Keep those rows denied and treat them as historical candidates until the owner confirms that the legacy tab is still authoritative.
3. Add a new, exact 49-field Crosswalk slice for the 29 Business_Profile and 20 Pilot_Business_Config headers, initially all `Read_Allowed=false`, `Write_Allowed=false`, and `Mapping_Status=OPEN`. This records the actual current schema without granting access.
4. Approve only the field/purpose pairs needed by Phase 4, separately for source read and Registry projection. The two PUBLIC Business_Profile fields are possible external knowledge candidates; all INTERNAL/CONFIDENTIAL fields need narrower operational handling and must not inherit external-AI permission.
5. Before authorizing a mapped field whose Data_Dictionary status is OPEN, first resolve the field contract and its owner. In particular, the seven OPEN targets in the legacy Business_Config_Master MAPPED set must remain blocked.
6. Create three additional projection maps (canonical business/config → Business Config Registry; provider evidence → Outbound Line Registry; verified panel template → Message Template Registry). These are distinct from source-tab Crosswalk rows and must never be inferred from similar field names.

This proposal deliberately preserves fail-closed defaults. It is not permission to alter the live Sheet or create operational rows; the business owner/data authority must approve the canonical-source choice and exact scope.


## 2026-11-13 — Owner-directed Business source governance decision (Phase 1 aligned)

The owner directed that the Business_Profile / Pilot_Business_Config source decision follow Phase 1 and use the same rules for both tabs. Decision is now recorded:

- The canonical Phase 4 source pair is `Business_Profile` + `Pilot_Business_Config`, with distinct field ownership: Business_Profile owns descriptive/profile fields; Pilot_Business_Config owns structured operational configuration and config lifecycle/version fields.
- This is one common governance envelope for both tabs: trusted Business_ID/source binding; deny-by-default; field-level, purpose-specific and separate read/write grants; exact schema/type/privacy/provenance; explicit transformations; version/conflict controls; no implicit cross-tab writes; fail-closed behavior.
- Business_ID is supplied by the trusted tenant/source binding. Values stored in the two tabs are consistency checks only; missing/mismatched identity blocks.
- The Phase 1 rule remains: exactly one active operational configuration per Business_ID; do not use first-match. Profile duplicates are also rejected as ambiguous rather than first-match.
- If a field is duplicated, the Crosswalk must assign one owner and make the other location a read-only projection or reject it. No two writers. Similar names or old MAPPED labels do not establish equivalence.
- Legacy Business_Config_Master is migration/history evidence, not an operational Phase 4 source. Its 14 historical MAPPED entries remain denied unless a later explicit owner decision reopens it.
- The exact 49 canonical headers (29 + 20) are to be represented in a new Crosswalk slice, initially all OPEN / Read=false / Write=false. ACTIVE Data_Dictionary status does not itself grant permission. External-AI access is separate from source-read permission.
- Registry projections are three separate contracts (Business Config, Outbound Line, Message Template), not implicit Crosswalk mappings.

This design decision supersedes the earlier “await owner confirmation whether to use the two named tabs” wording. It does **not** authorize live Sheet edits, Crosswalk permission changes, Registry writes, workflow activation, Provider I/O or SMS.ir calls. Google Sheets DNS failure still blocks fresh live re-read; the existing workbook remains a stored snapshot only.

Detailed contract: [PHASE4_BUSINESS_SOURCE_GOVERNANCE_CONTRACT_V1_2026-11-13.md](PHASE4_BUSINESS_SOURCE_GOVERNANCE_CONTRACT_V1_2026-11-13.md).


## Phase 1 alignment correction — 2026-11-13

A stricter re-read of Phase 1 specifications 109, 111 and 115 refined the earlier wording. Phase 1's logical configuration source candidate was Business_Config_Master; the old Business_Profile Key/Value tab's authority was unresolved, and its ten-key parity review treated it as a read-only legacy projection for that limited comparison. Therefore Phase 4 must not imply that the old Business_Profile tab has already been migrated into the 29-field profile schema or that Pilot_Business_Config is already a verified live successor source.

The common permission policy for both Phase 4 tabs remains exactly the same. The domain split is an intended target design only: Business_Profile for profile facts; Pilot_Business_Config as the normalized successor target for Business_Config_Master configuration. No dual source, dual writer or automatic fallback is allowed. A source is not released until live bindings and the Phase 1-to-Phase 4 cutover are verified.

The 49-field inventory is now explicitly a staging list derived from the 2026-11-08 Data_Dictionary snapshot, not a live physical Crosswalk. Current live headers, source workbook IDs, column positions and Business_ID row counts remain unknown because the 2026-11-13 Google Sheets probes failed at DNS. All candidate permissions remain denied.

See:
- [Corrected governance contract v1.1](PHASE4_BUSINESS_SOURCE_GOVERNANCE_CONTRACT_V1_1_2026-11-13.md)
- [49-field staging and authority matrix](PHASE4_BUSINESS_FIELD_AUTHORITY_MATRIX_DRAFT_2026-11-13.md)

No Sheets/Crosswalk/Registry/workflow changes or provider calls were made by this correction.
