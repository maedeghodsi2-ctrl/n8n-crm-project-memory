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
