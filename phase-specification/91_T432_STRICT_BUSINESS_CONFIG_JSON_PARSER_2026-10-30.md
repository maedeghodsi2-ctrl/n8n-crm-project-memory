# T-432 — Strict Business Config JSON Parser Contract

**Date:** 2026-10-30  
**Status:** PASS_SCOPED_STRICT_CONFIG_JSON_PARSER  
**Candidate workflow:** CRM T-432 Strict Business Config JSON Parser - Synthetic No I/O  
**Workflow ID:** G1L067SN8UvVJdSr  
**Accepted version:** 55f80d5a-d290-401c-b9f9-9bf41296ccc6  
**Execution:** 3500 (manual; success)  
**Topology:** Manual Trigger → Code  
**Project:** Eren work (personal)  
**Post-run state:** inactive, activeVersionId=null; no credentials; no external-I/O nodes.

## 1. Accepted result

- **8/8 cases PASS**
- **8/8 assertions PASS**
- Final candidate output: `PASS_SCOPED_STRICT_CONFIG_JSON_PARSER`.

T-432 is a focused follow-up to T-431's single failed case. It defines strict parsing behavior for nested JSON containers; it does not integrate the parser into the main workflow.

## 2. Accepted parser behavior

| Input shape | Accepted behavior |
|---|---|
| JSON string whose root is a plain object | Parse and return object |
| Already-parsed plain object | Accept unchanged |
| Malformed JSON string | Reject with `MALFORMED_JSON`; do not substitute `{}` |
| JSON array root | Reject with `INVALID_ROOT_TYPE` |
| JSON null root | Reject with `INVALID_ROOT_TYPE` |
| JSON primitive/boolean root | Reject with `INVALID_ROOT_TYPE` |
| Explicit Boolean false in a valid object | Preserve false |
| Missing optional container | Represent distinctly as `MISSING`; schema policy decides whether that field is required |

This keeps parse failure distinct from an absent optional value and prevents malformed configuration from being silently accepted as an empty object.

## 3. Coverage

- T432-01: valid object JSON string parses — PASS.
- T432-02: parsed plain object accepted unchanged — PASS.
- T432-03: malformed JSON returns explicit failure and null value — PASS.
- T432-04: array root rejected — PASS.
- T432-05: null root rejected — PASS.
- T432-06: primitive/boolean root rejected — PASS.
- T432-07: true/false policy values preserved — PASS.
- T432-08: missing optional field distinguished from malformed JSON — PASS.

## 4. Limits

- Synthetic parser contract only. It does not prove current live Sheet values, source credential access, active-row uniqueness, or main-workflow integration.
- No credentials, Sheet, CRM, Customer_State, Qdrant, HTTP, child workflow, message, or sender were accessed.
- T-431 remains PARTIAL_FAIL overall until the main adapter uses strict parse behavior and the live physical row is re-read.
- T-430 remains accepted logical resolver evidence; it was not repeated.

## 5. Next action

Reconnect one authorized Google Sheets credential, then read only the existing Business_Config_Master row using the schema-validated exact `business_id` plus `config_status=active` AND filters and return all matches. Reconcile current row/unit values and only then design the minimal main-graph integration using:
1. trusted workflow/deployment-scoped Business_ID;
2. exact-one active row selection;
3. strict JSON parser behavior from T-432;
4. explicit price/amount-unit policy supported by the real config source.

Keep `bale_crm 2` inactive; do not run or publish it before separate approval and validation.
