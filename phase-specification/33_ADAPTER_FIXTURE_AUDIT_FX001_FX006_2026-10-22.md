# Adapter Fixture Contract Audit Update — FX-001 to FX-006 (2026-10-22)

**Status:** PARTIAL_FIXTURE_CONTRACT_AUDIT_NOT_ADAPTER_RUNTIME  
**Latest n8n execution:** 3122 — success  
**Harness:** [CRM — Adapter Fixture FX-001 to FX-006 Integrity Audit (Synthetic, No I/O)](https://desktop-60tp8ff.tail10f800.ts.net/workflow/Qa8xMXYYBfOLI4cD)  
**Evidence:** [Execution 3122 JSON](../backups/fx_adapter_fixture_audit_execution3122_2026-10-22.json)

## Latest result

The audit now includes six fully received fixture rows: FX-001 through FX-006. It recorded **12/14 structural assertions passing**, with two failed assertions directly detecting missing input needed by the context-window scenarios. There are 15 total findings, 9 classified as blockers. This is a static audit of the fixture contracts, not execution of the CRM adapter or the main workflow.

## New FX-005 finding — five recent turns

The expected output contains TURN_SYN_202 through TURN_SYN_206, but `Input_Legacy_Row_JSON` contains only `User_ID=900005` and the current customer message. Neither those five historical exchanges nor excluded TURN_SYN_201 appears in an input field. The fixture cannot test sorting/truncation or generate this expected history as provided.

Also, Expected_Context_JSON says `Response_Status=sent` even though the supplied input has no response status, assistant response, or last-response time. Canonical Customer_ID `CUST_SYN_005` is not explicitly bridged to platform User_ID `900005`.

## New FX-006 finding — incomplete turn

The scenario describes incomplete `TURN_SYN_301`, but the supplied legacy input contains only the current message associated with `TURN_SYN_302`. There is no TURN_SYN_301 row and no `Assistant_Response` field on that turn to exclude. Consequently, the negative assertion cannot actually be tested. Expected `Response_Status=sent` is also unsupported because there is no response evidence and `Last_Response_At` is null. The platform User_ID `900006` is not mapped explicitly to canonical Customer_ID `CUST_SYN_006`.

## Carried-forward blockers

- FX-002 and FX-004 have rejected adapter statuses but populated expected contexts. Use a null/non-consumable context on rejection.
- FX-003 expects `Response_Status=sent` without source evidence and lacks the other-tenant decoy row needed to execute its isolation assertion. Expected intent/needs are not explicit legacy fields.
- The earlier summary says 10 accepted fixtures while listing 13 IDs.
- The expected canonical schema is not aligned with the existing T-396 adapter output contract. Settle one schema before meaningful runtime comparison.

## Next action

Continue read-back [prompt #31](31_GEMINI_READBACK_ADAPTER_FIXTURE_PACK_BATCH_PROMPT.md) with **FX-007 and FX-008**. Continue in pairs through FX-018 without editing Sheets. After all 18 rows are received, check JSON validity, source completeness, provenance, identity bridge, tenant isolation, and the canonical schema. Add actual history inputs to the window fixtures or correct their expected claims before running a no-I/O adapter comparator.

The audit workflow remains inactive/unpublished, 2 nodes, no credentials/no external I/O. Main workflow `bale_crm 2` remains untouched.
