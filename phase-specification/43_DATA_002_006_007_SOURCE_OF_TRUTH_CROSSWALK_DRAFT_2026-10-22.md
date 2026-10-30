# DATA-002 / DATA-006 / DATA-007 — Source-of-Truth and Physical-to-Logical Crosswalk Draft — 2026-10-22

**Status:** DRAFT_WITH_VERIFIED_GRAPH_CONSTRAINTS; physical header/ownership decisions remain open.  
**Purpose:** Consolidate what is actually known about the original tabs, the inspected n8n reads/search gateways, and the proposed logical sources without promoting synthetic TEST_ data or an index to source of truth.  
**Companion docs:** DATA-010 schema draft (37), SCOPE-001 capability matrix (38), ID-001 identity bridge (39), CFG-001 config contract (40), and read-only workflow findings (42).

## 1. Evidence labels

- **GRAPH-READ:** directly observed node configuration/code during a read-only n8n graph inspection. It proves what a saved node is configured to do, not that execution succeeds.
- **GEMINI-REPORT:** inventory/headers/counts returned by the user's Gemini session. Useful evidence, but not a direct read by the n8n connector and not independently verified against every physical cell here.
- **DRAFT/PROPOSAL:** target role suggested by the system design. It is not proof the source exists, is current, or is an approved operational master.

## 2. Entity/source crosswalk

| Logical entity | Reported physical source(s) | Observed graph/contract | Candidate role and source-of-truth decision | Status / required action |
|---|---|---|---|---|
| Business tenant identity | Business-specific workflow/config binding; current test code uses A001 | GRAPH-READ: `Identify Business` in main draft hard-codes `A001`. | Trusted tenant binding, not customer text, config row order or retrieval result, must determine Business_ID. | Open. Replace only in an authorized candidate after ID-001/CFG-001 are accepted. |
| Business configuration/policies | `Business_Config_Master` reported 20 columns/1 data row; `Business Profile` reported 2 columns/10 data rows | GRAPH-READ: main `Load Business Profile` reads Business_Config_Master with no filter; `Build Business Profile` consumes only first row. Builder expects code-level field names, but physical header matching has not been confirmed. | Business_Config_Master is a **candidate** config source if exact row-per-Business_ID and field schema are proved. Business Profile key/value tab is a reported legacy/config structure; main draft does not read it in the inspected path, so don't merge it implicitly. | Open. CFG-001 logical contract drafted; DATA-008/006 must verify exact headers/row semantics; unique filtering and schema validation required. |
| Current customer state | `Customer_State` reported 58 columns/1 data row | GRAPH-READ: main `Load Customer State` uses filter `User_ID` and `returnFirstMatch=true`. GEMINI-REPORT header list repeats nine names (ten extra occurrences). | Candidate fast current-state projection, not yet approved truth for each field. It cannot safely be used by name while duplicate headers remain unresolved. | BLOCKED physical mapping for repeated headers; DATA-008 non-destructive reconciliation; ID-001 scope key required. |
| Legacy interaction/turn history | `CRM_Final` reported 49 columns/6 data rows | GRAPH-READ: CRM Lookup child `gYngKOS3UiiGj9l2` filters `CRM_Final` only by `User_ID`; parser returns rows with User_ID. DATA-006's mapping covers 49 reported headers. | Candidate legacy history source mixed with customer snapshots. It is not a normalized event schema: business/channel IDs, confirmed delivery metadata and separate canonical Customer_ID are not established by the reported 49 columns. | Partial/draft. Map 49 reported columns to logical event/state/derived/optional categories, but do not implement unscoped lookup; source semantics/freshness remain open. |
| Conversation log event store | Original tab `Conversation_Log` reported absent; `TEST_Conversation_Log` is synthetic with 24 test rows | No confirmed main-workflow read/write path to this original entity in the inspected graph. | Proposed authoritative message/turn history entity if/when approved. TEST_ rows demonstrate possible structure only. | No physical entity approved/created. DATA-004/005 plus storage choice still open. |
| Purchase transactions/history | Original `Purchase_History` reported absent; `TEST_Purchase_History` synthetic | CRM_Final contains `Purchase_Count`, `Last_Purchase_Date`, `Last_Purchase`, favourites; these are legacy snapshot columns, not event references. | Legacy columns must be non-authoritative snapshots. A true transaction source must be identified before claims such as complete purchase history/counts are made. | Source unresolved. Do not treat the TEST_ tab as production truth. |
| Product records | Original `product` reported 8 columns/20 rows | GRAPH-READ: Product Lookup calls a POST search gateway with query, filters, user_id and lookup_type; Parse requires `products[]`. Product Indexer graph has a disabled Sheets loader and a known active-mode safety risk. | The original product tab is a candidate catalog, but active payload origin/freshness/ownership has not been confirmed. Qdrant is the search index, not presumed authoritative master. | DATA-007 open. No live gateway/indexer run or Qdrant write. Establish approved source and reindex/freshness ownership. |
| Service records | Original `Services` reported 11 columns/50 rows | GRAPH-READ: Service Lookup posts query, filters, user_id and domain=service to search gateway; Parse requires `services[]`. An inactive Service Indexer draft points at `Bale_CRM_Test / Services` and Qdrant PUT, but no successful ingestion/freshness was verified. | Services tab is a candidate catalog/source; the inactive draft is not evidence of active source freshness. Qdrant is a derived index. | DATA-007 open. Do not run Service Indexer or gateway as part of this contract task. |
| Channel identity map | Original tab reportedly absent; `TEST_Channel_Identity_Map` is synthetic | Current main/customer/CRM lookups observed are User_ID-based; no proven full identity bridge is present. | Proposed mapping entity for Business_ID + Channel + Channel_Account_ID + Platform_User_ID → Customer_ID. Synthetic fixture is not a physical master. | ID-001 draft; physical source/ownership/unique key not approved. |
| General knowledge | No authoritative source confirmed | Knowledge Builder declares a `general` result bucket/ID fields, but its explicit child-node source list does not include a general retrieval node. | May be enabled only if an approved source adapter, scope, provenance and empty/error contract are registered. | Not proven enabled. |
| Technical specifications | No authoritative source confirmed | Knowledge Builder declares `technical_specs` fields, but explicit child-node source list does not include a technical-specs retrieval node. | Treat as unsupported/unresolved until a source schema/adapter is approved and tested. | Not proven enabled. |
| Business profile key/value | `Business Profile` reported 2 columns/10 rows | Current main draft's `Load Business Profile` points to Business_Config_Master, not the Business Profile tab. | Could be a legacy representation; cannot be silently merged with Business_Config_Master. | Role/overlap open, confirm only with physical headers + owner rules. |

## 3. The 49-column CRM_Final logical crosswalk

The full reported 49-header draft mapping remains in `14_CRM_FINAL_TO_CANONICAL_FIELD_MAP_DRAFT.md`. Its useful division:
- turn/event-like: User_ID, Turn_ID, Inbound_Message_ID, Created_At, Customer_Message, Assistant_Response;
- profile/status/analysis snapshots: Username, User_Profile, Age, Gender, City, Intent, Customer_Stage, Interest_Level, Objection, Satisfaction_Level, Complaint_Status;
- structured state/summary candidates: Needs, Pain_Points, Complaints, Preferences, Likes, Dislikes, Open_Questions, Priority_Signals, Buying_Signals, Risk_Flags, Conversation_Summary, Memory_Summary, Customer_Insights;
- legacy purchase/service snapshots: Purchase_Count, Last_Purchase_Date, Last_Purchase, Favorite_Products/Categories, Service_Count, Last_Service_Date, Last_Service, Frequent_Services;
- lifecycle/follow-up: Last_Message_At, Last_Response_At, Memory_Version, Processing_Status, Response_Status, Followup_State, Next_Followup_At, Last_Followup_At, Contact_Preference, Opt_Out.

That classification is a **logical draft against a reported header list**, not proof those columns are sufficient as a generic multi-business write schema. At least these fields are not established by the reported 49 names and would be required in a normalized contract/envelope or separate approved entity: Business_ID, Channel, Channel_Account_ID, canonical Customer_ID, Delivery_Status/receipt evidence, explicit source-turn provenance for preferences/facts, and record/state version/idempotency policy.

## 4. Field source-of-truth rules

1. Identity: trusted business/channel binding and the approved identity map; never username similarity or first matching row.
2. Turn history: source event/log, keyed by stable inbound ID plus scope. A state summary cannot replace event history.
3. Customer_State: read-optimized projection with version/provenance; not a substitute for original history and not safely queryable by duplicate headers until resolved.
4. Product: approved product master / source contract. Qdrant is a derived retrieval index; source ownership, update pipeline and freshness must be proved before using indexed values as authoritative.
5. Service: approved service master/source contract, including duration units and availability semantics. Inactive indexer configuration is not evidence of active ingestion.
6. Purchases and service events: authoritative transaction/service events if available. Legacy count/latest-item values are snapshots; retain `authoritative=false` unless a source proves otherwise.
7. Business config: exactly one active config per Business_ID; config version/locale/tone/currency/capabilities cannot be selected by row order.
8. Inferences: Customer_Insights, Priority_Signals, Buying_Signals and inferred Needs/Preferences retain explicit inferred/unknown class and source; they never silently become Facts.
9. Delivery: a source response text or old Response_Status literal does not prove delivery. Delivery_Status and Last_Response_At require receipt/approved confirmation semantics.
10. Empty, error, unavailable, unindexed, unsupported and stale values are distinct. Do not convert source failures into valid empty results.

## 5. Physical mapping blockers and safe path

- The submitted report gives counts and some ordered header assertions, but the audit record does not independently prove every physical header mapping against Google Sheets. Treat header lists as owner-returned.
- Customer_State's nine duplicate names / ten extra occurrences block ambiguous name-based mapping. Do not edit its cells or choose a duplicate by guess.
- Original/TEST_ tab schemas differ. Never repoint main nodes to TEST_ tabs just because their names are normalized.
- Config source needs exact Business_ID filtering, while current main reads all Business_Config_Master rows and uses the first.
- Customer_State and CRM Lookup currently filter User_ID only; before multi-business claims, both must enforce the approved business/customer identity boundary.
- Product/Service gateway filters are forwarded but the graph does not prove the remote endpoint enforces the right tenant filter; test this only with a local no-I/O stub/candidate.
- No read or write to any Sheet is part of this document. If direct physical header verification is needed, use a read-only route already authorized by the user; until then keep ambiguity explicit.

## 6. Close criteria by task

| Task | Exit criteria |
|---|---|
| DATA-002 | Each logical field/entity has an agreed source, authority, freshness, conflict and update rule. |
| DATA-006 | Reported 49 CRM_Final fields and other available exact header inventories are mapped with confidence/source labels; every ambiguous field remains flagged. |
| DATA-007 | Product/Service source owner, authority, freshness and Qdrant derived-index relationship are known; valid-empty/error/unsupported semantics documented. |
| DATA-008 | Exact original header positions are non-destructively reconciled; repeated Customer_State headers have a verified safe resolution strategy or remain a blocker. |
| CFG-001 | Business config selection is exactly scoped and maps only validated physical fields; no first-row/global currency assumptions. |
| ID-001 | Platform/canonical identity bridge is explicit, unique, business/channel scoped and fails closed on ambiguity. |
| DATA-010 | Canonical schema and compatibility projection agree with source mapping and consumer requirements. |
| SCOPE-001 | Each enabled domain is backed by a real approved source contract; unsupported domains stay unresolved. |

This is a proposed crosswalk, not a data-store implementation or release approval.


## 7. تکمیل inventory بر اساس ممیزی یک‌بارهٔ Gemini — 2026-10-23

**Evidence class: GEMINI-REPORT**. این بخش بر گزارش نهایی مالک از Gemini تکیه دارد؛ بازخوانی سلول‌به‌سلول مستقل نیست و رفتار n8n را اثبات نمی‌کند.

### 7.1 شمار و پوشش گزارش‌شده
- 33 تب گزارش‌شده برای inventory: شش تب اصلی، 13 تب V2، ده تب TEST و چهار تب Adapter V1.
- فرهنگ فیلد 362 ستون فیزیکی را فقط برای 19 تب پوشش می‌دهد: 148 ستون در شش تب اصلی + 214 ستون در 13 تب V2. TEST/Adapter V1 در عدد 362 منظور نشده‌اند.
- ابعاد اصلی گزارش‌شده: CRM_Final = 6 داده / 49 ستون؛ Customer_State = 1 / 58؛ product = 20 / 8؛ Services = 50 / 11؛ Business_Config_Master = 1 / 20؛ Business Profile = 10 / 2.

### 7.2 محل دقیق headerهای تکراری Customer_State
- Updated_At: ستون‌های E/5 و BF/58.
- Conversation_Summary: Q/17 و AG/33.
- Memory_Summary: R/18 و AH/34.
- Customer_Insights: S/19 و AI/35.
- Last_Message_At: Y/25 و AV/48.
- Last_Response_At: Z/26 و AW/49.
- Processing_Status: AA/27 و AY/51.
- Response_Status: AB/28 و AZ/52.
- Memory_Version: AC/29، AD/30 و AX/50.

این فهرست محل فیزیکی را روشن می‌کند، اما گزارش نهایی هیچ ماتریس مقایسهٔ مقدارهای تکراری/برابری ستون‌ها یا نتیجهٔ parse مصرف‌کننده را ارائه نمی‌کند. بنابراین DATA-008 برای inventory پیشرفت کرده، ولی معنای هر نسخه و استراتژی resolution همچنان باز است. تا رفع ابهام، به این نام‌ها با map-by-name تکیه نکن و header/مقادیر را درجا حذف یا rename نکن.

### 7.3 CRM_Final در برابر V2_Legacy_CRM_Final
طبق گزارش Gemini، 49 header از نظر متن، case و ترتیب کاملاً یکسان‌اند. این تطابق ساختار است، نه اثبات تساوی داده‌های ردیف‌ها. V2_Legacy_CRM_Final synthetic mirror است و منبع truth عملیاتی نیست.

### 7.4 پیامدهای منبع/مالکیت
- گزارش، وجود Business_ID را در 49 هدر CRM_Final یا 58 هدر Customer_State نشان نمی‌دهد؛ V2 یک fixture با کلیدهای multi-tenant است، نه proof of live enforcement.
- وجود purchase/service counts یا last-item snapshots در CRM_Final، منبع رویداد مالی/خدمت را تأیید نمی‌کند.
- ادعای نگرانی JSON خام بدون نمونهٔ خراب یا نتیجهٔ parser، finding قابل‌بازتولید نیست؛ به‌عنوان ریسک برای QA-005 نگهش دار، نه نقص اثبات‌شده.
- پیشنهاد عملی برای tenancy این است که schema مشترک آینده Business_ID اجباری و کلیدهای مرکب scopeدار داشته باشد. این یک پیشنهاد برای candidate schema است؛ تغییر sheet یا workflow عملیاتی نیست.
- پیشنهاد منبع حقیقت همچنان موجودیت‌به‌موجودیت است؛ انتقال یک‌باره به V2 صریحاً رد می‌شود چون V2 synthetic test data است.

مرجع ترکیبی تفسیر و پنج توصیه: [46 — Gemini one-pass audit interpretation](46_GEMINI_ONE_PASS_AUDIT_INTERPRETATION_2026-10-23.md).


## 8. Reconciliation of the supplied CSV export report — 2026-10-29

**Evidence label: OWNER-SUPPLIED-CODE-OUTPUT**, detailed in [spec 82](82_GEMINI_CSV_EXPORT_INVENTORY_RECONCILIATION_2026-10-29.md).

- The supplied local-file script listed 35 CSV exports: 6 original tabs, 9 TEST fixtures, 5 Adapter V1 fixtures, 13 V2 candidate fixtures and 2 V2 report/reference exports. This reconciles the historical count of 15/33/35 for the supplied export set.
- The script did not query Google Sheets, provide the live Spreadsheet File ID/URL, or inspect the sheet list in the adjacent CRM_Test_Data_Pack_V2.xlsx. Therefore, the live workbook's exact current tab count is not independently verified here.
- Current cleanup decision: protect the six originals and retain TEST/V2/Adapter/reference exports. No sheet/tab is evidenced safe to delete or archive at this stage. No further broad Gemini inventory is required for this decision.
- The latest duplicate-header comparison is not physical-schema acceptance: it uses hard-coded positions and values from one Customer_State data row; it does not validate every header at those positions or calculate all-row equality/null statistics. In particular, the value shown at AD for the reported Memory_Version group is service text. Preserve the original sheet and keep DATA-008 physical mapping blocked until the ordered header/field alignment is established.
- This additional report does not resolve source ownership, freshness, multi-business scoping or canonical identity. The graph findings in document 42 still apply: Business_Config_Master selection and Customer_State/CRM history lookups were not shown to use a complete trusted Business_ID + canonical Customer_ID scope. Do not implement physical writes or migrations from the inventory report alone.



## 9. Physical column sequence received and reconciled — 2026-10-30

The owner supplied the ordered CSV header listing for Customer_State (58/58 columns) and CRM_Final (49/49 columns), with the first data row's sample values. The complete position-by-position mapping and safe adapter contract are recorded in [spec 83](83_P4_PHYSICAL_SCHEMA_AND_LOGICAL_MAPPING_RECONCILIATION_2026-10-30.md).

Key decisions:
- The ordered header inventory is now complete for these two supplied CSV exports; do not ask Gemini for another broad column inventory.
- Duplicate header names must be mapped positionally. Never collapse Customer_State into a key-value object keyed only by header text.
- Customer_State AD is physically labelled Memory_Version but contains a service label in the shown sample. It is a mislabeled/unmapped field; last-service label is a candidate meaning, not yet approved.
- Q/R/S vs AG/AH/AI, Y/Z vs AV/AW, AA/AB vs AY/AZ and AC vs AX remain distinct physical values. Sample chronology suggests later copies, but exact write precedence is not proven. Preserve both until the consumer/writer contract is known.
- BD Contact_Preference is shown as false; BE Opt_Out is shown as a timestamp. Preserve raw values and do not silently coerce either field.
- The supplied CRM_Final layout mixes interaction/event fields with customer and commerce snapshots. Purchase/service counts and last-item fields are not an authoritative transaction ledger.
- Neither supplied original header list carries Business_ID, Channel, Channel_Account_ID or canonical Customer_ID. The proposed identity bridge remains unimplemented; TEST/V2 maps are fixtures only.
- Business Profile remains protected but use in the inspected main graph is not demonstrated; the graph directly reads Business_Config_Master. product and Services remain catalogue-source candidates pending freshness/ownership verification.

This evidence closes ordered header enumeration, not the full P4 source/identity approval or any physical write-back. No sheet or workflow was modified.
