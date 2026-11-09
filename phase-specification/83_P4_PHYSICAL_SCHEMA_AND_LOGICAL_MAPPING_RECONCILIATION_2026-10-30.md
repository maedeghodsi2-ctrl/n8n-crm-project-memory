# P4 physical schema and logical mapping reconciliation — 2026-10-30

**Status:** ordered header inventory received and reconciled for the two supplied CSV exports. Logical field mapping is accepted where supported; ambiguous duplicate semantics and identity/source ownership are explicitly preserved as unresolved. No live Google Sheet or n8n workflow was modified.

**Evidence:** owner-supplied CSV header and one-row sample output, cross-checked against read-only workflow/source findings 42, source crosswalk 43, and contract evidence 79 and 81.

## 1. Decision summary

1. The supplied CSV header output explicitly enumerates all 58 physical positions of Customer_State and all 49 positions of CRM_Final. This closes the ordered-header inventory gap for these two exported CSVs.
2. It does not establish live workbook identity, nor does it prove all rows have the same value types/semantics. The sample values shown are from one row only.
3. Customer_State duplicate headers can be safely addressed by physical column position in a positional adapter. They must not be collapsed into a single object property keyed only by header text.
4. AD has physical header Memory_Version but the shown value is a service label (تعویض روغن). Treat it as a mislabeled/unmapped raw column with a candidate meaning of last-service label; do not use it as a memory version.
5. The later-looking columns AG:AI, AV:AZ and AX contain distinct values or later timestamps than their earlier counterparts, but a one-row sample does not prove write precedence. Preserve both copies and expose separate logical keys until a reviewed consumer contract chooses one.
6. The four-part customer identity key is a valid target contract, but neither supplied original CSV header list contains Business_ID, Channel, Channel_Account_ID or canonical Customer_ID. TEST/V2 identity maps remain fixtures/proposals, not an approved operational identity master.
7. No new Sheet, tab, identity map, report tab or physical migration is approved by this document.

## 2. Entity/source decision — evidence-qualified

| Entity | Current physical source | Classification now | What this means / remaining constraint |
|---|---|---|---|
| Business configuration | Business_Config_Master | CURRENT_CONFIG_SOURCE_IN_INSPECTED_GRAPH | The inspected main draft reads this tab, but its field headers/active-row selection and exact Business_ID resolution must be verified. Existing first-row behavior is not a safe tenant resolver. |
| Business Profile key/value metadata | Business Profile | PROTECTED_LEGACY_SOURCE / USAGE_UNKNOWN | The supplied Gemini report labels it approved, but read-only graph finding 42 says the inspected main path reads Business_Config_Master, not Business Profile. Keep it protected; do not call it an active operational source until a consumer is demonstrated. |
| CRM interaction/history | CRM_Final | EXISTING_CRM_HISTORY_SOURCE_WITH_SNAPSHOTS | The inspected CRM Lookup reads it, filtered by User_ID only. Each row has Turn_ID, Inbound_Message_ID, inbound text, assistant response and created timestamp, but the same row also carries profile, analytical, purchase/service and memory snapshots. It is not a clean event-only ledger. |
| Current customer state/memory | Customer_State | EXISTING_STATE_SOURCE_CANDIDATE | Main draft reads it, but lookup is User_ID-only with first-match behavior and duplicated headers. Do not use as a safe multi-business canonical store until scope and duplicate-column mapping are implemented. |
| Product catalogue | product | EXISTING_CATALOG_SOURCE_CANDIDATE | Retain as source candidate. The index is derived; this CSV/header report alone does not prove source freshness, ingestion ownership or exact field mapping. |
| Service catalogue | Services | EXISTING_CATALOG_SOURCE_CANDIDATE | Retain as source candidate. Active source freshness and exact field mapping are not established by this report. |
| Customer identity bridge | No approved original tab | PROPOSED_NOT_IMPLEMENTED | TEST_Channel_Identity_Map and V2_Identity_Map are fixtures/proposals only. Do not create a new tab as part of this pass. |
| Purchase transactions | No proven authoritative transaction tab | PROPOSED_NOT_IMPLEMENTED | CRM_Final and Customer_State contain snapshots; TEST_Purchase_History is not operational truth. |
| Conversation event log | No original Conversation_Log established | PROPOSED_NOT_IMPLEMENTED | TEST_Conversation_Log is a fixture. CRM_Final is the current inspected interaction/history source but is mixed with snapshots. |

### Source-of-truth rule

"Current tab used by an inspected workflow" is not equivalent to "fully authoritative generic-business master." Keep the original six tabs protected, but retain the distinctions above. The supplied Gemini APPROVED_SOURCE labels for Business Profile, identity and purchases are not adopted as operational approval where prior graph evidence contradicts or does not establish them.

## 3. Customer_State — exact 58-position map

The physical names below reproduce the supplied ordered CSV header list. Logical names are adapter keys, not instructions to rename sheet headers. For ambiguous duplicates, use the physical column key exactly and preserve the raw value.

| # | Column | Physical header | Logical adapter key | Semantic / adapter rule |
|---:|---|---|---|---|
| 1 | A | User_ID | legacy_user_id | Legacy platform/user identifier; not globally unique across businesses. |
| 2 | B | Username | username | Profile/display label. |
| 3 | C | User_Profile | user_profile_desc | Free-text profile description. |
| 4 | D | Created_At | state_created_at | Record creation timestamp. |
| 5 | E | Updated_At | updated_at_col_E | Populated in sample; primary update-time candidate. |
| 6 | F | Profile | profile_json | Structured profile object. |
| 7 | G | Facts | facts_json | Structured extracted facts with provenance required. |
| 8 | H | Preferences | preferences_json | Structured preferences; keep explicit facts distinct from inference. |
| 9 | I | Needs | needs_json | Needs list. |
| 10 | J | Pain_Points | pain_points_json | Pain-points list. |
| 11 | K | Complaints | complaints_json | Complaint object/list; validate shape. |
| 12 | L | Current_State | current_state_json | Current intent/state object. |
| 13 | M | Purchase_History | purchase_history_snapshot_json | Snapshot, not authoritative transaction ledger. |
| 14 | N | Service_History | service_history_snapshot_json | Snapshot, not authoritative service-event ledger. |
| 15 | O | Active_Cases | active_cases_json | Active cases list. |
| 16 | P | Recent_Turns | recent_turns_json | Structured recent-turn source candidate; adapter applies five previous completed exchanges and keeps current inbound separate. Do not inherit max_turns=20 as project policy. |
| 17 | Q | Conversation_Summary | conversation_summary_col_Q | Preserve first physical summary independently; no merge by duplicate name. |
| 18 | R | Memory_Summary | memory_summary_col_R | Preserve first physical memory summary independently. |
| 19 | S | Customer_Insights | customer_insights_col_S | Preserve first physical insight independently. |
| 20 | T | Open_Questions | open_questions_json | Unresolved customer questions. |
| 21 | U | Priority_Signals | priority_signals_json | Priority signals object. |
| 22 | V | Buying_Signals | buying_signals_json | Buying signals list. |
| 23 | W | Risk_Flags | risk_flags_json | Risk flags list. |
| 24 | X | Automation_State | automation_state_json | Automation/follow-up state object. |
| 25 | Y | Last_Message_At | last_message_at_col_Y | Earlier timestamp copy; preserve as legacy candidate. |
| 26 | Z | Last_Response_At | last_response_at_col_Z | Earlier timestamp copy; preserve as legacy candidate. |
| 27 | AA | Processing_Status | processing_status_col_AA | Earlier status copy; sample completed. |
| 28 | AB | Response_Status | response_status_col_AB | Earlier response-status copy; sample sent. Do not equate sent with external delivery acknowledgement. |
| 29 | AC | Memory_Version | memory_version_col_AC | Numeric sample 1; legacy/version candidate, not merged with AX. |
| 30 | AD | Memory_Version | raw_col_AD_mislabeled | Header conflicts with sample value (service label). Candidate meaning: last_service_label; semantic approval still required. Never parse as Memory_Version by header text. |
| 31 | AE | Frequent_Services | frequent_services_json | Frequent-service list. |
| 32 | AF | Conversation_Count | conversation_count | Count field; exact unit (turns vs conversations) needs contract confirmation. |
| 33 | AG | Conversation_Summary | conversation_summary_col_AG | Distinct second physical summary; later/current candidate, but precedence not proven. |
| 34 | AH | Memory_Summary | memory_summary_col_AH | Distinct second physical memory summary; later/current candidate, but precedence not proven. |
| 35 | AI | Customer_Insights | customer_insights_col_AI | Distinct second physical insight; later/current candidate, but precedence not proven. |
| 36 | AJ | Recent_Customer_Message_1 | recent_customer_message_1 | Fixed-window customer message slot 1. |
| 37 | AK | Recent_Customer_Message_2 | recent_customer_message_2 | Fixed-window customer message slot 2. |
| 38 | AL | Recent_Customer_Message_3 | recent_customer_message_3 | Fixed-window customer message slot 3. |
| 39 | AM | Recent_Customer_Message_4 | recent_customer_message_4 | Fixed-window customer message slot 4. |
| 40 | AN | Recent_Customer_Message_5 | recent_customer_message_5 | Fixed-window customer message slot 5. |
| 41 | AO | Recent_Assistant_Response_1 | recent_assistant_response_1 | Paired assistant response slot 1. |
| 42 | AP | Recent_Assistant_Response_2 | recent_assistant_response_2 | Paired assistant response slot 2. |
| 43 | AQ | Recent_Assistant_Response_3 | recent_assistant_response_3 | Paired assistant response slot 3. |
| 44 | AR | Recent_Assistant_Response_4 | recent_assistant_response_4 | Paired assistant response slot 4. |
| 45 | AS | Recent_Assistant_Response_5 | recent_assistant_response_5 | Paired assistant response slot 5. |
| 46 | AT | Last_Turn_ID | last_turn_id | Last-turn identifier candidate. |
| 47 | AU | Last_Message_ID | last_message_id | Last-message identifier candidate. |
| 48 | AV | Last_Message_At | last_message_at_col_AV | Later timestamp copy (sample 2026-09-01); candidate current value, but precedence needs writer/read-path confirmation. |
| 49 | AW | Last_Response_At | last_response_at_col_AW | Later timestamp copy; candidate current value, but precedence needs writer/read-path confirmation. |
| 50 | AX | Memory_Version | memory_version_col_AX | Numeric sample 6; later/current version candidate, not merged with AC. |
| 51 | AY | Processing_Status | processing_status_col_AY | Second status copy (sample completed); candidate current copy. |
| 52 | AZ | Response_Status | response_status_col_AZ | Second response-status copy (sample sent); candidate current copy, not delivery receipt proof. |
| 53 | BA | Followup_State | followup_state | Follow-up state. |
| 54 | BB | Next_Followup_At | next_followup_at | Next follow-up timestamp/empty. |
| 55 | BC | Last_Followup_At | last_followup_at | Last follow-up timestamp/empty. |
| 56 | BD | Contact_Preference | contact_preference_raw | Sample false; retain raw boolean-like value until semantics (allowed/preferred channel/consent) are defined. |
| 57 | BE | Opt_Out | opt_out_raw | Sample is a timestamp, not a boolean. Preserve raw value; do not silently cast to boolean or timestamp. Requires decision on opt-out flag vs opt-out time. |
| 58 | BF | Updated_At | updated_at_col_BF | Blank in sample; duplicate update-time copy. Preserve but do not write until a consumer contract selects it. |

### Customer_State mapping and write rules

- Read the sheet as an ordered A:BF value matrix and construct explicit keys from physical positions. Do not first convert the row to a JSON object keyed by header text; repeated headers can collide/overwrite.
- For any write, use explicit physical ranges/column positions. Do not write by duplicate header name.
- Preserve both Q/AG, R/AH, S/AI, Y/AV, Z/AW, AA/AY, AB/AZ and AC/AX until a version/precedence contract is verified. The sample suggests the later block is more recent for timestamps/status/version, but does not prove all-row or workflow write precedence.
- Treat AD as a mislabeled field with candidate last-service semantics. Do not map it to memory version or overwrite it.
- E is the populated Updated_At candidate; BF is blank in the sample. Do not merge them.
- BD/BE need a clear consent/opt-out semantic contract. A timestamp under Opt_Out is not a safe boolean.
- T-426's accepted contract supports memory rollover semantics in-memory; it does not prove physical write-back to these columns.

## 4. CRM_Final — exact 49-position map

The following is the exact ordered header sequence shown in the owner-supplied CSV output. Logical names remain adapter keys; no source sheet header is changed.

| # | Column | Physical header | Logical adapter key | Role |
|---:|---|---|---|---|
| 1 | A | User_ID | legacy_user_id | Legacy identity; not tenant-unique. |
| 2 | B | Turn_ID | turn_id | Conversation-turn key. |
| 3 | C | Inbound_Message_ID | inbound_message_id | Inbound event/message key. |
| 4 | D | Created_At | created_at | Row/interaction timestamp. |
| 5 | E | Customer_Message | customer_message | Inbound text. |
| 6 | F | Assistant_Response | assistant_response | Assistant output text. |
| 7 | G | Username | username | Profile label. |
| 8 | H | User_Profile | user_profile_desc | Profile description. |
| 9 | I | Age | age | Profile attribute. |
| 10 | J | Gender | gender | Profile attribute. |
| 11 | K | City | city | Profile attribute. |
| 12 | L | Intent | intent | Per-turn analytical classification. |
| 13 | M | Customer_Stage | customer_stage | Customer-stage snapshot/classification. |
| 14 | N | Interest_Level | interest_level | Interest classification. |
| 15 | O | Objection | objection | Objection snapshot. |
| 16 | P | Satisfaction_Level | satisfaction_level | Satisfaction classification. |
| 17 | Q | Needs | needs | Needs snapshot/list. |
| 18 | R | Pain_Points | pain_points | Pain-point snapshot/list. |
| 19 | S | Complaints | complaints | Complaint snapshot/list. |
| 20 | T | Complaint_Status | complaint_status | Complaint status snapshot. |
| 21 | U | Preferences | preferences | Preference snapshot/object. |
| 22 | V | Likes | likes | Likes snapshot/list. |
| 23 | W | Dislikes | dislikes | Dislikes snapshot/list. |
| 24 | X | Open_Questions | open_questions | Open-question snapshot/list. |
| 25 | Y | Priority_Signals | priority_signals | Priority signal snapshot. |
| 26 | Z | Buying_Signals | buying_signals | Buying signal snapshot. |
| 27 | AA | Purchase_Count | purchase_count_snapshot | Snapshot only; not transaction ledger. |
| 28 | AB | Last_Purchase_Date | last_purchase_date_snapshot | Snapshot only. |
| 29 | AC | Last_Purchase | last_purchase_snapshot | Snapshot only. |
| 30 | AD | Favorite_Products | favorite_products_snapshot | Snapshot/list. |
| 31 | AE | Favorite_Categories | favorite_categories_snapshot | Snapshot/list. |
| 32 | AF | Service_Count | service_count_snapshot | Snapshot only. |
| 33 | AG | Last_Service_Date | last_service_date_snapshot | Snapshot only. |
| 34 | AH | Last_Service | last_service_snapshot | Snapshot only. |
| 35 | AI | Frequent_Services | frequent_services_snapshot | Snapshot/list. |
| 36 | AJ | Risk_Flags | risk_flags | Risk snapshot/list. |
| 37 | AK | Conversation_Summary | conversation_summary_snapshot | Summary snapshot. |
| 38 | AL | Memory_Summary | memory_summary_snapshot | Summary snapshot. |
| 39 | AM | Customer_Insights | customer_insights_snapshot | Inferred/analytical snapshot; retain provenance. |
| 40 | AN | Last_Message_At | last_message_at | Timestamp associated with interaction record; exact update semantics to confirm. |
| 41 | AO | Last_Response_At | last_response_at | Timestamp associated with response record. |
| 42 | AP | Memory_Version | memory_version | Version marker; update lifecycle needs write contract. |
| 43 | AQ | Processing_Status | processing_status | Processing state. |
| 44 | AR | Response_Status | response_status | Application response status; sent is not independent channel delivery receipt. |
| 45 | AS | Followup_State | followup_state | Follow-up state snapshot. |
| 46 | AT | Next_Followup_At | next_followup_at | Follow-up time. |
| 47 | AU | Last_Followup_At | last_followup_at | Follow-up time. |
| 48 | AV | Contact_Preference | contact_preference | Contact preference; exact consent/channel semantics need definition. |
| 49 | AW | Opt_Out | opt_out_raw | Sample false; preserve explicit opt-out as hard constraint. |

### CRM_Final interpretation

CRM_Final is a mixed interaction-history + customer snapshot table. A row has event-like fields (Turn_ID, Inbound_Message_ID, Created_At, Customer_Message, Assistant_Response), while profile, needs, purchase/service, preference, memory and lifecycle fields are repeated snapshots/analysis. It is therefore not a normalized event ledger and does not prove a complete transaction history.

A stable event identity should include approved business/customer scope plus message/turn identifiers; the existing 49 columns do not contain Business_ID, Channel, Channel_Account_ID or canonical Customer_ID. Do not infer these from User_ID or Username.

## 5. n8n data contract — implementation target

### Identity and scope

Target identity key:
Business_ID + Channel + Channel_Account_ID + Platform_User_ID -> Customer_ID.

However, the supplied original CSV headers do not contain these fields, and no approved original identity-map tab is established. TEST_Channel_Identity_Map and V2_Identity_Map are fixtures/proposals only. This bridge is not physically implemented.

Required outcomes:
- ACCEPTED: all required identity inputs resolve to exactly one active canonical Customer_ID.
- REJECTED_MISSING_BUSINESS: trusted Business_ID is absent.
- REJECTED_MISSING_CUSTOMER: platform identity/customer resolution input is absent.
- REJECTED_AMBIGUOUS: multiple/conflicting mappings where uniqueness requires exactly one; distinguish missing from multiple.
- REJECTED_INVALID_IDENTITY: malformed or inconsistent identifier/scope.
Never select the first row as a fallback. Do not add an identity-map Sheet in this pass.

### Provenance and value authority

- Each accepted fact/preference must carry source reference, observation time, authority (EXPLICIT, SNAPSHOT, INFERRED) and supersession/version metadata where relevant.
- CRM_Final purchase/service fields and Customer_State purchase/service JSON are snapshots. They are not authoritative transaction/event ledgers.
- Customer_Insights and analytical signals are inferences unless backed by explicit source records.
- Response_Status values such as sent/completed are not a channel receipt unless a delivery acknowledgment source proves it.
- Product/Service source rows and index freshness must be distinguished; Qdrant is a derived retrieval index, not the master record.

### Read/write projection

- Read original Customer_State rows positionally into a canonical adapter object with unique logical keys. Keep raw physical values for ambiguous columns.
- Use exact scope filtering and verify the resolved Business_ID/Customer_ID after retrieval. The inspected graph's User_ID-only first-match state and CRM lookup is not accepted for multi-business use.
- Do not write to a duplicate-header sheet by a JSON key map. For any later approved write path, address exact physical columns/ranges and verify the row key/version before updating.
- Use the project baseline of five previous completed exchanges plus the current inbound separately. Do not let the sheet's legacy Recent_Turns.max_turns=20 silently override this.
- Persistence requires idempotency key, version/conflict policy, source provenance, explicit delivery acknowledgement semantics, and read-after-write verification. None is proved by the supplied header report or the in-memory T-426 contract.

## 6. Cleanup decision

| Tab group | Decision | Rationale |
|---|---|---|
| Six original tabs | KEEP_PROTECTED | Existing operational/legacy assets; some are current graph sources, some have unresolved role. |
| TEST_* fixtures | KEEP_TEST_FIXTURE | Retain contract/regression evidence until equivalent fixtures are safely archived in version control. |
| TEST_Adapter_V1_* fixtures | KEEP_TEST_FIXTURE | Useful adapter validation fixtures; no deletion evidence. |
| V2 candidate schemas/data | ARCHIVE_CANDIDATE_AFTER_OWNER_APPROVAL | Not production truth, but may still contain useful test fixtures/crosswalk material. Do not delete now. |
| V2_FIELD_DICTIONARY_FA / V2_SCHEMA_AUDIT_FA | KEEP_REFERENCE | Reference/audit material; retain. |
| Any unknown/unlisted tab | UNKNOWN | No action absent evidence. |

No tab, row, header or spreadsheet is to be deleted, renamed, moved, hidden, cleared or migrated by this document.

## 7. P4 close criteria and handoff

### Closed by this evidence

- Ordered header inventory for Customer_State: 58/58 positions supplied.
- Ordered header inventory for CRM_Final: 49/49 positions supplied.
- Physical-column-based adapter strategy: accepted as safe approach for duplicate headers.
- Distinction between CRM_Final interaction fields and snapshot fields: documented.
- Cleanup decision: no deletion; preserve original and test/reference assets.

### Still open before P4 can be called fully complete

1. Resolve AD's actual semantic field name (candidate last-service label), plus BD/BE consent/opt-out types.
2. Select explicit read/write precedence for duplicate summary/status/timestamp/version columns based on actual consumer and writer contract, not sample ordering alone.
3. Confirm physical Business_Config_Master headers and exact-one-active-business selection; Business Profile remains protected legacy/unknown usage.
4. Approve identity bridge ownership and canonical key. Current original tables lack the required four-part identity fields.
5. Approve source ownership/freshness and provenance contracts for product/service and CRM/state history.

These are bounded decisions, not a reason to repeat broad spreadsheet inventory. No new Gemini audit, new tab, or report sheet is required to proceed with isolated adapter/caller design. Any item that cannot be resolved from existing evidence remains explicitly blocked rather than guessed.

## Result

- Ordered schema inventory: PASS for supplied CSV exports (58 + 49 headers).
- Full source-of-truth approval: PARTIAL.
- Customer_State logical map: PARTIAL; exact physical positions known, AD/BD/BE semantics and duplicate precedence remain open.
- CRM_Final map: PASS for ordered headers and event-vs-snapshot classification; tenant identity scope remains absent.
- Identity bridge: BLOCKED on approved physical owner/source.
- Cleanup: no deletion; V2 is archive candidate only after owner approval and fixture-retention check.
- Live Sheet write/read behavior, main workflow integration and production persistence: NOT TESTED.


## Phase 1 legacy-column ambiguity resolution — 2026-11-09

See the full working contract in [PHASE1_CUSTOMER_STATE_LEGACY_COLUMN_RESOLUTION_2026-11-09.md](../PHASE1_CUSTOMER_STATE_LEGACY_COLUMN_RESOLUTION_2026-11-09.md). This addendum supersedes open-ended requests to infer a global first/last-column winner from the limited sample.

- No duplicate column is written. Original Customer_State and CRM_Final are read-only legacy tabs; PostgreSQL is the new operational write source after migration gates.
- Nine duplicate pairs are handled deterministically: text/status pairs use equal-or-single fallback; conflicting values remain raw and are quarantined; timestamps use the latest valid timestamp; AC/AX are preserved and maximum numeric value is recorded only as a legacy counter, never as State_Version.
- AD is raw/unmapped (sample is a service label, not Memory_Version). BD false is not consent/permission. BE is not Opt_Out: the later audit says it equals AW Last_Response_At in the inspected sample; treat it as a possible timestamp alias only when equal to AW, otherwise raw/unclassified.
- Automation_State.opt_out and Automation_State.contact_preference are distinct typed fields. Missing opt_out is unknown; proactive send is blocked under unknown consent. BD/BE do not overwrite the JSON state.
- Main workflow inspection found only a first-match Customer_State read by User_ID; no active workflow writer exists to establish physical write precedence. The main workflow is inactive. Do not infer writer behavior from synthetic T-451/T-427 fixtures.
- CRM_Final remains historical/read-only, not the event ledger. PostgreSQL inbound_messages/customer_state_events/outbound_outbox are the operational event and delivery sources.
- Local deterministic contract checks: 14/14 passed. These are not a live all-row sheet read and do not silently change frozen Spec 119 C01/C02/C04 execution statuses.