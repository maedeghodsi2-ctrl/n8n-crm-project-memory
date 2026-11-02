# Phase 1 extractor envelope validator — synthetic candidate run 2026-11-02

**Status:** PASS_CANDIDATE (not accepted production tests)  
**Workflow:** Phase 1 — Essential State Extractor / Merge — Synthetic No-I/O Harness  
**Workflow ID:** bYak3Vn29dUg1oUA  
**Candidate:** v0.4 / current draft version to be read back  
**Execution:** 3835 (manual)  
**Result:** 42/42 cases PASS, 87/87 assertions PASS  
**External I/O:** false; Sheets read/write false; live provider false; Groq/LLM call false; main workflow untouched; activation/publication false.

## 1. Added output validation coverage

The existing v0.3 candidate already covered deterministic merge, event-store separation, scoped idempotency, asynchronous delivery callback/replay, state-version conflicts, provenance, case-resolution rules, no-op semantics, and five-turn clipping.

v0.4 adds an in-memory validator for the Phase 1 extraction envelope defined in Spec 107. It receives a synthetic raw model-output string and trusted envelope metadata; it does not call a model.

Additional cases:
27. Valid schema-compliant extractor envelope accepted.
28. NO_CHANGE envelope accepted but merge is disabled.
29. Malformed JSON rejected.
30. Array/scalar root rejected.
31. Markdown-fenced JSON rejected rather than silently stripped.
32. Business/customer identity mismatch rejected against trusted input.
33. Stale/mismatched State_Version rejected.
34. Unknown delta field (e.g. analysis-only Customer_Insights) rejected.
35. Fact without source reference rejected.
36. Inferred preference cannot be promoted to active/explicit.
37. Model cannot mark a request part answered_delivered; Guard/delivery layer owns this.
38. Complaint closure requires source-verified resolution evidence and resolution reference.
39. False and zero values remain valid values.
40. Duplicate fact keys in one delta rejected.
41. source_verified evidence must have verified claim_status.
42. FAILED / REVIEW_REQUIRED outputs never authorize merge.

## 2. Validator contract

- Required root metadata: contract_version, extraction_status, business_id, customer_id, turn_id, inbound_message_id, expected_state_version, delta and provenance.
- contract_version must be phase1-fast-state.v1.
- Extraction status allowed: NO_CHANGE, EXTRACTED, PARTIAL, REVIEW_REQUIRED, FAILED.
- Identity and expected version must exactly match trusted runtime envelope; the model cannot choose or change them.
- Delta accepts only: current_request, facts, needs, preferences, active_cases, open_questions, domain_interactions, feedback_event, conversation_summary_update, memory_summary_update.
- Unknown root/delta/item fields are rejected; they are not silently dropped.
- Facts, needs, preferences, cases, open questions, domain interactions and feedback are shape-/enum-/provenance-checked.
- Facts and preference values may be false or zero; null/empty values are no-op/invalid as appropriate.
- Inferred facts/preferences must remain tentative.
- Request-part status from the model cannot be answered_delivered or response_prepared; those lifecycle transitions are owned by Guard/delivery processing.
- Any schema error fails the whole delta closed; no partial unvalidated item is merged.
- FAILED, REVIEW_REQUIRED and NO_CHANGE do not authorize state merge.

## 3. What this PASS does not prove

- It does not call Groq or any LLM and does not prove the prompt reliably extracts the correct fields from Persian conversation context.
- It does not prove physical mapping of original Customer_State/CRM_Final.
- It does not resolve Opt_Out/Contact_Preference semantics.
- It does not prove Bale client delivery/read receipts exist.
- It does not prove Google Sheets or any other backing store provides atomic compare-and-set/concurrency safety.
- It does not authorize Sheet writes, main execution, real send/receive, activation/publication or production use.

## 4. Count discipline

- Current candidate execution: **42 cases / 87 assertions PASS_CANDIDATE** (Execution 3835).
- Previous candidate runs are development history; only 3835 is current.
- Accepted Response Builder baseline remains **44 groups / 542 assertions PASS_SCOPED through T-494**; never add candidate assertions to that number.
- No accepted Phase 1 production implementation test group is claimed.

## 5. Next

1. Run the short Gemini contradiction-correction audit (Spec 113) for Recent_Turns/fixed slots, opt-out/contact fields, Business_Profile value parity, strict CSV parser and live metadata availability.
2. Freeze the logical envelope/schema and lifecycle semantics.
3. Design the actual compact Groq extraction prompt/agent against the fixed contract; preserve trusted identity/version outside model control.
4. Test model output parsing/validation with real but synthetic Persian cases and adversarial invalid outputs, still without Sheet/provider I/O.
5. Decide persistence serialization/transactions before preparing any physical Sheet write.
