# T-431 — Business_Config_Master Physical Adapter Compatibility

**Date:** 2026-10-30  
**Status:** PARTIAL_FAIL (9/10 synthetic assertions passed)  
**Candidate workflow:** CRM T-431 Business Config Physical Adapter Compatibility - Synthetic No I/O  
**Workflow ID:** Dckq1Z4TU69xIGOe  
**Version:** 90d4d7a4-6948-4e83-8cc8-0a804ab83af8  
**Execution:** 3499 (manual; workflow execution success, test result partial fail)  
**Topology:** Manual Trigger → Code  
**Project:** Eren work (personal)  
**Post-run state:** inactive, activeVersionId=null; no credentials; no external-I/O nodes.

## 1. Purpose and result

T-431 connected the archived, full A001 Business_Config_Master row (2026-08-29) to the **current** main-workflow Build Business Profile adapter semantics and the previously accepted T-430 resolver requirements. This was synthetic/in-memory only; no live Sheet API read was possible.

- **9/10 cases PASS; 1/10 FAIL.**
- The n8n test workflow itself executed successfully as Execution 3499.
- The failure is substantive: the current adapter silently converts malformed nested JSON to an empty object, and the T-430-style validation then accepts that empty object. This violates fail-closed config validation.
- No main workflow, Google Sheet, CRM/Customer_State, Qdrant, Product Indexer, HTTP gateway, message, or sender path was modified or executed.

## 2. Test coverage

| Case | Result | Evidence |
|---|---|---|
| T431-01 | PASS | 20 physical headers align with 20 cells in the archived row. |
| T431-02 | PASS | Exact trusted A001 ID selects A001 even when another tenant row is first. |
| T431-03 | PASS | Simulated inbound B002 cannot override trusted workflow-scoped A001. |
| T431-04 | PASS | No matching tenant and inactive-only match both fail closed as CONFIG_NOT_FOUND. |
| T431-05 | PASS | Two active A001 rows return REJECTED_AMBIGUOUS. |
| T431-06 | PASS | Nested structures parse: domain_configs (product/service/crm/technical_specs), field_mappings (product/service/crm), five product_to_service rules, three indexer configs and three data sources. |
| T431-07 | PASS | Explicit response booleans preserve greeting=true, emoji=false and offer_help=true. |
| T431-08 | PASS | A001 satisfies the current synthetic required-unit check only because the live code has an A001-only pilot fallback to "تومان"; no such field exists in the physical 20-column row. |
| T431-09 | PASS | A different tenant does not inherit A001's pilot currency fallback and fails validation without an explicit unit. |
| T431-10 | FAIL | Malformed domain_configs JSON becomes {} in the live parseObject helper; the current T-430-like check accepts it instead of rejecting malformed config. |

Execution 3499 returned workflow status success but the embedded test status PARTIAL_FAIL, 9/10.

## 3. Fresh main-workflow graph findings

Read-only live graph inspection of bale_crm 2:

- Workflow ID 5JoiNHqrA5YFLnYS; version 2876a51e-a8f6-4a2e-ac2a-15fab14e4f51; 72 nodes; last update 2026-10-23T11:54:52.041Z.
- active=false, activeVersionId=null, triggerCount=0.
- Identify Business still hardcodes const BUSINESS_ID = "A001"; its comments identify this as a test constant and say the final ID should come from workflow-owned configuration.
- Load Business Profile reads the existing Bale_CRM_Test spreadsheet (ID 13lzf5dHPRnVM2TNbVsdQLMPtvDxtw9zTsNV-TWHYlh4), tab Business_Config_Master (gid 925179641), but current parameters contain no Business_ID or active-status filter.
- Build Business Profile uses only $input.first(), rather than proving exact-one row selection. parseObject catches JSON errors and returns {} silently.
- The node has an A001-only price-unit fallback: price_currency_unit from source if present, otherwise "تومان" only when business_id === "A001". The historic physical row has no price_currency_unit column and its nested JSON contains no such property.
- Merge1 combines Build Customer Context and Build Business Profile by position. The main graph does not call/integrate the accepted T-430 resolver.
- Request Validator consumes business_config, but does not replace the missing exact-one physical row selection.
- No main workflow changes were made.

## 4. Google Sheets read access blocker

The Google Sheets v4.7 node's sheet/read schema was inspected. A candidate read configuration with:
- business_id = {{$json.workflow_business_id}}
- config_status = active
- combineFilters = AND
- returnAllMatches = returnAllMatches

passed n8n node-schema validation.

This candidate was **not executed**. Existing available credentials failed:
- Google Sheets account (credential ID oPyLUTsUiJxIxZKG): service reported that it needs to be reconnected.
- Google Sheets account 2 (credential ID xBQv7jKUavCJLkdD): service reported that it has no access token.

These credential errors are distinct from n8n MCP connectivity. The n8n MCP read path was restored after a 5-second wait/retry; it successfully read the main and test workflows.

## 5. Physical schema and currency decision

The archived row and the 2026-10-22 physical-header audit support the 20-column layout. Historical row values remain freshness-qualified; they do not prove the current live Sheet contents or active-row uniqueness.

There is no established physical top-level currency/unit field, and none was present in the recorded nested domain configuration. Do not generalize the A001-only fallback to other tenants. Decide the canonical unit metadata shape only after the current live row is readable and the priced domains are mapped; keep T-430's fail-closed validation rather than weakening it silently.

## 6. Next action

1. Reconnect one authorized Google Sheets credential in n8n.
2. Read only Bale_CRM_Test / Business_Config_Master, filtered by the trusted workflow/deployment Business_ID and config_status=active using AND, returning all matches.
3. Verify current 20-header parity, the current A001 row/nested structures, and the exact active-match count. Do not request another export; the historical row is already available.
4. Decide the currency/amount-unit representation based on the actual configuration contract. Do not infer it from an example price.
5. Correct the adapter design to reject malformed JSON explicitly, select exactly one active row, and consume a trusted workflow/deployment-scoped Business_ID. Only then plan a narrowly scoped main-graph integration; keep it inactive and do not run it.
6. Do not rerun T-430 or T-431 unchanged. Any additional test should target the changed strict parsing/adapter contract.

## 7. Safety and evidence boundaries

- T-431 was an isolated two-node synthetic workflow with no credentials or external I/O. It remains inactive/unpublished.
- Main bale_crm 2 remains inactive/unpublished and unchanged.
- No live Google Sheets row was read because both available Google Sheets credentials failed.
- No Sheet/CRM/Customer_State/Qdrant write, Product Indexer execution, live child/gateway, sender, or real customer-message path was invoked.
