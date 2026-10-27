# T-411 — Identity Bridge Fail-Closed Contract Candidate

**Date:** 2026-10-27  
**Status:** PASS_SCOPED_LOCAL_SYNTHETIC_IDENTITY_CONTRACT  
**Scope:** Local JavaScript reference model using only the synthetic identity rows in CRM_Test_Data_Pack_V2.xlsx. This is not an n8n runtime test and does not close ID-001.

## Contract exercised

The identity key is the full composite:

Business_ID + Channel + Channel_Account_ID + Platform_User_ID → Customer_ID

The Business_ID must be bound from a trusted workflow/channel configuration. A customer message or a first matching source row is not a trusted tenant binding. Platform_User_ID is channel-native and remains separate from Customer_ID. Identity identifiers are treated as strings without generic numeric coercion.

The resolver accepts only one active mapping for the complete composite and exactly one canonical customer row for that Customer_ID. It verifies that the customer row matches the same business, channel, account and platform ID. Missing, inactive, duplicate, malformed, ambiguous or cross-scope mappings fail closed with no Customer_ID and null scope.

## Results

**21/21 cases PASS; 42/42 assertions PASS.** Cases include:
- A001 and B002 using the same platform ID, with the full trusted scope resolving to distinct customer IDs.
- Missing business/channel/account/platform ID and message-inferred business scope.
- Unknown ID, wrong account/channel, business/account mismatch and no cross-business fallback.
- Inactive-only binding; duplicate active binding to different or same customer; missing customer row; duplicate canonical customer ID; cross-business customer mapping.
- Numeric platform ID (no coercion), legacy User_ID-only input and invalid input shape.

## Exact boundaries

- Source fixtures: V2_Identity_Map has eight synthetic bindings; V2_Customers has eight synthetic scoped customer records.
- Candidate-only field: scope_source=trusted_workflow_config is a test contract field, not a verified production field name or current main-workflow input.
- The synthetic identity map is not an approved physical source. DATA-008, ID-001, DATA-010, CFG-001 and the physical source crosswalk remain open.
- No n8n, Google Sheets, CRM, Qdrant, HTTP gateway, caller, sender or external I/O was invoked or changed.

## Next gate

After read-only n8n access returns, reconcile the current main workflow and harness versions. If no newer accepted runtime evidence exists, run T-407/T-408/T-409 in a separate inactive/unpublished no-I/O harness. Separately approve the physical identity source and fail-closed scope path before integration. T-411 is contract-only evidence and does not establish release readiness.

## Evidence

- Source: tests/t411_identity_bridge_contract_candidate.js
- Report: backups/t411_identity_bridge_contract_2026-10-27.json
- Related contract: phase-specification/39_ID_001_IDENTITY_BRIDGE_CONTRACT_DRAFT_2026-10-22.md
