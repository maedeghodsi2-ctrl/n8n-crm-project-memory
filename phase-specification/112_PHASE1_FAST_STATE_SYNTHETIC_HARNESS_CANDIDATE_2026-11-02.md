# Phase 1 fast-state synthetic harness — candidate run 2026-11-02

**Status:** PASS_CANDIDATE (not accepted production tests)  
**Workflow:** Phase 1 — Essential State Extractor / Merge — Synthetic No-I/O Harness  
**Workflow ID:** bYak3Vn29dUg1oUA  
**Current candidate:** v0.4 / execution 3835  
**Result:** 42/42 cases PASS, 87/87 assertions PASS  
**External I/O:** false; Sheets read/write false; live provider false; Groq/LLM call false; main workflow untouched; activation/publication false.

## 1. Test coverage

The deterministic synthetic harness covers:
- scoped inbound idempotency using Business_ID + Channel + Channel_Account_ID + Conversation_ID + Inbound_Message_ID;
- separation of Conversation_Log event store and Customer_State projection;
- state-version conflict, event retention and replay;
- provider acknowledgement vs recipient delivery/read;
- asynchronous delivery-confirmation event idempotency and replay;
- Recent_Turns max-five clipping and exclusion of unproven legacy items;
- explicit vs inferred preference;
- evidence/provenance and customer_reported vs source_verified;
- complaint resolution evidence;
- no-op null/empty vs valid false/zero;
- multi-part request preservation and missing identity fail-closed;
- strict extraction envelope parsing/schema/identity/version/provenance validation;
- rejection of unknown fields, duplicate facts, malformed JSON, wrong root, invalid enums, model attempts to mark answered_delivered, and unverified case resolution;
- FAILED / REVIEW_REQUIRED / NO_CHANGE never authorize merge.

See Spec 114 for the detailed output-validator tests and contract.

## 2. Candidate progression

- Execution 3829: preliminary v0.1, 19 cases / 50 assertions; superseded after architecture review.
- Execution 3830: v0.2, 23 cases / 64 assertions PASS_CANDIDATE; corrected event-store separation and asynchronous delivery flow.
- Execution 3831: 26 cases, one fixture failure; excluded.
- Execution 3832: 26 cases / 67 assertions PASS_CANDIDATE; event fixture fix, pre-Conversation_ID scope.
- Execution 3834: 26 cases / 67 assertions PASS_CANDIDATE; final v0.3 added Conversation_ID to idempotency and Recent_Turns proof.
- Execution 3835: current v0.4, 42 cases / 87 assertions PASS_CANDIDATE; adds extraction envelope validator.

Only execution 3835 is the current candidate baseline.

## 3. Current workflow safety state

Workflow bYak3Vn29dUg1oUA has only a Manual Trigger and Code node, no credentials, no Sheets/HTTP/provider integrations, no connection to main bale_crm 2, and remains inactive/unpublished. Executions are manual and synthetic. The main workflow and original Sheets have not been touched by this harness.

## 4. Limitations / acceptance discipline

- No Groq/LLM call was made; extraction quality and Persian prompt quality remain untested.
- No live Sheet mapping, physical write, provider delivery receipt/read callback or concurrency mechanism has been tested.
- This is PASS_CANDIDATE only. Accepted Response Builder baseline remains 44 groups / 542 assertions PASS_SCOPED through T-494. Do not combine counts.
- No accepted Phase 1 implementation-test group or production-readiness claim is made.

## 5. Next action

Run the bounded Gemini correction audit in Spec 113, freeze logical schema/lifecycle semantics, then build the actual lightweight extractor prompt/agent with trusted identity/version outside model control. Test Persian synthetic messages and invalid/adversarial outputs without external I/O before any physical persistence work.
