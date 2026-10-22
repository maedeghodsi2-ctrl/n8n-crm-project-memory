# Gate 1 Read-only Workflow/Source Findings — 2026-10-22

**Status:** READ_ONLY_GRAPH_INSPECTION; no node/workflow was executed or modified.  
**Main workflow:** `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, version `c1c3005f-04cf-4aa6-9300-ceb612318b74`, inactive=true, activeVersionId=null.  
**Purpose:** Convert directly inspected node parameters/code into explicit design gates for DATA-008/006/002/007, SCOPE-001, ID-001, CFG-001, DATA-010 and GEN-002/003.

## 1. Directly observed main-workflow configuration issues

### 1.1 Business configuration is not yet selected by Business_ID

- `Load Business Profile` points to `Bale_CRM_Test / Business_Config_Master` and has no filter configured in the inspected draft.
- `Identify Business` contains a hard-coded `BUSINESS_ID = "A001"`.
- `Build Business Profile` reads only `$input.first()` and builds the business_config object from that first row. It does not establish that exactly one row matched the intended business.
- The builder expects logical fields such as `business_id`, `price_currency_unit`, `business_name`, `business_type`, `business_category`, `business_summary`, `business_areas`, `business_goals`, `response_tone`, `greeting_enabled`, `emoji_enabled`, `offer_help`, `supported_domains`, `domain_configs`, `field_mappings`, `relation_rules`, `indexer_configs`, `data_sources`, `config_version`, `config_status`, `config_updated_at`. This code expectation does not prove those names exist in the original tab's 20 headers.
- A pilot-only A001→toman fallback is explicitly commented in code. Do not generalize it to another Business_ID.

**Implication:** CFG-001/GEN-002 must require a trusted Business_ID, exact-one-active-record resolution and fail-closed behaviour for missing/duplicate/malformed config. DATA-008/006 must verify actual physical fields before any mapping change.

### 1.2 Customer_State query is User_ID-only and first-match

- `Load Customer State` points to `Bale_CRM_Test / Customer_State`.
- Its filter is `lookupColumn: User_ID`, `lookupValue: {{$json.User_ID}}`, with `returnFirstMatch: true`.
- No Business_ID or canonical Customer_ID filter is present in the inspected node parameters.
- The reported Customer_State header inventory also has nine distinct repeated header names / ten extra occurrences. Do not use a header name to disambiguate these fields or modify the sheet based on this report alone.

**Implication:** GEN-003/ID-001/DATA-010 must block cross-tenant ambiguity and preserve the platform User_ID/canonical Customer_ID distinction. A duplicate match must not be resolved by first-row selection. The physical sheet remains read-only.

### 1.3 CRM Lookup has the same tenant-scope gap

Inactive child workflow `CRM Lookup`, ID `gYngKOS3UiiGj9l2`, version `3c6909b5-dba0-4b9f-989d-1d3c23d31f9c`:
- `Load CRM Records` reads `Bale_CRM_Test / CRM_Final`.
- Its Google Sheets filter is only `User_ID == request.user_id`; no Business_ID filter is configured.
- The parser retains rows that contain User_ID and returns them as `customers[]`.

**Implication:** CRM history retrieval does not have proven cross-business isolation. ID-001, SCOPE-001 and ANS-002/003 must ensure resolved scope is included in retrieval and every returned record is verified against that scope before the record reaches Knowledge Builder.

### 1.4 Product and Service Lookup gateway contracts

Inactive child workflows:
- `Product Lookup`, ID `Sos2bwKzNFh1Bnoq`, version `9e6bb409-6817-4dc2-808e-57a23374ea17`.
- `Service Lookup`, ID `gONgzHHGqdCHDDge`, version `fbeba63d-bd10-4be1-8fd1-b7c3d2f6c17d`.

Both parse a request with `query`, `filters`, `user_id`, `lookup_type` and call a search HTTP gateway. The product request sends `mode="search"`, query, filters, user_id and lookup_type; service also sends `domain="service"`. Their response parsers require arrays `products[]` / `services[]`. The graph itself does not prove that the remote gateway enforces Business_ID or which source owns/freshens the indexed rows.

**Implication:** Keep these child workflows unexecuted in this task. DATA-002/007 and SCOPE-001 must define the authoritative source, per-business filter contract and result-state semantics; QA-002 must use no-I/O stubs, not these live HTTP nodes.

### 1.5 Build Customer Context compatibility boundary

The inspected Code node:
- chooses User_ID from `Current_User_ID ?? User_ID` and current text from `Current_User_Message ?? User_Message`;
- decides `customer_exists` using only `input.User_ID`, even when `Current_User_ID` is set;
- parses `Profile/Facts/Preferences` as objects, several other fields as arrays, and `Purchase_History/Service_History/Current_State` as objects;
- treats `Recent_Turns` as an object with `items` and `max_turns`; if `max_turns` is absent/falsey, it defaults to **20**;
- maps each recent turn to only `turn_id`, `customer_message`, `assistant_response`, `created_at` (it discards `Inbound_Message_ID`, `Delivery_Status` and source refs);
- outputs `User_ID`, `User_Message`, `User_Profile`, `business_id`, and a nested `customer_context`; it does not preserve canonical `Customer_ID`, current turn/message IDs, or a field-provenance collection in that output.

**Implication:** DATA-010 must define a canonical envelope and a separate, explicit compatibility projection. GEN-003 must preserve customer identity; MEM-005/CTX-001 must enforce the 5-turn baseline and projection per agent; DATA-010 must ensure current inbound and provenance are not lost. Do not edit this Code node until the contracts are reconciled.

## 2. Evidence classification

These facts were read from the saved workflow definitions/parameters with a read-only inspection. No webhook, child workflow, Sheets node, live retrieval gateway, sender or indexer was executed. The child workflow IDs/versions identify the inspected saved definitions, not a proof that remote search endpoints are safe, that live data was retrieved, or that a production path succeeds.

## 3. Cross-task action list

| Task | Required design consequence |
|---|---|
| DATA-008 | Resolve actual ordered header positions/duplicate-header handling non-destructively; do not map repeated Customer_State names by key alone. |
| DATA-006 / DATA-002 | Map reported physical fields to logical event/state/config semantics; identify source of truth, freshness and legacy ambiguity. |
| DATA-007 | Identify the authoritative Product/Service fields and indexing source; Qdrant is not presumed master. |
| SCOPE-001 | Mark product/service/CRM paths as source-gated, and general/technical as not proven enabled solely because the Knowledge Builder declares those buckets. |
| ID-001 / GEN-002/003 | Require trusted business and canonical customer binding; query and validate scope at each state/history retrieval, not only in prompts. |
| CFG-001 | Exact-one config selection by Business_ID; no first-item/row-order config and no global currency default. |
| DATA-010 | Canonical envelope + compatibility projection; preserve scope, current inbound IDs, history boundary, provenance and response/delivery semantics. |
| MEM-005 / CTX-001 | Set 5 completed exchange baseline explicitly and record per-agent projection; do not rely on hidden/default 20 or agent-level shorter slices as policy. |
| QA-002 / QA-005 | Mock child outputs and gateways in a separate no-I/O harness. Do not call child HTTP gateways to test failure/empty/success. |

## 4. Current safety

Main `bale_crm 2` and the three inspected child workflows were only read. None was executed or changed. Their live external paths must remain unused until the source/schema and isolation contracts are accepted and safe test stubs are in place. No Sheet, Qdrant, Product Indexer, caller or sender operation took place.
