# Phase 1 extractor envelope validator — candidate v0.6 (2026-11-02)

**Status:** PASS_CANDIDATE  
**Workflow:** Phase 1 — Essential State Extractor / Merge — Synthetic No-I/O Harness  
**Workflow ID:** bYak3Vn29dUg1oUA  
**Execution:** 3838 (manual)  
**Result:** 53/53 cases PASS, 113/113 assertions PASS  
**Safety:** inactive, 2 nodes, no credentials, no Sheets/API/provider I/O, no main workflow change.

## Added model-owned delta boundary

v0.6 extends v0.5 with a wrapper that accepts only model-owned fields:
- extraction_status
- delta
- provenance
- warnings
- diagnostics

The deterministic runtime injects contract_version, Business_ID, Customer_ID, Turn_ID, Inbound_Message_ID and expected_state_version. It also injects source_turn_id into delta records. The model is rejected if it attempts to supply trusted identity/version metadata or source_turn_id itself.

Every item-level source_ref and provenance.used_source_refs must match the trusted allowed_source_refs list. A source_verified claim additionally requires the allowlisted source to be explicitly marked authoritative=true. Customer-message evidence cannot be upgraded to source_verified.

## New cases 47–53

47. Valid model-owned delta is accepted; trusted identity/version/source-turn fields are injected.
48. Model-supplied Business_ID or source_turn_id is rejected.
49. A source_ref outside the allowlist is rejected.
50. Customer-message source cannot support source_verified status.
51. An authoritative order-record source can support source_verified purchase evidence.
52. Model-supplied expected_state_version is rejected.
53. Untrusted root provenance references are rejected.

## Candidate evidence

- Execution 3838: 53/53 cases, 113/113 assertions PASS_CANDIDATE.
- Prior v0.5 / execution 3837 remains the validated provider-accepted Recent_Turns baseline (46/46, 102/102).
- Provider-accepted send and recipient delivery/read remain separate; recipient delivery/read default unknown. Failed/unknown send excluded. Ambiguous outcome not blindly retried.
- This remains synthetic contract testing. It does not prove real Groq extraction quality, physical Sheet mapping, Bale receipt capability or atomic persistence.

## Separate Groq prompt probe — blocked before inference

A manual-only synthetic workflow was created:
- ID: z2N88ZLolDp9z5N9
- Name: Phase 1 — Persian Essential Extractor — Synthetic Groq Prompt Test
- 6 nodes, inactive, activeVersionId=null.
- It prepares eight synthetic Persian cases, invokes Groq GPT-OSS-120B through the dedicated Groq - CRM Questions credential, applies a structured JSON parser, and scores contract/source-reference/behavior outputs.
- Execution 3839 failed at the AI Agent before model output with HTTP 403 and message "Access denied. Please check your network settings."
- A second execution 3841 using the general Groq account credential failed with the same HTTP 403 and message.
- A separate existing Groq credential smoke test execution 3840 also failed at its first model call with the same 403; it did not reach the remaining branches.
- The synthetic probe workflow was restored to the dedicated Groq - CRM Questions credential and remains inactive. No model output was produced; no prompt-quality score is claimed.

Groq's official docs describe HTTP 403 as Forbidden/permission restriction; model restrictions can also return 403 at organization or project level. The exact generic message in these executions does not distinguish account permissions from network egress/firewall configuration. Official references: https://console.groq.com/docs/errors and https://console.groq.com/docs/model-permissions.

## Remaining

1. Resolve Groq 403 from a local trusted test with the user's own key (never send key in chat) versus n8n host; check model permission in Groq organization/project settings and network/egress allowlisting. Do not rotate credentials until the failure scope is clear.
2. Once Groq access is restored, rerun the eight synthetic Persian cases; inspect raw structured output and evaluation aggregates.
3. Run the only remaining Gemini data check: typed value parity for ten common Business_Profile / Business_Config_Master fields, aggregate only.
4. After extraction prompt quality passes, plan persistence serialization/concurrency and physical mapping. No Google Sheets write until owner-approved.
