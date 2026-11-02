# Phase 1 fast-state synthetic harness — candidate run 2026-11-02

**Status:** PASS_CANDIDATE (not accepted production tests)  
**Workflow:** Phase 1 — Essential State Extractor / Merge — Synthetic No-I/O Harness  
**Workflow ID:** bYak3Vn29dUg1oUA  
**Candidate version:** f9a8cf33-03cb-4661-bf66-7c8336f53a12  
**Execution:** 3830 (manual)  
**Result:** 23/23 cases PASS, 64/64 assertions PASS  
**External I/O:** false; Sheets read/write false; live provider false; main workflow untouched; activation/publication false.

## 1. What the harness tests

The harness uses deterministic synthetic extraction deltas. It tests the validator/merge/lifecycle contract, not LLM extraction quality.

Covered cases:
1. Provider acceptance is not delivery.
2. Immediate delivery confirmation requires authoritative receipt/source/time.
3. Claimed delivered without evidence fails closed.
4. Scoped inbound retry is idempotent.
5. Identical message text with a different inbound ID remains a new event.
6. Explicit preference outranks inferred preference.
7. Facts without provenance are rejected.
8. Customer-reported purchase is not promoted to source-verified.
9. Assistant promise does not close a complaint.
10. Case resolution requires resolution evidence.
11. Null/empty values are no-op; false and zero are preserved.
12. State-version conflict preserves the event separately without stale projection overwrite.
13. Recent_Turns normalizes to max five and excludes failed/incomplete items.
14. Failed/unknown delivery is excluded from Recent_Turns.
15. Extractor failure preserves inbound and final response for replay.
16. Business/channel-account scope separates idempotency keys.
17. Multi-part requests preserve unresolved parts.
18. Missing scoped identity fails closed.
19. Asynchronous delivery confirmation updates the state projection.
20. Delivery callback retry is idempotent.
21. Delivery conflict can be replayed after conflict reconciliation.
22. Orphan delivery confirmation fails closed.
23. Event store and Customer_State are independent entities.

## 2. Architectural corrections made during testing

The preliminary candidate (execution 3829, 19/50) was deliberately superseded and is not the current baseline. Review identified that it embedded Conversation_Log inside Customer_State and did not preserve inbound events independently during state-version conflict.

Candidate v0.2 corrected this:
- Event store (turn records and delivery events) is independent from the Customer_State projection.
- Inbound event is retained even when projection merge returns a version conflict.
- Delivery confirmation has its own event ID/idempotency and can arrive asynchronously after the inbound turn.
- A delivery callback conflict preserves evidence and can be replayed without appending a second delivery event.
- Recent_Turns is strictly capped to five complete delivered exchanges.
- The projection only marks request parts answered_delivered after validated delivery evidence.

## 3. What this PASS does not prove

- It does not test live LLM/Groq extraction, extraction prompt quality or malformed model output handling.
- It does not prove the physical mapping of original Customer_State/CRM_Final columns.
- It does not resolve BD/BE/Automation_State opt-out/contact semantics.
- It does not prove the actual messaging provider supports a delivery-confirmed webhook/receipt with authoritative semantics.
- It does not prove atomic concurrency control, a single-writer queue, or transaction guarantees.
- It does not authorize Google Sheets writes, main-workflow execution, activation/publication, real message send/receive, or production use.

## 4. Current project count discipline

- Existing accepted Response Builder suite remains **44 groups / 542 assertions PASS_SCOPED through T-494**.
- This Phase 1 harness is kept separately as **23 cases / 64 assertions PASS_CANDIDATE**.
- Do not add these assertions to the Response Builder total or call the extractor complete.
- No accepted Phase 1 implementation-test group is claimed until the logical schema, source mapping, and isolated implementation are finalized and reviewed.

## 5. Next step

Run the bounded Gemini read-only follow-up described in the current conversation. Reconcile actual Recent_Turns.items, opt-out/contact fields, CRM_Final event/snapshot structure, Business_Profile key overlap and strict CSV parsing. Then freeze the schema/lifecycle contract, extend the no-I/O harness with any newly discovered edge cases, and only then implement the isolated production-shaped extractor candidate.