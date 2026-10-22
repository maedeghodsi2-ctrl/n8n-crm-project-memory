# CFG-001 — Business Configuration Contract (Draft) — 2026-10-22

**Status:** DRAFT_CREATED; physical Business_Config_Master header mapping and owner-selected release scope remain open.  
**Priority:** MUST / Phase 1.  
**Dependencies:** DATA-002, DATA-006, DATA-008, GEN-002, SCOPE-001, ID-001, SEC-001.  
**Read-only observation:** The current `bale_crm 2` draft's `Build Business Profile` code consumes a flat row using `business_id`, `price_currency_unit`, `business_name`, `business_type`, `business_category`, `business_summary`, `business_areas`, `business_goals`, `response_tone`, `greeting_enabled`, `emoji_enabled`, `offer_help`, `supported_domains`, `domain_configs`, `field_mappings`, `relation_rules`, `indexer_configs`, `data_sources`, `config_version`, `config_status` and `config_updated_at`. The node uses a temporary pilot-only toman fallback when business_id=A001; the current workflow also hard-codes A001 in Identify Business and uses first-item profile selection. The reported original sheet has 20 columns, but the returned inventory does not independently establish that all code-expected names are present in the physical header row.

## 1. Principle

Business configuration has two layers:
1. **Trusted tenant/connector binding** selects the Business_ID.
2. **Business-scoped configuration** defines supported capabilities, sources, locale, tone, units and policies.

A customer message or retrieved product must not select/change its own tenant config. Configuration lookup must not depend on row order, fallback-to-first-item, vertical name, or an LLM guess.

## 2. Required logical configuration shape

This is a logical schema candidate. It is not a claim that these exact columns exist in the reported 20-column sheet.

```json
{
  "Business_ID": "BIZ_SYN_A",
  "Config_Version": 1,
  "Status": "active",
  "Locale": "fa-IR",
  "Timezone": "Asia/Tehran",
  "Price_Currency_Unit": "تومان",
  "Response_Style": {
    "Default_Tone": "friendly",
    "Language": "fa",
    "Greeting_Enabled": true,
    "Emoji_Enabled": false,
    "Offer_Help": true,
    "Style_Preferences": {}
  },
  "Capabilities": {
    "Enabled_Domains": ["product", "service", "crm"],
    "Domain_Configs": {},
    "Data_Sources": {}
  },
  "Business_Policies": {
    "Contact_Policy": {},
    "Allowed_Channels": [],
    "Safety_Rules": {}
  },
  "Field_Mappings": {},
  "Relation_Rules": {},
  "Indexer_Config_Ref": null,
  "Updated_At": null
}
```

### Core field semantics

| Field | Required? | Rule |
|---|---|---|
| Business_ID | Required | Stable canonical tenant key; exact match, no fuzzy fallback. |
| Config_Version | Required after migration is designed | Integer/version label used to correlate decisions and test evidence. Do not infer a version from a row number. |
| Status | Required | Only approved/active configurations may serve requests. Draft/inactive/ambiguous config does not silently serve. |
| Locale/Language | Required or explicit system default per approved policy | The system default must be named in contract; no hidden model-inferred language policy. |
| Timezone | Required only for time-dependent policies | Never attach timezone to date-only source fields or invent business-local time. |
| Price_Currency_Unit | Required for monetary claims in that business/domain, else unknown | Each business/source defines its actual currency/unit. Toman is not a global default. |
| Response_Style | Optional with explicitly configured neutral default | Explicit customer preference may refine style if it does not conflict with safety or business policy. Inferred preference is not a permanent fact. |
| Enabled_Domains | Required | Domain/source allowlist; a planner must not expand scope beyond it. |
| Domain_Configs/Data_Sources | Required when a domain needs custom source mapping | Every enabled domain identifies the approved adapter, source, field map/filter semantics and freshness policy. |
| Business_Policies/Allowed_Channels | Required where they govern response/contact behaviour | Permission/opt-out blocks are hard deterministic gates. |
| Field_Mappings/Relation_Rules | Optional until a domain requires them | Versioned, validated, domain-scoped rules; no LLM-generated dynamic source/field names. |
| Indexer_Config_Ref | Optional / safety-gated | Must not make an indexing endpoint or write route implicitly callable. |

## 3. Configuration resolution and fail-closed rules

1. Resolve target Business_ID from trusted workflow/channel configuration; verify that it is allowed for the connector account. This belongs to GEN-002 / ID-001, not the customer message.
2. Query/select the exact matching Business_ID. Exactly one active record is allowed.
3. Missing Business_ID, zero active matches, duplicate active matches, malformed configuration or unknown version produces a stable configuration error. Do not use the first row or another tenant's settings.
4. Validate the config object against a schema before passing it to agents. Unsupported domains or malformed field mappings are disabled/rejected before retrieval.
5. Build one immutable configuration snapshot for the turn and attach `Business_ID` + `Config_Version` to diagnostics/evidence. The same turn must not mix source mappings or price units from different versions.
6. Config update during a turn is applied to the next turn unless an explicit version policy says otherwise.
7. Secret/token values belong in credentials/secure config references, not plain-text business rows, prompts, or GitHub exports.
8. Opt-out/contact permission and allowed-channel policies override style, sales incentives and model suggestions.

## 4. Currency, units and numeric values

- Monetary claims must preserve the source value, source unit and Business_ID/domain. Normalize/display conversion only when a deterministic documented conversion rule is approved.
- If `Price_Currency_Unit` or a record's unit is absent/ambiguous, report the price unit as unknown; do not invent "تومان", rial, dollars or another currency.
- The current A001→تومان temporary fallback may remain only as a clearly bounded pilot behaviour while it exists in the old draft. It is not valid evidence of generic business configuration; before generic deployment it must be moved to explicit config or deliberately approved as a scoped migration rule.
- Product/service duration, capacity and availability have their own units/status semantics; a missing value never means zero, unavailable, or in-stock.

## 5. Capability and source routing

A business may enable a domain only when SCOPE-001's source/capability contract exists. Minimum information per enabled domain:
- source/adapter name and version;
- source-of-truth ownership, index/cache relationship and freshness/last-update semantics;
- field map and stable record ID;
- supported filters/relations and which fields must be exact;
- valid empty, unsupported domain, malformed output, timeout and retrieval error behaviours;
- evidence fields projected to response writer and the guard assertions.
  
The `supported_domains` field alone is not proof that an operational source exists. `general` and `technical_specs` remain unproven until their actual retrieval nodes/sources are established; do not enable them from their presence in an enum.

## 6. Compatibility notes against current draft

The current `Build Business Profile` code builds a generic `business_config` object with nested `business`, `response`, `capabilities`, `domain_configs`, `field_mappings`, `relation_rules`, `indexer_configs`, `data_sources` and `meta` objects. Keep this as the inspected compatibility target, but:
- first confirm the real header row and mappings (DATA-008/DATA-006); a field read in Code does not prove it exists in the Sheet;
- replace first-item profile selection and A001 hard-code only in a later authorised candidate;
- validate the schema and selection result before building the object;
- no active Product Indexer changes or calls are part of CFG-001.

## 7. Required acceptance tests

1. Exactly one active config matches Business_ID and yields expected fields.
2. Missing Business_ID rejects without reading/loading a default tenant.
3. Unknown Business_ID rejects without falling back to the first row.
4. Duplicate active config rows reject as ambiguous.
5. Row order permutations produce identical selected config.
6. Config for Business A cannot leak tone, currency, allowed domains, source mapping or policy into Business B.
7. Missing price unit does not produce a currency claim.
8. A001's legacy pilot toman fallback is visibly distinct from the generic contract and never applies to other Business_IDs.
9. Unknown/disabled domain blocks lookup or yields a clear unsupported result.
10. Config version/updated timestamp are retained for provenance; invalid field mapping rejects.
11. Opt-out/contact policy blocks a prohibited contact independently of tone/response planning.
12. Current source sheet with ambiguous/missing physical headers is not remapped by guessed column names.

## 8. Acceptance gate

CFG-001 closes only when the logical schema is approved, physical mapping is supported by exact ordered headers, selection is by exact Business_ID, all missing/duplicate/malformed cases fail closed, and a no-I/O two-business regression verifies policy isolation. The current code/row inventory is not sufficient to declare CFG-001 complete.

This draft changes GitHub documentation only. No Sheet, workflow, sender, Qdrant or Product Indexer was modified or executed.
