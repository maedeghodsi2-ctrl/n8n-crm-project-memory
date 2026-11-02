
# گزارش ممیزی فیزیکی ورودی و تثبیت تصمیم‌های موقت Phase 1 — 2026-11-02

**وضعیت:** OWNER-REPORTED AUDIT + STATIC WORKFLOW READ-BACK / DESIGN DECISIONS  
**دامنه:** Phase 1 Essential State Extractor و fast Customer_State update  
**خارج از دامنه:** Phase 2 full-history/deep analysis و Phase 4  
**اقدام فیزیکی:** هیچ Sheet یا workflow تغییر نکرده؛ هیچ workflow اجرا نشده؛ هیچ CRM/Sheets write انجام نشده است.

## 1. شواهد ورودی از گزارش مالک/Gemini

گزارش owner-provided روی 35 فایل CSV با الگوی Bale_CRM_Test_*.csv تهیه شده است. inventory گزارش‌شده:

- 6 original/operational: Business_Config_Master (1 row, 20 cols), Business_Profile (10, 2), CRM_Final (6, 49), Customer_State (1, 58), Services (50, 11), product (20, 8).
- 13 V2, 9 TEST, 5 Adapter V1, 2 schema/audit documentation.
- Business_Config_Master یک config row و یک business_id nonblank گزارش شده؛ config_status دقیقاً active گزارش شده؛ پنج config JSON object معتبر گزارش شده.
- Customer_State فقط یک data row دارد؛ CRM_Final شش data row دارد که در گزارش به یک User_ID مشترک نسبت داده شده‌اند.
- Customer_State duplicate header groups: Q/AG Conversation_Summary, R/AH Memory_Summary, S/AI Customer_Insights, Y/AV Last_Message_At, Z/AW Last_Response_At, AA/AY Processing_Status, AB/AZ Response_Status, AC/AD/AX Memory_Version, E/BF Updated_At.
- گزارش owner identifies AD as a service-label value despite duplicate Memory_Version header; no mapping to version allowed.
- Customer_State BD Contact_Preference typed Boolean; BE Opt_Out typed timestamp. Automation_State X also contains opt_out and contact_preference keys. The semantic relationship among X/BD/BE remains unresolved.
- Customer_State P Recent_Turns is a JSON object with reported count=6 and max_turns=20. Actual items length, item completeness and delivery evidence were not reported. AJ:AN and AO:AS fixed slots are all populated as five pairs.
- CRM_Final A:F are populated across six rows. Current fields include User_ID, Turn_ID, Inbound_Message_ID, Created_At, Customer_Message and Assistant_Response. The tab also carries repeated customer snapshots. No explicit Business_ID, Customer_ID, Channel, Channel_Account_ID, Platform_User_ID, Conversation_ID, Idempotency_Key, Delivery_Status, Delivery_Receipt_ID, Extraction_Delta or State_Version_Before/After headers were reported.
- CRM_Final Response_Status is reported as sent in all six rows; Processing_Status completed in all six rows. These values do not establish delivery to the end user.
- Business_Profile is key/value with 10 data rows. Its overlap and authority relative to Business_Config_Master have not been analyzed.

## 2. Limitations in the submitted audit method

The report is useful for physical discovery but does not yet justify a write mapping or generalization.

1. The CSV header was first read with raw first-line split(','). This is not a valid general CSV parser for quoted delimiters. Use csv.reader or pandas header parsing with strict validation.
2. pandas read_csv used on_bad_lines='skip'. Any skipped malformed rows are invisible in the printed data_rows unless separately counted. Re-audit with strict parsing and explicit width/error counts.
3. Main schema types were inferred from the first non-empty cell only, not full-column distributions. The JSON one-row Customer_State sample is useful but says nothing about consistency across future rows.
4. formula_cnt was hardcoded to zero and hidden/protected state was filled with a generic label. CSV exports cannot verify formulas, hidden state, protections, validations or named ranges. These must remain UNKNOWN unless checked in the live workbook UI/API.
5. Recent_Turns JSON was classified as an object but items[] was not enumerated in the shown script. count=6 and max_turns=20 do not establish actual item count or completeness.
6. CRM_Final Turn_ID / Inbound_Message_ID unique and duplicate counts were not fully reported in the output. Row-level event ordering and snapshot-field variation across six records also remain unknown.
7. A single Customer_State row and six CRM_Final rows for one User_ID cannot validate uniqueness, cross-tenant isolation, multi-channel identity or concurrency.

## 3. Additional static n8n evidence (read-only)

Main workflow bale_crm 2:
- ID 5JoiNHqrA5YFLnYS; version 65ad1952-07cc-4bc5-8c46-d093f8be3237; 70 nodes; inactive; activeVersionId=null.
- Identify Business hardcodes trusted deployment scope A001.
- Load Customer State reads Bale_CRM_Test / Customer_State filtering on User_ID and returnFirstMatch=true.
- No Customer_State writer path is present in the reviewed graph.
- Response Writer Agent -> Response Guard; Response Guard has no outgoing main edge.
- No real workflow execution or external I/O occurred.

Subworkflow CRM Lookup:
- ID gYngKOS3UiiGj9l2; version 3c6909b5-dba0-4b9f-989d-1d3c23d31f9c; 4 nodes; inactive/unpublished.
- Load CRM Records reads Bale_CRM_Test / CRM_Final filtered only by User_ID.
- Prepare CRM Lookup requires user_id and does not enforce Business_ID/Channel/Channel_Account_ID.
- Parse CRM Results returns all nonempty rows with User_ID as customers; no canonical identity scoping or event de-duplication is performed.
- No execution occurred.

## 4. Corrected physical mapping decisions

### Customer_State
- No duplicate header is safe for direct header-name object mapping.
- AD is explicitly excluded from Memory_Version despite its header. The AC/AX conflict is unresolved; do not select either as a write target yet.
- Q/AG and R/AH remain ambiguous. The fact that both are populated and unequal does not reveal source precedence.
- Y/AV and Z/AW are conflicting time snapshots; latest-looking values do not prove semantic authority. No write target selected.
- AA/AY and AB/AZ values agree in the one supplied row but are still duplicated physical fields. No write target until producer/consumer mapping is checked.
- BE is NOT a valid Boolean Opt_Out candidate based on reported timestamp type. X nested opt_out and contact_preference, BD and BE require a semantic/type reconciliation. Do not convert timestamps to consent flags.
- Recent_Turns current shape is not accepted as canonical. Target shape is max_turns=5, with no more than five complete delivered exchanges; current inbound remains separate.

### CRM_Final
- Keep as immutable/legacy-readable history during schema transition. Treat it as a hybrid event + snapshot table, not a clean canonical event ledger.
- Do not use Response_Status=sent as delivery proof.
- Do not write new canonical Conversation_Log records into the legacy 49-column shape until an explicit append/write contract is approved.
- Existing customer snapshot fields may be used only as legacy hints with provenance and not as authoritative purchase/service events.

### Business_Profile and Business_Config_Master
- Business_Config_Master is the current config source candidate with one row and config_status=active in the supplied report. This proves only the observed one-row fixture, not a multi-business resolver.
- Business_Profile (Key/Value) authority, duplication and key overlap against Business_Config_Master remain unresolved.
- Business_Config_Master settings must be scoped by trusted Business_ID. Behaviour toggles are not config lifecycle status.

## 5. Phase 1 logical architecture decision

**Adopt Option B as the target logical architecture; retain Option A only as a legacy compatibility/read adapter. Do not implement either physically yet.**

1. Identity_Map: maps the verified composite channel identity to Customer_ID:
   Business_ID + Channel + Channel_Account_ID + Platform_User_ID -> Customer_ID.
   Cross-channel identities must not merge automatically without verified binding. Customer_ID is scoped to a Business_ID.
2. Conversation_Log: one idempotent logical record per inbound turn. Preserve inbound message and final Guard-approved response. Populate processing/response/delivery/extraction/state-update lifecycle independently. The event remains recoverable if extraction or state persistence fails.
3. Customer_State: one current projection row per Business_ID + Customer_ID; compact and versioned. This is a fast read model, not the complete history.
4. Business_Config_Master: configuration resolver independent from customer state.

The legacy adapter may read original columns by verified physical index, not duplicate header names. It must be read-only until an explicit positional write map is approved.

## 6. Phase 1 lifecycle contract refinement

Keep these dimensions independent:

- Processing_Status: received | processing | completed | failed | retry_pending
- Response_Status: not_prepared | prepared | guard_rejected
- Delivery_Status: not_attempted | pending | provider_accepted | delivered | failed | unknown
- Extraction_Status: not_started | extracted | partial | review_required | failed
- State_Update_Status: not_started | pending | committed | conflict | retry_pending | failed

A provider API acceptance is not necessarily proof that the message reached the user's client. Mark delivered only when the channel provides an explicit delivery confirmation or equivalent authoritative receipt. Do not infer delivery from sent/completed or from existence of an Assistant_Response.

Request part lifecycle must distinguish response preparation from delivery:
- requested
- response_prepared
- answered_delivered
- unresolved
- clarification_required
- deferred

The post-Guard extractor may safely persist customer-reported facts and request state even when delivery is pending/failed/unknown; however it must not mark the request part as answered_delivered. Recent_Turns, Last_Response_At and Last_Delivered_Turn_ID update only after authoritative delivery confirmation. A failed/unknown delivery must not cause a blind duplicate send; it should be reconciled using the provider attempt/message reference before retry.

Inbound receipt may update Last_Message_At and Last_Inbound_Message_ID. Response preparation may store the final Guard-approved response and a replayable state delta. Successful state commit is independent from delivery status and must record State_Version_Before/After.

## 7. Merge and idempotency invariants

- Idempotency is scoped by Business_ID + Channel + Channel_Account_ID + Inbound_Message_ID when a stable provider ID exists. If absent, assign a stable internal event ID once at ingress and persist it before downstream retries. Never hash message text as the sole idempotency key; identical text can be separate legitimate messages.
- State projection is keyed by Business_ID + Customer_ID.
- State update uses expected_state_version; mismatch triggers re-read/re-merge/retry or explicit conflict, never blind overwrite.
- Missing/null/empty is no-op unless an explicit clear operation is present. Preserve numeric 0 and Boolean false.
- Every fact/need/preference/case/interaction carries evidence class and source reference. Inferences remain tentative and cannot overwrite explicit facts/preferences.
- Customer statement about a purchase is customer_reported; an authoritative order record is source_verified.
- Assistant promises do not resolve complaints/cases.
- Extractor/state-writer failure does not discard inbound message or final answer; delta remains replayable.

## 8. Persistence and concurrency decision still open

Google Sheets alone does not provide a database-style unique constraint or atomic compare-and-set guarantee for a read-modify-write Customer_State operation. A version column by itself does not prevent two parallel executions from reading the same version and overwriting one another.

Before physical use, choose and test one of:
- a strictly serialized single-writer queue for all Customer_State updates (simple but limits throughput); or
- a transactional store / lock-capable persistence layer for state and idempotency, with Sheets retained for config/catalog or reporting.

Do not claim that an n8n version check alone provides atomic concurrency safety. A real lock/queue design must be proven in the candidate.

## 9. Next required Gemini read-only audit

Run a bounded supplemental audit only for:
- Recent_Turns.items actual count, item key/type distribution, pair completeness, chronological ordering, delivery evidence and last-five comparison with AJ:AS.
- Reconcile BD/BE with nested Automation_State.X opt_out/contact_preference and compare the BE timestamp relationship with the duplicated Last_Response_At fields; counts and type/equality results only.
- CRM_Final unique/duplicate Turn_ID and Inbound_Message_ID counts; row ordering; cross-row distinct-count profile for snapshot columns vs event columns; relationship of Created_At to AN/AO.
- Business_Profile key names, duplicate/blank keys and key overlap with Business_Config_Master header names, without printing values.
- Validate the CSVs with a strict CSV parser; report malformed row widths, parse failures and skipped-row count. If direct live-sheet access is available, separately report actual formulas, hidden/protected/validation/named-range metadata; otherwise mark unavailable.

No general re-inventory of all 35 tabs is needed. No cell values or identifiers may be printed. No sheet/workflow edits or executions.

## 10. Acceptance status

- Response Builder deterministic tests remain closed/frozen at T-500.
- No Essential State Extractor or State merge tests are accepted yet.
- No Phase 1 physical mapping is approved.
- No production send/receive, Google Sheets write, main workflow execution, activation or publication is authorized.
- Phase 2 and Phase 4 remain out of scope.
