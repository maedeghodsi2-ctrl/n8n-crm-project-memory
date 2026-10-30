# T-430 — Exact-One Active Business Config Resolver (GEN-002 / CFG-001)

**Date:** 2026-10-30  
**Status:** PASS_SCOPED_SYNTHETIC_CONFIG_RESOLVER  
**Candidate workflow:** CRM T-430 Exact-One Active Business Config Resolver - Synthetic No I/O  
**Workflow ID:** MVXdM74yBOASvToR  
**Accepted version:** 14525564-9e38-4108-9d29-b32256577e17  
**Execution:** 3479 (manual; success)  
**Topology:** Manual Trigger → Build Synthetic Config Cases → Resolve Exact Active Config and Assert  
**Node count:** 3  
**Project:** Eren work (personal)  
**Post-run state:** inactive, activeVersionId=null; no credentials; no external-I/O nodes.

## 1. Accepted result

- **14/14 cases PASS**
- **26/26 assertions PASS**
- **0 failed assertions**
- Final candidate output: `PASS_SCOPED_SYNTHETIC_CONFIG_RESOLVER`

Candidate was read back after creation: 3 nodes, inactive/unpublished, no credentials.

## 2. Coverage

| Case | Scenario | Expected/accepted behavior |
|---|---|---|
| T430-01 | Target tenant not first in row order | Exact Business_ID selects the correct active config |
| T430-02 | Inactive duplicate exists beside one active row | Inactive row ignored |
| T430-03 | One active and multiple inactive rows | Exactly one active config accepted |
| T430-04 | Config rows reordered | Result is permutation-invariant |
| T430-05 | Trusted Business_ID missing | REJECTED_MISSING_BUSINESS |
| T430-06 | No exact active tenant match | CONFIG_NOT_FOUND; no cross-tenant fallback |
| T430-07 | Only inactive matching config | CONFIG_NOT_FOUND |
| T430-08 | Two active rows for same Business_ID | REJECTED_AMBIGUOUS; no first-row selection |
| T430-09 | Required currency/unit missing | REJECTED_INVALID_CONFIG |
| T430-10 | Response tone empty | REJECTED_INVALID_CONFIG |
| T430-11 | supported_domains has wrong type | REJECTED_INVALID_CONFIG |
| T430-12 | Requested domain outside tenant allow-list | REJECTED_UNSUPPORTED_DOMAIN |
| T430-13 | Explicit false booleans | False values preserved, not overwritten by defaults |
| T430-14 | Nested field_mappings has wrong type | REJECTED_INVALID_CONFIG |

The selected config in accepted cases is scoped to the exact requested Business_ID and exactly one active row. The resolver does not use row order as a tie-breaker and does not broaden tenant capabilities based on the request.

## 3. Contract established by this test

For a trusted requested Business_ID:

1. Identify exact Business_ID matches.
2. Retain only rows whose config_status is active.
3. Zero active matches → CONFIG_NOT_FOUND.
4. More than one active match → REJECTED_AMBIGUOUS.
5. Exactly one active match → validate required policy fields and typed nested configuration.
6. If the requested domain is not in that tenant's supported_domains allow-list → REJECTED_UNSUPPORTED_DOMAIN.
7. Otherwise return the exact selected config, preserving explicit false values.

This is a logical resolver contract. The synthetic field names include business_id, config_status, config_version, price_currency_unit, response_tone, supported_domains, greeting_enabled, emoji_enabled, offer_help, domain_configs, field_mappings, relation_rules and data_sources.

## 4. Limits — what this does NOT prove

- No physical Business_Config_Master column headers or positions were read.
- No live Spreadsheet/Google Sheets API access occurred.
- No real active tenant config row, row uniqueness, or trusted Business_ID source was verified.
- No main workflow node was changed or integrated.
- The existing main graph remains observed with a hard-coded A001 Identify Business node, an unfiltered Business_Config_Master read, and Build Business Profile using the first input item. T-430 does not repair these live/draft behaviors.
- No CRM, Customer_State, Product/Service source, Qdrant, Product Indexer, gateway, sender or external service was called.

## 5. Reuse rule

Reuse T-430 as accepted evidence. Do not rerun its 14 cases unchanged. Add tests only if a changed resolver contract or a genuinely new uncovered case requires them.

## 6. Next dependency

The next physical-source task is narrow: resolve the ordered 20-column header row of the existing Business_Config_Master export and identify which columns actually carry Business_ID, active status, currency/unit, response tone, supported domains and config version. Do not infer these positions from Code node expectations.

In parallel, the operational trusted Business_ID binding and approved source/ownership for the customer identity bridge remain unresolved. No sheet creation, column edit, migration, or main-workflow change is authorized by this spec.

## 7. Safety

No Google Sheet, CRM row, Qdrant item, Product Indexer, real message or sender path was modified or executed. The only execution was the isolated synthetic no-I/O candidate above.
