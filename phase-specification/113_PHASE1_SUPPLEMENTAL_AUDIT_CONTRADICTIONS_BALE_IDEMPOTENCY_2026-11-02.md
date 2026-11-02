# Phase 1 — reconciliation of supplemental CRM audit and Bale transport evidence (2026-11-02)

**Status:** OWNER-REPORTED SUPPLEMENTAL AUDIT RECONCILIATION / DESIGN UPDATE  
**Scope:** Phase 1 fast customer state only. Phase 2 and Phase 4 remain excluded.  
**Physical changes:** None. No Sheet writes, no main workflow execution, no live provider sends, no activation/publication.

## 1. Evidence that can be retained from the supplemental report

- All four selected CSV exports were read with `csv.reader`; the reported header/data widths were consistent: Customer_State 58 headers/1 data row; CRM_Final 49/6; Business_Config_Master 20/1; Business_Profile 2/10. No field-width mismatch was reported.
- CRM_Final: six nonempty User_ID values/one unique, six unique Turn_IDs, six unique Inbound_Message_IDs, rows in Created_At ascending physical order. Created_At equals Last_Message_At per corresponding row. Last_Response_At changes by row. Memory_Version in AP has six distinct values and increases one per row.
- Business_Profile's code output lists ten keys, reports ten unique and zero blanks/duplicates, and reports the matching key list has ten entries while only_bp_keys is empty. This is direct code output; the later prose summary conflicts with it and must not replace it without rerun.
- Customer_State BE (header Opt_Out) was reported equal to Customer_State AW (header Last_Response_At). This suggests a legacy header/column misalignment or copied timestamp, not a Boolean Opt_Out.
- Customer_State Automation_State X code output says opt_out is Boolean false and contact_preference is null. BD is Boolean false. The equality check BD vs X.contact_preference is false. These exact code facts conflict with the report's later prose interpretation and must be treated as unresolved.
- CRM_Final column AW (Opt_Out) was reported Boolean false in all six rows. This is only one customer's six historical snapshots, not proof of a generalized consent policy.

## 2. Contradictions / unsupported conclusions in the supplemental report

### Recent_Turns

The visible code/output shows the union of item keys as:
- assistant_response
- created_at
- customer_message
- turn_id

The same output says inbound_message_id list has length zero. Therefore the later statement that all six items contain inbound_message_id, processing_status and response_status is inconsistent with the shown code output.

Other limitations:
- The code did not print the computed complete_items_cnt/incomplete_cnt, even though it calculated them.
- It did not identify any delivery_status, receipt, delivery_confirmed_at, or delivery source field in the displayed item keys.
- The shown direct comparison of fixed slots against items[0:5] reports 0 complete matches and 5 partial matches.
- The shown comparison against items[1:6] reports matches_last5=0.
- The prose claim that all five fixed slot pairs exactly match items[1:6] contradicts the visible output and is not accepted.
- count=6 matches actual items length, but max_turns=20 is not the Phase 1 target. Canonical target remains max_turns=5.
- Six pairs may be text-complete, but absent inbound identifiers and absent independent delivery evidence mean they are not proven completed/delivered exchanges under the current contract. Preserve as legacy context only; do not promote to confirmed Recent_Turns.

### Opt_Out / Contact_Preference

The code output, not the later explanatory prose, says:
- X.opt_out is Boolean false.
- X.contact_preference is null.
- BD is Boolean false and does not equal X.contact_preference.
- BE is a timestamp and equals Customer_State AW (the duplicated Last_Response_At column), not X.opt_out.
- CRM_Final.AW is Boolean false across the six supplied rows.

Corrected conclusion:
- Customer_State BE is excluded from Opt_Out mapping and treated as a legacy mislabeled/copy timestamp candidate for read-only forensic mapping.
- X.opt_out and CRM_Final.AW are Boolean Opt_Out candidates, but the meaning, authority, update source and consent effect are not proven by one customer fixture. No send permission or suppression policy may rely on them yet.
- BD and X.contact_preference are not reconciled. Contact preference remains unknown/ambiguous and is not consent.

### Business_Profile

The code output lists ten lowercase keys that all match Business_Config_Master headers; it reports 10 matching keys and no BP-only keys. Later prose lists a different set of keys, says 7 overlap and introduces names not present in the printed code output. Do not use that prose as evidence.

Current recommendation: Business_Config_Master remains canonical config source; Business_Profile is treated as a redundant/legacy simple projection unless value-level parity testing shows a reason to preserve a read-only compatibility view. No deletion/merge.

### CSV "strict" validation

The visible code calls `csv.reader(f)` without `strict=True`; it also sets parse_errors=0 and dropped_rows=0 as constants. The field-width check is useful, but parser syntax errors were not actually audited in strict mode. Do not report strict CSV syntax validation as complete until a strict=True pass counts actual csv.Error exceptions and records reader.line_num. No raw values should be output.

### Snapshot classification

The code labels some changing columns as snapshot candidates using a hard-coded header list. Distinct-counts establish whether values varied across the six rows, not whether a field is semantically event or snapshot. Treat the classification as provisional and inspect column-specific business meaning / producer logic before mapping.

## 3. Bale official Bot API evidence and design implications

Official documentation: https://docs.bale.ai/

The documented Message object states:
- Chat.id is the unique identifier of the conversation.
- Message.message_id is unique within that conversation.
- The successful sendMessage method returns the sent Message object.

The documented Bot API Update list shown for incoming events includes message, edited_message, callback_query and pre_checkout_query. The currently reviewed official Bot API pages do not document a client-delivery receipt or recipient-read event for outbound messages. Absence from the currently reviewed Bot API documentation is not proof that no separate Bale business/partner capability exists; it means the current n8n/Bot API integration has not established such a source.

Design consequence:
- Successful sendMessage API response + returned message_id can be recorded as provider_accepted / send_succeeded with provider_message_id.
- It must not be mapped to recipient_delivered or recipient_read.
- Keep Response_Status, provider acceptance, delivery confirmation and read confirmation as independent lifecycle dimensions.
- No Recent_Turns or Last_Response_At delivery policy should be changed based only on provider acknowledgement without explicit owner policy decision.

Official documentation references:
- https://docs.bale.ai/ — sections Message, Chat and sendMessage (Message.message_id is scoped within Chat; sendMessage returns the sent Message).
- The Update type section documents inbound events; the reviewed event list does not show an outbound delivery/read receipt event.

## 4. Corrected idempotency scope

The previous synthetic candidate key using Platform_User_ID + Inbound_Message_ID was too weak as a universal provider event key.

For Bale, because Message.message_id is unique within Chat:
- `Idempotency_Key = Business_ID + Channel + Channel_Account_ID + Conversation_ID + Inbound_Message_ID`
- For Bale, Conversation_ID is sourced from the trusted provider Chat.id.
- Platform_User_ID remains part of the separate customer identity resolution contract:
  `Business_ID + Channel + Channel_Account_ID + Platform_User_ID -> Customer_ID`
- Do not use message text as an idempotency key.
- Do not substitute platform user identity for conversation identity. In group contexts, sender identity and conversation identity are distinct.

## 5. Candidate harness update — v0.3

Workflow: Phase 1 — Essential State Extractor / Merge — Synthetic No-I/O Harness  
ID: bYak3Vn29dUg1oUA  
Current version: 875c67b2-3da5-48af-a927-145c7deae072  
Execution: 3834  
Result: 26/26 cases, 67/67 assertions PASS_CANDIDATE  
Status: inactive; activeVersionId null; two nodes (Manual Trigger + Code); no credentials; no Sheet/API/provider calls; no main workflow connection.

Additional refinements:
- inbound event idempotency includes Business_ID + Channel + Channel_Account_ID + Conversation_ID + Inbound_Message_ID.
- delivery callback idempotency is scoped to that inbound event plus delivery event ID.
- Recent_Turns import/eligibility now requires Turn_ID, Conversation_ID, Inbound_Message_ID, both message texts and authoritative delivery receipt + timestamp + source reference.
- Legacy Recent_Turns rows without this proof are excluded from the canonical confirmed window.
- New tests cover same provider message_id across different conversations and same delivery event ID across different conversations.

This remains a deterministic merge/lifecycle candidate using synthetic deltas. It does not test live LLM extraction, real Bale delivery receipts, physical Sheet mapping, provider delivery/read callbacks, atomic concurrency or production readiness. Do not add these assertions to the accepted Response Builder suite.

## 6. Remaining questions / gates

1. Gemini must rerun the contradictory Recent_Turns/fixed-slot comparison using equality checks or in-memory hashes only; output only aggregate counts and tested alignment direction.
2. Gemini must confirm the key list and value-level aggregate parity between Business_Profile and Business_Config_Master without printing values.
3. Gemini must run the CSV parser with `csv.reader(..., strict=True)` and actual exception counting; current row-width results can remain.
4. The owner must eventually decide whether a provider API send acknowledgement is sufficient for a "complete exchange" in the five-turn conversational memory, while still keeping recipient delivery/read as unknown. Until then, the strict delivered-only policy remains unchanged.
5. Determine whether the Bale integration in use is standard Bot API or a separate business/partner API, and whether that API has any authoritative outgoing delivery/read callback. Do not perform a live test yet.
6. Continue to resolve a concurrency-safe persistence strategy. Sheets version columns alone are not atomic compare-and-set.

## 7. Scope and safety

- Phase 1 only. Phase 2 and Phase 4 excluded.
- Keep main bale_crm 2 inactive/unpublished and unexecuted.
- No real send/receive, no Sheet writes, no column/tab changes, no physical migration.
- No production implementation or completion claim until extraction output validation, physical mapping, persistence/serialization, and acceptance tests are complete.
