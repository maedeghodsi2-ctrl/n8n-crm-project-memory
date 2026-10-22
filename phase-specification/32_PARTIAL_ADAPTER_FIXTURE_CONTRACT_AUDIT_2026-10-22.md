# Partial Adapter Fixture Contract Audit — 2026-10-22

**Status:** PARTIAL_FIXTURE_CONTRACT_AUDIT_NOT_ADAPTER_RUNTIME  
**n8n workflow:** `Qa8xMXYYBfOLI4cD` — CRM — Adapter Fixture FX-001 to FX-004 Integrity Audit (Synthetic, No I/O)  
**Execution:** 3114 — success  
**Evidence:** [Execution 3114 JSON](../backups/fx_adapter_fixture_partial_audit_execution3114_2026-10-22.json)

## Scope

Only FX-001 through FX-004 were fully visible in the user's message. The message stopped inside FX-005, so this is not an audit of all 18 fixtures and did not execute the adapter implementation.

The audit workflow has two nodes, remains inactive/unpublished, uses no credentials, and performs no external I/O. Execution 3114 reported 8/8 basic structural assertions and 9 findings: 5 blockers, 4 other findings. These are findings about the received expected fixtures and existing contract alignment—not adapter runtime PASS/FAIL results.

## Blockers to resolve before actual-vs-expected runtime comparison

1. **FX-002 rejection still has a populated expected context.** The expected status is `REJECTED_MISSING_BUSINESS`, but the expected object retains customer placeholders and current inbound. Prefer `context: null` or a rejection envelope that cannot be consumed by downstream answer agents.
2. **FX-004 rejection still has a populated expected context.** The expected status is `REJECTED_MISSING_CUSTOMER`, but the expected object remains populated. Keep rejection fail-closed.
3. **FX-003 asserts `Response_Status: sent` without supporting source evidence.** The visible legacy row has no `Response_Status`, `Assistant_Response`, or `Last_Response_At`. Do not infer a sent status.
4. **Summary count contradicts its ID list.** The report says 10 ACCEPTED but names 13 IDs.
5. **The expected canonical schema differs from the current T-396 adapter contract.** The existing contract output includes `business_id`/`User_ID`, a Preferences object, a wrapped Recent_Turns object, and a Purchase_History snapshot object. These differ from visible Gemini expected structures using `Business_ID`/`Customer_ID`, Preferences arrays, Recent_Turns arrays, and Purchase_History arrays. Choose and document one canonical contract before comparing runtime values.

## Other findings

- **FX-001 — current-turn de-duplication:** its source row and current inbound share `Turn_ID` and `Inbound_Message_ID`, but expected Recent_Turns is empty. The adapter should explicitly exclude the current inbound from historical turns; current T-396 code does not explicitly filter those IDs.
- **FX-001 — identity namespaces:** canonical `Customer_ID=CUST_SYN_001` differs from legacy platform `User_ID=900001`. Preserve both namespaces and define the binding/mapping rule.
- **FX-003 — tenant decoy is missing from the visible input:** the scenario claims a same-ID collision across businesses, but only one tenant row is shown. Add a second-tenant decoy row or a paired fixture so the negative assertion is executable.
- **FX-003 — expected intent/needs are unsourced:** `Needs=["سرفصل پایتون"]` and `currentIntent="course_inquiry"` do not come from explicit fields in the visible row. Clarify whether a separate intent extractor is responsible; do not attribute it to deterministic mapping without provenance.

## Next action

Retrieve the remaining fixture rows in batches of two using [prompt #31](31_GEMINI_READBACK_ADAPTER_FIXTURE_PACK_BATCH_PROMPT.md), without changing Sheets. Once FX-005 through FX-018 are actually received, validate all fixture JSON, settle the canonical schema and fail-closed expected-output contract, then create a separate no-I/O runtime comparator. Do not mark the adapter as passed from this partial static audit.
