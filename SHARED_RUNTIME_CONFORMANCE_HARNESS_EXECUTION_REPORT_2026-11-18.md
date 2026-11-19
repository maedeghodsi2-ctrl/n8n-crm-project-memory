# Shared Runtime Contract Conformance Harness — Execution Report

**Status:** COMPLETE — 12/12 PASS — SYNTHETIC REFERENCE VALIDATION ONLY  
**Workflow:** `TEMP - Shared Runtime Contract Conformance (No I/O)`  
**Workflow ID:** `OUxUYccgfxxBjqyf`  
**n8n URL:** https://desktop-60tp8ff.tail10f800.ts.net/workflow/OUxUYccgfxxBjqyf  
**Initial workflow version:** `37376f46-d1d7-48aa-bebe-fc49bbf615ab`  
**Final draft version after fixture runs and cleanup:** `e6756e84-1124-492c-ba89-72006013e26b`  
**Target project:** `Eren work <eren7work@gmail.com>` (personal project)  
**Fixture set:** `contracts/shared-runtime/v1/conformance-fixtures.json`  
**Validator source:** `contracts/shared-runtime/v1/conformance-validator.js`  
**Architecture authority:** `PHASE1_PHASE4_CANONICAL_SHARED_RUNTIME_CONTRACT_V1_FINAL_2026-11-18.md`

## 1. Result

All 12 fixed fixtures executed separately in n8n using manual executions. Each execution completed successfully; each validator output reported `passed=true`, the exact expected decision, matching error codes and `external_io=false`.

| # | Fixture | Execution ID | Expected / actual | Result |
|---:|---|---:|---|---|
| 1 | `trusted_tenant_derived` | 5115 | `accepted` | PASS |
| 2 | `body_tenant_spoof` | 5116 | `review_required` | PASS |
| 3 | `inbound_valid_idempotency` | 5117 | `accepted` | PASS |
| 4 | `inbound_same_key_same_hash` | 5118 | `duplicate_noop` | PASS |
| 5 | `inbound_same_key_changed_hash` | 5119 | `review_required` | PASS |
| 6 | `config_logical_alias_only` | 5120 | `accepted` | PASS |
| 7 | `config_locator_or_secret_injection` | 5121 | `denied` | PASS |
| 8 | `enabled_domain_without_binding` | 5122 | `not_configured` | PASS |
| 9 | `caller_selected_resource_rejected` | 5123 | `denied` | PASS |
| 10 | `evidence_exact_record_field_match` | 5124 | `accepted` | PASS |
| 11 | `evidence_cross_record_or_unknown_field` | 5125 | `denied` | PASS |
| 12 | `guard_is_not_provider_acceptance` | 5126 | `guard_approved_only` | PASS |

The first local RED check was confirmed against a not-implemented stub. The initial local GREEN run identified fixture-key and negative-assertion defects; those were corrected before n8n creation. The corrected local validator then passed 12/12, and the deployed n8n harness passed the same 12/12 independently.

## 2. Workflow shape and cleanup read-back

Exactly three nodes:
1. Manual Trigger
2. Synthetic Fixture Selector (Edit Fields / raw JSON)
3. Validate Shared Contract Fixture (JavaScript Code)

Final read-back confirmed:
- `active=false`
- `activeVersionId=null` (not published)
- exactly 3 nodes and one linear manual-only path;
- no assigned credentials;
- no HTTP, Sheets, PostgreSQL, Qdrant, provider, Execute Workflow or LangChain nodes;
- selector restored to the neutral `trusted_tenant_derived` fixture key.

The workflow was created in the personal project shown above, not the main CRM workflow or a Phase 4 lifecycle workflow.

## 3. Covered logical invariants

- Tenant identity comes only from verified trusted account + deployment context; body/model tenant spoofing is not authoritative.
- Canonical inbound identity and scoped idempotency: same key/hash is `duplicate_noop`; same key with a changed hash enters `review_required` and preserves the original event.
- Business config may contain logical aliases and open-text business category, but not resource locators, secrets, source principals or permissions. Enabled domains do not imply source access.
- Missing resource binding is `not_configured`; caller-selected resource locators/principals are denied.
- Evidence must match the exact trusted tenant, binding, source/schema, retained record and allowlisted field. Cross-record and unknown-field evidence is rejected.
- A Guard-passed result without accepted Outbox evidence remains `guard_approved_only`; accepted recent-turn state and `Last_Response_At` are not advanced.

## 4. Scope and limitations

This harness validates a limited set of **logical contract decisions with fully synthetic fixtures**. It does not implement or prove:
- physical Business Registry / Resource Binding Registry / Config Engine APIs;
- PostgreSQL transactions, CAS, roles, grants, retention or migration order;
- live Google Sheets metadata or source connectivity;
- live price-source verification, `money-unit/v1` adapter or profile-aware Guard;
- Qdrant tenant filters, Gateway authorization, Bale receive/send, Outbox dispatch or provider acceptance;
- production readiness or runtime behavior of the main CRM workflow.

No customer/business rows were read. No Google Sheets, database, Qdrant, provider, credential, permission, Docker or runtime state was changed. No production workflow was executed, activated or published.

## 5. GitHub artifacts

- Fixture set: `contracts/shared-runtime/v1/conformance-fixtures.json`
- Validator source: `contracts/shared-runtime/v1/conformance-validator.js`
- Plan: `docs/superpowers/plans/2026-11-18-shared-contract-conformance-harness.md`

**Next:** Draft the next implementation package only after the relevant physical contracts and authority boundaries are fully specified. Reuse this harness for logical regressions; do not interpret its 12/12 result as an integration or release gate.
