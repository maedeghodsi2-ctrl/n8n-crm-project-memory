# Shared Contract Conformance Harness Implementation Plan

> **For agentic workers:** Implement this plan task-by-task using the native n8n/GitHub tools. Do not modify the main workflow. Each task has its own verification gate.

**Goal:** Build a reusable, isolated, no-I/O n8n validator that checks the first stable cross-phase contract boundaries against finite synthetic fixtures and can be reused by every project agent.

**Architecture:** Create a new three-node manual-only workflow that accepts one fixture key, applies a deterministic pure validator and returns one structured decision. Keep the fixture set versioned in the canonical GitHub repository and keep the workflow inactive/unpublished with no credentials or external-service nodes. This first slice validates logical boundary rules only; it does not implement Control Plane, Resource Registry, database persistence, money-unit integration or provider delivery.

**Tech Stack:** n8n Workflow SDK, Manual Trigger, Edit Fields (fixture selector), Code node (JavaScript), GitHub versioned fixture JSON, n8n node/workflow validation tools.

**Status:** IMPLEMENTED AND VERIFIED — 12/12 PASS — SYNTHETIC REFERENCE ONLY. See `SHARED_RUNTIME_CONFORMANCE_HARNESS_EXECUTION_REPORT_2026-11-18.md`.

**Spec:** `PHASE1_PHASE4_CANONICAL_SHARED_RUNTIME_CONTRACT_V1_FINAL_2026-11-18.md`

## Global Constraints

- Preserve main `bale_crm 2` (`5JoiNHqrA5YFLnYS`) inactive and unpublished; do not execute it or any caller.
- Do not edit T-086, the deterministic extractor harness `bYak3Vn29dUg1oUA`, or the Persian extractor probe `z2N88ZLolDp9z5N9`.
- The new validator has no HTTP, Google Sheets, PostgreSQL, Qdrant, Execute Workflow, provider, LangChain or credential nodes.
- One synthetic fixture per execution. Execute only the 12 fixture keys listed below; no loop or open-ended rerun.
- A passing reference validator is not proof of live authorization, source connectivity, database transaction behavior or production readiness.
- Do not change Data_Dictionary, Schema_Crosswalk, permissions, DB schemas/roles, credentials, resource bindings, money-unit metadata, provider state, Docker or runtime.
- Do not add T-series IDs or reopen T-500. These are contract-fixture keys for this isolated reference harness, not additions to the frozen Phase 1 acceptance register.
- The exact nested Phase 4 JSON schemas remain OPEN. The harness validates only the stable logical security/ownership invariants approved in the final contract, not a candidate Pilot JSON schema.

## Review Focus

1. **Tenant spoofing:** a Business_ID supplied in the provider body, caller payload or model output must never become trusted execution scope.
2. **Idempotency conflict:** same scoped provider key + same payload hash is an idempotent replay; same key + changed hash becomes review/conflict, never overwrite.
3. **Configuration/resource confusion:** logical source aliases and enabled domains must not be interpreted as workbook/tab/credential locators or access grants.
4. **Evidence mismatch:** a field value from another record or an unapproved field key must not support a claim about the selected record.
5. **Guard versus delivery:** a Guard-approved response must not be treated as sent/provider-accepted, and must not create recent accepted-turn state by itself.

Each class is pinned by one or more fixture keys in Task 1.

---

## File and workflow structure

**Create in GitHub:**
- `contracts/shared-runtime/v1/conformance-fixtures.json` — the 12 finite synthetic fixture definitions, expected decisions and assertion keys.
- `docs/superpowers/plans/2026-11-18-shared-contract-conformance-harness.md` — this plan.

**Create in n8n after plan approval:**
- Workflow name: `TEMP - Shared Runtime Contract Conformance (No I/O)`.
- Node 1: `Manual Trigger`.
- Node 2: `Synthetic Fixture Selector` — one fixture key per execution.
- Node 3: `Validate Shared Contract Fixture` — deterministic pure JavaScript validator.
- No other nodes and no credentials.

**Do not modify:**
- `bale_crm 2` or its lookup children;
- T-086 Answer System Integration;
- existing extraction/merge harnesses;
- any Phase 4 lifecycle or metadata workflow.

## Task 1: Freeze the finite synthetic fixture set

**Files:**
- Create: `contracts/shared-runtime/v1/conformance-fixtures.json`

**Fixture object shape:**

~~~json
{
  "fixture_set_version": "shared-runtime-conformance/1.0",
  "fixtures": [
    {
      "fixture_key": "trusted_tenant_derived",
      "contract_id": "trusted_business_execution_context",
      "input": {},
      "trusted_context": {},
      "expected_decision": "accepted",
      "expected_error_codes": []
    }
  ]
}
~~~

The actual file must contain exactly these 12 unique fixture keys:

| Fixture key | Contract | Expected invariant |
|---|---|---|
| `trusted_tenant_derived` | Trusted Business Execution Context | Accept only when Business_ID comes from the trusted deployment/account binding |
| `body_tenant_spoof` | Trusted Business Execution Context | Reject/review a caller/body/model-supplied Business_ID used as authority |
| `inbound_valid_idempotency` | Canonical Inbound Message | Accept normalized provider IDs, trusted adapter hash and scoped idempotency identity |
| `inbound_same_key_same_hash` | Canonical Inbound Message | Return duplicate-noop semantics for an exact scoped replay |
| `inbound_same_key_changed_hash` | Canonical Inbound Message | Return review/conflict semantics and preserve the original event |
| `config_logical_alias_only` | Business Profile / Behavior Config | Accept logical domain/source aliases without operational locator/permission semantics |
| `config_locator_or_secret_injection` | Business Profile / Behavior Config | Reject workbook/tab locator, token, credential, principal, access grant or executable fragment in business config |
| `enabled_domain_without_binding` | Resource Resolution | Return exactly `not_configured` when the synthetic fixture has no binding; never infer source availability or authorization from enabled domain |
| `caller_selected_resource_rejected` | Resource Resolution | Reject caller/LLM-selected workbook, tab, collection, credential or source principal |
| `evidence_exact_record_field_match` | Source Evidence | Accept only an exact approved field on the exact retained record/binding |
| `evidence_cross_record_or_unknown_field` | Source Evidence | Reject a value/field borrowed from another record or an unapproved field key |
| `guard_is_not_provider_acceptance` | Guarded Response / Outbox boundary | Return `guard_approved_only`; do not create provider acceptance or advance accepted recent-turn state without Outbox evidence |

**Interfaces:**
- Consumes: the canonical logical invariants in Sections 3.1–3.5 and 3.9–3.12 of the final contract.
- Produces: one fixture-set JSON object with stable fixture keys and expected decisions. Fixture keys are not T-series acceptance IDs.

- [ ] **Step 1: Write the 12 fixture definitions.** Use only fully synthetic IDs, resource references and values. Include at least one positive and one negative assertion for each of the five Review Focus classes.
- [ ] **Step 2: Verify fixture uniqueness and count.** Confirm exactly 12 fixtures, no duplicate fixture_key, all contract_id values are in the approved five-contract harness scope, and all expected decisions are present.
- [ ] **Step 3: Commit the fixture set.** Keep real Business_IDs, customer data, provider IDs, URLs, credentials and source rows out of the fixture file.

## Task 2: Create the isolated n8n validator workflow

**Files:**
- Create in n8n: `TEMP - Shared Runtime Contract Conformance (No I/O)`.
- No existing workflow files/nodes are modified.

**Interfaces:**
- Consumes: one selected fixture object from the versioned fixture set.
- Produces: one JSON result with the exact shape below.

~~~json
{
  "contract_test_version": "shared-runtime-conformance/1.0",
  "fixture_key": "trusted_tenant_derived",
  "contract_id": "trusted_business_execution_context",
  "expected_decision": "accepted",
  "actual_decision": "accepted",
  "passed": true,
  "error_codes": [],
  "assertion_results": [],
  "external_io": false
}
~~~

Required pure helper signatures inside the Code node:
- `validateTrustedBusinessContext(input, trustedContext) -> ValidationResult`
- `validateCanonicalInbound(input, trustedContext) -> ValidationResult`
- `validateBusinessConfigSnapshot(input) -> ValidationResult`
- `validateResourceResolutionRequest(input, trustedContext) -> ValidationResult`
- `validateSourceEvidence(input, trustedBinding) -> ValidationResult`
- `runFixture(fixture) -> FixtureResult`

The node must reject unsupported contract IDs, malformed input, wrong types, unexpected authority-bearing fields, and any attempt to elevate caller/LLM data into trusted authority. It must preserve the distinction between accepted, duplicate-noop, denied/not-configured and review-required outcomes. The two replay fixtures carry a fully synthetic existing-journal-event record in trusted_context: same scoped idempotency key plus same hash yields duplicate-noop with no second event/state increment; same key plus changed hash yields review-required with no overwrite.

- [ ] **Step 1: Re-read n8n user preferences and live state.** Verify target project/folder selection and confirm no workflow with the exact validator name already exists. Do not guess a project ID.
- [ ] **Step 2: Read current Workflow SDK reference.** Use the SDK reference before writing workflow code.
- [ ] **Step 3: Search and inspect exact node types.** Resolve Manual Trigger, Edit Fields and Code node types; fetch their exact node definitions.
- [ ] **Step 4: Validate each node config.** Use isolated node-config validation before composing the graph.
- [ ] **Step 5: Build the three-node workflow.** Use a manual trigger, one fixture selector and one deterministic Code node. Attach no credentials and no external-service nodes.
- [ ] **Step 6: Validate the complete workflow graph.** Require exactly three nodes, one linear path and no external I/O. The SDK validator must return valid with no unexpected warnings.
- [ ] **Step 7: Create the workflow.** Keep it manual-only, inactive and unpublished. Confirm it lands in the selected CRM project/folder rather than assuming the destination.
- [ ] **Step 8: Read it back.** Confirm exact workflow ID/version, three node names/types, connections, no credential assignments, no HTTP/Sheets/DB/Qdrant/provider nodes, active=false and activeVersionId=null.

## Task 3: Execute the bounded fixture matrix

**Workflow:** `TEMP - Shared Runtime Contract Conformance (No I/O)`

**Execution rule:** One fixture per manual execution; do not batch or loop fixtures inside one execution.

- [ ] **Step 1: Set fixture key to `trusted_tenant_derived`; execute once; inspect only the validator node output.**
- [ ] **Step 2: Set fixture key to `body_tenant_spoof`; execute once; require rejection/review.**
- [ ] **Step 3: Set fixture key to `inbound_valid_idempotency`; execute once; require accepted.**
- [ ] **Step 4: Set fixture key to `inbound_same_key_same_hash`; execute once; require duplicate-noop.**
- [ ] **Step 5: Set fixture key to `inbound_same_key_changed_hash`; execute once; require review/conflict and no overwrite.**
- [ ] **Step 6: Set fixture key to `config_logical_alias_only`; execute once; require accepted alias-only config.**
- [ ] **Step 7: Set fixture key to `config_locator_or_secret_injection`; execute once; require rejection.**
- [ ] **Step 8: Set fixture key to `enabled_domain_without_binding`; execute once; require exactly not-configured, not success.**
- [ ] **Step 9: Set fixture key to `caller_selected_resource_rejected`; execute once; require rejection.**
- [ ] **Step 10: Set fixture key to `evidence_exact_record_field_match`; execute once; require accepted exact evidence.**
- [ ] **Step 11: Set fixture key to `evidence_cross_record_or_unknown_field`; execute once; require rejection.**
- [ ] **Step 12: Set fixture key to `guard_is_not_provider_acceptance`; execute once; require guard_approved_only and no provider-accepted/recent-turn promotion.**

For every execution, record only execution ID/status, selected fixture key, actual decision, expected decision, error codes and assertions. Runtime success alone is not PASS. Stop on the first mismatch; do not continue with later fixtures until the mismatch is understood.

**Expected completion:** 12/12 fixture decisions match expected outcomes, with zero external I/O. This is only an isolated logical reference check, not database/API/source/provider integration.

## Task 4: Final cleanup, read-back and checkpoint

- [ ] **Step 1: Restore the fixture selector to the neutral default key.** Do not leave a sensitive or authority-elevating test payload selected.
- [ ] **Step 2: Read back the workflow.** Confirm it remains active=false, activeVersionId=null, manual-only, exactly three nodes, no credentials and no external I/O.
- [ ] **Step 3: Record evidence.** Add one concise report with workflow ID/version, the 12 execution IDs/statuses, per-fixture expected/actual decisions, any limitations and cleanup read-back.
- [ ] **Step 4: Update CURRENT_STATE.md and NEXT_ACTION.md.** Classify this as synthetic reference validation only. Do not change the global acceptance-register totals or mark any production gate green.
- [ ] **Step 5: Stop.** Do not connect the validator to the main Answer Core, live Control Plane, Sheets, Gateway, PostgreSQL, Qdrant, provider or Outbox in this plan.

---

## Out of scope for this plan

These remain separate implementation plans after their physical contracts and owner gates are complete:

1. Business Registry / verified channel-account / deployment binding and lifecycle APIs.
2. Versioned Business Profile / Behavior Config schemas, revision history, source-of-truth metadata and Config Engine.
3. Resource Binding Registry, server-side Source Resolver, Gateway tenant isolation and Qdrant projection permissions.
4. Money-unit source binding, operator evidence, approved money-unit serialization, deterministic formatter and profile-aware price Guard.
5. Canonical Customer_ID mapping, PostgreSQL customer_state + customer_state_events, read-context API, atomic merge/CAS/replay and retention.
6. Response result / outbound intent / Outbox dispatch and provider acceptance reconciliation.
7. Bale receive-mode release, channel-specific ingress and sender integration.

No code or workflow implementation from these later packages is implied by this first-slice plan.

## Self-review

- **Spec coverage:** This first plan implements only the safe logical conformance slice in shared contract Sections 3.1–3.5 and the Guard/delivery separation in 3.9–3.12. It deliberately does not pretend to implement the open physical APIs.
- **Step scan:** Each task ends in a concrete deliverable or read-back. The 12 fixture keys are fixed and each execution is bounded to one case.
- **Type consistency:** All helper functions return ValidationResult; runFixture returns FixtureResult; the n8n output fields are fixed and the expected/actual decision names are carried unchanged.
- **Review focus:** All five high-risk classes have explicit fixture coverage in the 12-case matrix.
- **Proportion:** The plan is limited to one isolated three-node validator; independent control-plane, persistence, price and provider subsystems are explicitly deferred to separate plans.

## Execution handoff

Plan implemented directly under the user's instruction to avoid step-by-step owner management. Execution report: `SHARED_RUNTIME_CONFORMANCE_HARNESS_EXECUTION_REPORT_2026-11-18.md`.

Created workflow `TEMP - Shared Runtime Contract Conformance (No I/O)` (`OUxUYccgfxxBjqyf`) in the personal project. Read-back confirms manual-only, 3 nodes, no credentials/external I/O, `active=false`, `activeVersionId=null`. All 12 fixtures completed as individual manual executions with 12/12 expected decisions. Final cleanup restored the fixture selector to the neutral `trusted_tenant_derived` key.

This is synthetic logical reference evidence only. No main workflow, Phase 4 workflow, live Sheet, DB, Qdrant, credential, permission or provider state was changed. The workflow remains inactive and unpublished.
