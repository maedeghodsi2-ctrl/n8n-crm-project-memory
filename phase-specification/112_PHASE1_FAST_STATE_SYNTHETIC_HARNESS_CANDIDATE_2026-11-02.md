# Phase 1 fast-state synthetic harness — candidate run 2026-11-02

**Status:** PASS_CANDIDATE (not accepted production tests)  
**Workflow:** Phase 1 — Essential State Extractor / Merge — Synthetic No-I/O Harness  
**Workflow ID:** bYak3Vn29dUg1oUA  
**Current candidate version:** 875c67b2-3da5-48af-a927-145c7deae072  
**Final execution:** 3834 (manual)  
**Result:** 26/26 cases PASS, 67/67 assertions PASS  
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
13. Recent_Turns normalizes to max five and excludes failed/incomplete/unproven legacy items.
14. Failed/unknown delivery is excluded from Recent_Turns.
15. Extractor failure preserves inbound and final response for replay.
16. Business/channel-account scope separates events.
17. Multi-part requests preserve unresolved parts.
18. Missing scoped identity fails closed.
19. Asynchronous delivery confirmation updates the state projection.
20. Delivery callback retry is idempotent.
21. Delivery conflict can be replayed after conflict reconciliation.
22. Orphan delivery confirmation fails closed.
23. Event store and Customer_State are independent entities.
24. Same provider message ID in different conversations remains a distinct event.
25. Same delivery event ID in different conversations remains distinct.
26. Legacy Recent_Turns items without inbound ID and authoritative delivery evidence are excluded.

## 2. Architectural refinements

- Event store (turn records and delivery events) is independent from the Customer_State projection.
- Inbound event is retained even when projection merge returns a version conflict.
- Delivery confirmation has its own event ID/idempotency and can arrive asynchronously after the inbound turn.
- A delivery callback conflict preserves evidence and can be replayed without appending a second delivery event.
- Inbound idempotency key is:
  `Business_ID + Channel + Channel_Account_ID + Conversation_ID + Inbound_Message_ID`.
- For Bale, Conversation_ID maps to Chat.id because Message.message_id is unique within that conversation. Platform_User_ID remains separate for customer identity mapping.
- Recent_Turns import and eligibility require Turn_ID, Conversation_ID, Inbound_Message_ID, both message texts and authoritative delivery status + receipt/reference + confirmation timestamp + source reference.
- Recent_Turns is strictly capped to five complete eligible exchanges; legacy items without the above proof are not promoted.
- The projection only marks request parts answered_delivered after validated delivery evidence.

## 3. What this PASS does not prove

- It does not test live LLM/Groq extraction, extraction prompt quality or malformed model output handling.
- It does not prove physical mapping of original Customer_State/CRM_Final columns.
- It does not resolve BD/BE/Automation_State opt-out/contact semantics.
- It does not prove the actual Bale integration in use has an outbound client-delivery/read callback. Official Bot API sendMessage success returns a Message object; that is a send acknowledgement, not proof of recipient receipt/read. The public Bot API docs reviewed do not document a separate outgoing delivery/read receipt.
- It does not prove atomic concurrency control, a single-writer queue, or transaction guarantees.
- It does not authorize Google Sheets writes, main-workflow execution, activation/publication, real message send/receive, or production use.

## 4. Project count discipline

- Existing accepted Response Builder suite remains **44 groups / 542 assertions PASS_SCOPED through T-494**.
- This Phase 1 harness is kept separately as **26 cases / 67 assertions PASS_CANDIDATE** (Execution 3834).
- Preliminary executions 3829 (19/50), 3830 (23/64), 3831 (26 cases, one fixture failure) and 3832 (after fixture fix, pre-conversation-scope) are historical development runs; only 3834 is the current candidate baseline.
- Do not add candidate assertions to the Response Builder total or call the extractor complete.
- No accepted Phase 1 implementation-test group is claimed until logical schema, source mapping, LLM extraction, and persistence strategy are finalized and reviewed.

## 5. Next step

Run the bounded Gemini contradiction-correction prompt supplied in the current conversation. Resolve Recent_Turns/fixed-slot alignment, opt-out/contact semantic contradiction, Business_Profile key/value parity and strict CSV parsing. Then freeze the logical schema/lifecycle contract, build the production-shaped extractor output validator and no-I/O candidate, and decide the persistence/serialization strategy before any physical Sheet write.
