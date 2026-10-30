# T-433 — Combined Business Config Physical Adapter + Strict Parser

**Date:** 2026-10-30  
**Status:** PASS_SCOPED_COMBINED_PHYSICAL_ADAPTER  
**Candidate workflow:** CRM T-433 Combined Business Config Physical Adapter - Synthetic No I/O  
**Workflow ID:** JuBMSVa7mduVlddg  
**Accepted version:** bd89f65f-1ae1-43eb-86c4-de7ce16c8eb7  
**Execution:** 3504 (manual; success)  
**Topology:** Manual Trigger → Code  
**Project:** Eren work (personal)  
**Post-run state:** inactive, activeVersionId=null; 2 nodes; no credentials; no external-I/O nodes.

## 1. Purpose and result

T-433 combines the recovered 20-column Business_Config_Master physical adapter fixture (T-431) with the strict JSON parser behavior accepted independently in T-432 and the exact-one active config resolver behavior from T-430.

**Accepted result: 14/14 cases PASS; 14/14 assertions PASS.**

This is a new, combined, isolated contract candidate. It does not overwrite T-431's historical PARTIAL_FAIL result or imply a main-workflow integration.

## 2. Accepted cases

| Case | Behavior | Result |
|---|---|---|
| T433-01 | Exact 20-column ordered physical row maps without positional loss | PASS |
| T433-02 | Exact trusted Business_ID selects the sole active row independent of row order | PASS |
| T433-03 | Inbound Business_ID spoof cannot override workflow/deployment-scoped trusted ID | PASS |
| T433-04 | No-match and inactive-only config rows fail closed | PASS |
| T433-05 | Multiple active rows for the trusted tenant return REJECTED_AMBIGUOUS | PASS |
| T433-06 | Product/Service/CRM/technical_specs domains, mappings, five relation rules, three indexer branches and three source branches parse and validate | PASS |
| T433-07 | greeting=true, emoji=false and offer_help=true are preserved exactly | PASS |
| T433-08 | The current A001-only `تومان` pilot fallback is explicitly identified as a legacy fallback, not a physical row field | PASS |
| T433-09 | The A001 fallback does not leak to B002; missing unit remains rejected | PASS |
| T433-10 | Malformed nested JSON is rejected with MALFORMED_JSON and is never replaced by an empty object | PASS |
| T433-11 | JSON array, null and primitive roots are rejected as INVALID_ROOT_TYPE | PASS |
| T433-12 | A missing required config container remains distinguishable from malformed JSON and is rejected by schema validation | PASS |
| T433-13 | A valid but empty nested object does not satisfy required domain-branch validation | PASS |
| T433-14 | Invalid boolean text is rejected rather than silently coerced to false | PASS |

## 3. Evidence and implementation rules

- The physical header sequence is the previously audited 20-column order: business_id, business_name, business_type, business_category, business_summary, business_areas, business_goals, supported_domains, response_tone, greeting_enabled, emoji_enabled, offer_help, domain_configs, field_mappings, relation_rules, indexer_configs, data_sources, config_version, config_status and config_updated_at.
- Nested JSON parsing now distinguishes OBJECT / PARSED_JSON / MISSING / MALFORMED_JSON / INVALID_ROOT_TYPE / INVALID_TYPE. Only valid plain objects are accepted for object containers.
- Required container and branch validation occurs after parsing; an absent required container or an empty but syntactically valid object is rejected.
- Boolean parsing accepts native booleans or exact textual TRUE/FALSE; it does not map arbitrary strings to false.
- Tenant selection uses a trusted workflow/deployment ID, exact equality and config_status=active; it rejects zero or multiple matches. Inbound Business_ID is not an identity source.
- The A001 price-unit fallback is retained only to reproduce the current pilot compatibility behavior. It is not validated as a generic pricing-unit policy or owner-approved source value.

## 4. Evidence limitations

- The test fixture uses the full A001 row recovered from the archived project conversation (2026-08-29) and the 20-header order from the prior read-only audit (2026-10-22). It is not a fresh read of the current Google Sheet.
- This does not establish current row freshness, active-row uniqueness in the live spreadsheet, credential health, workflow-scoped Business_ID operational provisioning, generic tenant isolation in the main graph, or the right value/schema for currency/amount units.
- It does not change or execute the main workflow and does not test the main workflow's current Build Business Profile node.
- No Google Sheets, CRM, Customer_State, Qdrant, HTTP, child workflow, Product Indexer, sender or customer-message path was accessed.

## 5. Main graph and safety read-back

After execution 3504:
- T-433 remains inactive/unpublished, `activeVersionId=null`, 2 nodes (Manual Trigger + Code), with no credential references.
- Main `bale_crm 2` remains at version `2876a51e-a8f6-4a2e-ac2a-15fab14e4f51`, inactive/unpublished, `activeVersionId=null`, 0 production triggers, 72 nodes.
- No main graph edit, Sheet/CRM/Customer_State/Qdrant write, Indexer execution, external request, real message or sender action occurred.

## 6. Next actions

1. Reconcile the previously completed owner/Gemini Business_Config_Master audit only if a specific decision requires a value not already in the archived project evidence; do not request a duplicate export or repeat the same audit.
2. Keep the main graph unchanged until the operational source of trusted workflow/deployment Business_ID and the current physical config/unit policy are actually established.
3. Enumerate only the genuinely uncovered Gate 10 A5 field combinations from accepted evidence; do not replay successful T-334–T-356 cases unchanged.
4. Preserve open real-source Gate 12, live caller transport, Group C durable persistence/identity and Product Indexer read-after-write proof as separate release gates.

