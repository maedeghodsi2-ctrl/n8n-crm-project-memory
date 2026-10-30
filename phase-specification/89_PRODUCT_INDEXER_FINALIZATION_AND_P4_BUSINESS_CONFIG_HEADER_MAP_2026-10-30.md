# Product Indexer Finalization + P4 Business_Config_Master Header Map

**Date:** 2026-10-30  
**Purpose:** Close the Product Indexer implementation scope without overstating end-to-end evidence, and record the physical Business_Config_Master header mapping recovered from the existing read-only schema audit.  
**No live workflow or Sheet changes were made in this review.**

## 1. Product Indexer — implementation decision

**Implementation status: FINALIZED for the current product-ingestion and route-structure scope.**  
**Strict live read-after-write acceptance: PENDING.**

### Verified live baseline
- Workflow: `Product Indexer`, ID `HWl3w4iMas70Owsq`.
- Active and published version: `9c2e7a59-cdc4-4436-a174-5b5c33d69055`, 13 nodes.
- Original ingestion source contract: Google Sheet On Edit → Apps Script sends the full changed product row → Tailscale Funnel → original POST UUID Webhook `041989bd-549c-4673-a845-88b9c12f4a87` → Validate Product Ingestion Webhook → Default Data Loader1 → Gemini embedding/Merge → Product Operation Switch index output → Qdrant upsert.
- Do not reintroduce native Google Sheets Trigger, polling, Manual Trigger, or a Sheet reader into this event-driven update route.

### Accepted route and behavior evidence
- T-415 / Execution 3426: 22/22 route-boundary cases and 44/44 assertions PASS. Generic route restrictions and Product/Service query-only routes fail closed for unsafe modes/route combinations.
- T-416 / Execution 3428: 18/18 cases and 36/36 assertions PASS. Exact active Loader route guards, locale-digit normalization, valid search requests and unsafe-request rejection.
- Execution 3437: real Apps Script ingestion for Product_ID 1001 with the pre-correction 5W20 name; embedding succeeded and Qdrant acknowledged operation_id 53.
- Execution 3438: re-ingestion of Product_ID 1001 with corrected 5W30 name/description; Price 1400000 and Inventory 15 retained; Qdrant acknowledged operation_id 54.
- Product Search route fixture execution 3247 returned exactly one synthetic product result and normalized result envelope; Service Search fixture execution 3248 returned one synthetic service result. These are route/contract fixtures, not live retrieval of Product_ID 1001.
- Fresh read-only graph inspection confirmed the Product Search and Service Search validators, shared Loader, explicit operation switch, Qdrant search output and separate Qdrant upsert output.

### Sole remaining proof for strict E2E closure
- Independently query the Product Search route with exact `Product_ID=1001` and verify the latest 5W30 payload is returned exactly once.
- Confirm that this read-only search execution does not execute `HTTP Qdrant1`.
- Do not use the generic multi-webhook workflow executor for this check unless it can explicitly target `Product Search Webhook`; otherwise it risks selecting the ingestion webhook and creating another upsert.
- No code/config patch is currently justified by observed evidence. Keep the active version unchanged while this read-only proof is pending.

### Release scope boundary
- Security hardening / endpoint authentication review remains deferred under the owner-prioritized queue; it is not marked resolved by this implementation finalization.
- Source freshness/ownership and generic multi-tenant configuration are handled in P4, not by changing this product-specific ingestion route.
- No extra T-415/T-416 reruns are required.

## 2. Business_Config_Master — physical header map recovered

**Evidence source:** supplied read-only audit report `Pasted text(2).txt`, which reports Business_Config_Master as visible, 20 columns, 2 total rows / 1 data row, zero blank headers and zero duplicate headers. This exact header list is the last accessible ordered physical-header evidence in the Library. It is an earlier report (2026-10-22), not a fresh 2026-10-30 live Sheet/API read; therefore header freshness must remain qualified until the latest owner export is re-read.

| # | Column | Exact physical header | Supported logical role |
|---:|:---:|---|---|
| 1 | A | `business_id` | Business/tenant identifier field candidate; existence is confirmed, trusted runtime provenance and uniqueness are not. |
| 2 | B | `business_name` | Business display/name. |
| 3 | C | `business_type` | Business type/industry. |
| 4 | D | `business_category` | Business category. |
| 5 | E | `business_summary` | Business description/summary. |
| 6 | F | `business_areas` | Business activity/area list. |
| 7 | G | `business_goals` | Business goals list. |
| 8 | H | `supported_domains` | Allowed domain/capability list. |
| 9 | I | `response_tone` | Response tone. |
| 10 | J | `greeting_enabled` | Greeting behavior flag. |
| 11 | K | `emoji_enabled` | Emoji behavior flag. |
| 12 | L | `offer_help` | Offer-help behavior flag. |
| 13 | M | `domain_configs` | Nested per-domain configuration container; inner fields/value types require row-value inspection. |
| 14 | N | `field_mappings` | Nested source-to-logical field mappings container; inner contents require inspection. |
| 15 | O | `relation_rules` | Nested relation rules container; inner contents require inspection. |
| 16 | P | `indexer_configs` | Nested Indexer settings container; inner contents require inspection. |
| 17 | Q | `data_sources` | Nested data-source definitions/container; source ownership/freshness require inspection. |
| 18 | R | `config_version` | Configuration version. |
| 19 | S | `config_status` | Configuration lifecycle status; do not silently reinterpret it as a Boolean `is_active`. |
| 20 | T | `config_updated_at` | Configuration update timestamp. |

### Physical fields not established
- No standalone header named `currency_code`, `currency_unit`, `price_currency_unit`, or `is_active` appears in the recovered 20-column list.
- `domain_configs` may contain currency/price-unit details, but the inner row value was not supplied in this audit extract. Do not assume or fabricate a nested path.
- The T-430 synthetic resolver requires a currency/unit field. Its 14/14 PASS therefore proves the logical fail-closed contract only; it does not prove the physical source can currently satisfy that requirement.
- `config_status` is the physical status candidate for the exact-one-active resolver. The latest row value and number of active rows still require a fresh source read.
- `business_id` exists physically, but the request-side trusted Business_ID binding is a separate requirement. The original Customer_State and CRM_Final headers do not contain Business_ID, Channel, Channel_Account_ID or canonical Customer_ID; TEST/V2 identity maps remain fixtures, not approved operational sources.
- `Business Profile` remains a protected legacy Key/Value tab with usage unresolved; the inspected main path reads Business_Config_Master instead.

## 3. Updated P4 decision and next action

- Ordered header map recovered for the prior supplied report: 20/20 positions; no header-name ambiguity reported there.
- Physical mapping for identity, profile, behavior flags, domain/config containers, version/status and updated timestamp is recorded above.
- Currency/price unit is **not a top-level physical field** in this schema; nested representation is unknown until the existing row value is inspected.
- Trusted Business_ID provenance and identity-map ownership remain BLOCKED; do not fall back to User_ID, first row, or hard-coded A001 as a generic tenant resolver.
- Next bounded action: read only the current Business_Config_Master 20-column header + the single config row from the latest supplied export, validate whether the 20 headers remain unchanged, inspect only the nested `domain_configs` / `data_sources` shapes and `config_status` value (without writing), and reconcile the currency/unit requirement. If no approved trusted Business_ID source exists, record the owner decision needed; do not create a tab or modify a workflow.
- After that, continue ID-001 trusted tenant binding and source-ownership/freshness decisions. Do not repeat the 35-tab inventory, T-427–T-430, or T-415/T-416.

## 4. Safety / mutations
- No Product Indexer node/code/connection/credential/version was modified, executed, or republished during this review.
- No Google Sheet, CRM row, Customer_State record, Qdrant point, sender path, or main `bale_crm 2` workflow was modified or executed.
- GitHub documentation/checkpoint files only were updated.


## 2A. Full A001 configuration row recovered from the existing project conversation

**Important correction to the earlier evidence note:** the full configured A001 row is present in the archived conversation `ادامه-بررسی-گفتگو (27)(2).txt` at the original final-row section dated 2026-08-29, and its parsed Build Business Profile output is also preserved later in that conversation. No new export is required to inspect the historical nested configuration. The 2026-10-22 Gemini audit independently reports the same 20-column, one-data-row, no-duplicate/no-blank header shape, but does not expose values. Treat the row below as the last recorded full config row—not a fresh 2026-10-30 live Sheet read.

### Observed values and nested structure

| Physical field | Recorded A001 value / structure | Evidence-level interpretation |
|---|---|---|
| `business_id` | `A001` | Existing test/deployment tenant identifier. |
| `business_name` | `اتو سرویس رضایی` | Automotive service-business name. |
| `business_type` / `business_category` | `automotive` / `اتو سرویس` | Current business classification. |
| `business_areas` / `business_goals` | Populated JSON arrays | Main activities and goals. |
| `supported_domains` | `product`, `service`, `crm`, `technical_specs` | Current configured domain allow-list. |
| `response_tone` and behavior flags | `professional`; greeting true, emoji false, offer_help true | Explicit behavior configuration; false is intentional, not missing. |
| `domain_configs` | Top-level keys: `product`, `service`, `crm`, `technical_specs` | Product and Service each define source, record ID, retrieval modes, filters, optional filters, sorting, and result fields. CRM defines structured retrieval and its allowed filters/result fields. technical_specs defines semantic retrieval. |
| `field_mappings` | Top-level keys: `product`, `service`, `crm` | Explicit logical-to-physical field names are present for the three domains. |
| `relation_rules` | `product_to_service` with five category/service relationships | Product/service relationship rules are populated, not empty. |
| `indexer_configs` | Top-level keys: `product`, `service`, `crm` | Per-domain ID, semantic and metadata fields are declared. |
| `data_sources` | `product` → Google Sheets / `Product`; `service` → Google Sheets / `Service`; `crm` → Google Sheets / `CRM_Final` | Source names are recorded. This does not establish current tab freshness, credential ownership, or live runtime access. |
| `config_version` | `1` | Recorded configuration version. |
| `config_status` | `active` | Recorded lifecycle state. |
| `config_updated_at` | `2026-08-29` | Historical row's update date. |

### What the full row resolves

- The nested JSON containers are populated and parseable in the archived Build Business Profile output; the prior "actual nested values not inspected" statement is superseded for this historical A001 row.
- The source-name mapping and exact per-domain field mappings can now be reused; do not reconstruct them from scratch or ask for them again.
- The row supports T-430's exact-one-active resolver identity/status fields at the logical level (`A001`, `active`, version 1). It does not prove there is exactly one currently active row in the live Sheet on 2026-10-30.
- The recorded `domain_configs` / `field_mappings` / `relation_rules` / `indexer_configs` / `data_sources` values contain no currency code, price currency unit, or display-unit property. The word "تومان" appears in an example service-price statement elsewhere in the conversation, but is not a currency declaration in this A001 configuration row. Do not silently treat that example as a complete multi-domain currency contract.
- The earlier row's JSON describes `Product`, whereas the published Product Indexer source/Apps Script contract uses the existing product catalog; reconcile exact tab-name casing only when the current source reference is freshly read. Do not rename any tab from this historical text alone.

## 2B. Trusted Business_ID provenance from the saved deployment design

The same archived conversation contains an explicit deployment design:
- Each business receives its own workflow instantiated from a common template.
- During provisioning, that workflow is configured with the Business_ID for its tenant.
- The `Identify Business` code used `A001` as a test constant and explicitly stated that, in the final version, that ID is supplied by that workflow's own configuration—not from the customer's message.
- The deployment outline is: instantiate workflow from template → set Business_ID → connect that tenant's data sources/APIs → load its Business_Config.

**Evidence-qualified target source:** a trusted workflow/deployment-scoped Business_ID is the best-supported candidate in the saved architecture. This is distinct from customer identity resolution. Incoming `User_ID`, username, query, or any body-supplied `business_id` must not override the configured tenant identity.

**Not yet operationally proven:** the currently inspected main draft still used a hard-coded `A001` Identify Business node. No current workflow read or deployment metadata confirms that a protected workflow-level setting has replaced the test constant. Do not mark the implementation integrated until the main graph can be re-read and the source can be shown to be deployment-controlled.

### Separate customer identity problem

The workflow-scoped Business_ID scopes the tenant; it does not by itself create a canonical customer identity. T-427's four-part bridge contract remains a distinct target:
`Business_ID + Channel + Channel_Account_ID + Platform_User_ID → Customer_ID`.
Original `CRM_Final` and `Customer_State` do not physically contain all these fields. The test identity map is synthetic; no approved operational identity source/bridge has been established. Do not reuse the test fixture as a production master or broaden a User_ID-only match across tenants.

## 2C. P4 status update

- Historical A001 nested configuration extraction: **CLOSED_FROM_EXISTING_CONVERSATION_EVIDENCE**.
- 20-column header map: **CLOSED_FOR_RECORDED_SCHEMA**, freshness-qualified against the 2026-10-22 audit.
- A001 status/version as last recorded: **active / 1**, with no fresh live uniqueness proof.
- Currency/amount-unit configuration: **OPEN**; no explicit value in the recorded config row. The commercial display example "تومان" elsewhere is insufficient to populate an authoritative config field.
- Workflow-level Business_ID provenance: **DESIGN_IDENTIFIED**, but **LIVE_INTEGRATION_UNVERIFIED** (current main draft previously had test constant A001).
- Canonical customer identity bridge: **BLOCKED** pending an approved operational source/owner. T-427 synthetic contract is reusable; do not repeat it.
- Next: resume from read-only main-graph/source reconciliation when n8n access is available; inspect only `Identify Business`, `Load Business Config`, `Build Business Profile`, and the merge/request-validator boundary. Confirm whether the deployed workflow gets its tenant ID from a protected deployment setting or still uses the test constant. Keep the main workflow inactive/unpublished and make no Sheet/CRM/Qdrant/sender writes.
