# Phase 1 extractor envelope validator and provider-accepted turn policy — candidate v0.5 (2026-11-02)

**Status:** PASS_CANDIDATE  
**Workflow:** Phase 1 — Essential State Extractor / Merge — Synthetic No-I/O Harness  
**Workflow ID:** bYak3Vn29dUg1oUA  
**Execution:** 3837 (manual)  
**Result:** 46/46 cases PASS, 102/102 assertions PASS  
**Workflow safety:** inactive, activeVersionId null, two nodes (Manual Trigger + Code), no credentials, no Sheets/API/provider I/O, no main workflow mutation, no activation/publication.

## 1. Revised lifecycle contract

The prior v0.4 required authoritative recipient-delivery receipt before a turn could enter Recent_Turns. v0.5 replaces that rule with successful provider send acceptance:
- send_status=accepted requires successful provider result plus provider_message_id, send_accepted_at and send_acceptance_source_ref.
- Recipient_Delivery_Status and Recipient_Read_Status remain independent; both default to unknown without authoritative evidence.
- Recent_Turns contains the five most recent complete pairs with provider-accepted outbound responses. It does not claim recipient delivery/read.
- Failed and unknown send outcomes are excluded.
- Request parts progress to response_sent after provider acceptance, not recipient-delivered.
- Last_Response_Accepted_At and Last_Recipient_Delivered_At are separate; legacy Last_Response_At remains read-only until physical mapping is approved.
- An ambiguous send outcome is not blindly retried; duplicate scoped turn remains idempotent.

## 2. Cases 1–42 retained

v0.5 retains the merge/lifecycle and extractor-envelope validation cases:
- scoped idempotency with Conversation_ID;
- event store separated from Customer_State;
- state-version conflict and replay;
- provenance and evidence classes;
- source-verified versus customer-reported purchase;
- complaint resolution evidence;
- no-op vs valid false/zero;
- five-item window clipping;
- malformed JSON/schema/root/identity/version rejection;
- unknown fields, missing provenance and duplicate entity keys;
- inferred preference tentative status;
- request-part lifecycle guard;
- NO_CHANGE / FAILED / REVIEW_REQUIRED merge restrictions.

## 3. Cases 43–46 added

43. Provider acceptance qualifies a turn for Recent_Turns without recipient receipt; recipient delivery remains unknown and Last_Recipient_Delivered_At remains null.
44. Explicit send failure is excluded from Recent_Turns.
45. Ambiguous send outcome remains unknown and a duplicate turn retry cannot create a second send attempt.
46. A later recipient-delivery confirmation enriches the existing Recent_Turns item without creating a second pair.

## 4. Verified run output

Execution 3837:
- status PASS_CANDIDATE
- 46 cases passed, 0 failed
- 102 assertions
- external_io=false
- live_provider=false
- sheets_read=false
- sheets_written=false
- main_workflow_touched=false
- activation_or_publication=false

## 5. Scope / limitations

This run is deterministic synthetic contract testing. It does not call Groq or another LLM; it does not test Persian extraction quality, live Bale receipts, physical Google Sheets mapping, atomic compare-and-set or production persistence. No accepted Phase 1 implementation test group is claimed.

Accepted Response Builder remains 44 groups / 542 assertions PASS_SCOPED through T-494; do not combine with this candidate.

## 6. Next

1. Run the only remaining Gemini check: typed value parity for the 10 common Business_Profile / Business_Config_Master fields, with aggregate-only output.
2. Freeze the logical schema and the revised send/delivery/read lifecycle.
3. Build a minimal Persian extractor prompt/agent that produces only the delta; trusted identity and State_Version are injected outside the LLM.
4. Extend validation to the model-owned delta envelope and test Persian synthetic scenarios, including explicit requests, complaints, support, praise, corrections, purchases/services and multi-part requests.
5. Decide a concurrency-safe persistence strategy before any physical Sheet write.
