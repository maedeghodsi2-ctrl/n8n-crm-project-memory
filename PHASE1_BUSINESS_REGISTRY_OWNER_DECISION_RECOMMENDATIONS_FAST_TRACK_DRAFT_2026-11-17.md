# Business Registry — Fast-Track Owner Decision Recommendations

**Date:** 2026-11-17  
**Status:** RECOMMENDATION ONLY — NO OWNER APPROVAL / NO IMPLEMENTATION  
**Goal:** Reduce decision cycles by presenting one minimal, internally consistent default for the remaining Business Registry choices.

## 1. Recommended decisions

| Decision | Recommended default | Why / guardrail |
|---|---|---|
| Business_ID type | Keep STRING/TEXT, immutable, opaque; never derive from business name | M001–M004 already use text. Existing identifiers such as A001 must remain representable. No UUID-only conversion. |
| Business_ID issuer | Trusted onboarding/control-plane service only | Never accept from inbound message, LLM, n8n runtime payload or customer. Import existing ID only after verified mapping. |
| Business_ID changes | No rename/re-key; merge/replacement is a separately audited migration | Prevents orphaning FKs, Qdrant scope, workflows, channel identities and history. |
| Business lifecycle | Minimal states: REGISTERED, ACTIVE, SUSPENDED, OFFBOARDING, TERMINATED | Keep lifecycle distinct from config revision and workflow deployment. Add states only when a real transition requires them. |
| Initial state | REGISTERED (non-operational) | Prevents a newly created row from being eligible for channel intake or outbound processing before readiness. |
| Active eligibility | Only ACTIVE may enable/operate channel accounts | Suspension/offboarding/termination must fence new admissions/claims. |
| Reactivation | SUSPENDED → ACTIVE only through owner-authorized operation and readiness checks; do not auto-enable accounts | Avoids accidental reactivation of accounts disabled independently. |
| Terminal state | TERMINATED is irreversible in normal APIs; no physical delete | Any correction requires a separately approved audited recovery/migration. |
| Suspension mode | GRACEFUL_DRAIN as v1 | Existing M002 behavior already permits in-flight conversation processing and late provider reconciliation while blocking new claims after account disablement. HARD_STOP would need wider additive fencing. |
| Retention policy binding | Composite FK: policy_id + Business_ID + record_class | Prevents cross-business and wrong-class assignment at database level. |
| Tenant FK delete behavior | RESTRICT / NO ACTION | Business removal is lifecycle/offboarding, never cascade delete. |

## 2. Suggested transition graph

Allowed v1 transitions:
- REGISTERED → ACTIVE (only after onboarding readiness gates)
- REGISTERED → OFFBOARDING (abandoned/withdrawn onboarding, audited)
- ACTIVE → SUSPENDED
- ACTIVE → OFFBOARDING
- SUSPENDED → ACTIVE (explicit reactivation, readiness re-check)
- SUSPENDED → OFFBOARDING
- OFFBOARDING → TERMINATED (after retention, external-resource and legal-hold obligations are resolved)

Disallowed in normal APIs:
- TERMINATED → any state
- OFFBOARDING → ACTIVE
- REGISTERED → SUSPENDED
- direct status overwrite without expected lifecycle_version
- any transition without atomic append of a lifecycle event and exact retention-policy assignment

If the owner requires a simpler state model, OFFBOARDING can be represented as a controlled operation rather than a persisted state, but the system must still model the irreversible transition and its gates.

## 3. Lifecycle semantics

- REGISTERED: canonical Business_ID exists; no operational channel intake, sending or customer-state mutation is allowed.
- ACTIVE: business is eligible to operate, but individual channel accounts still need independent verified + enabled status and all Phase 4 provider/consent/template gates.
- SUSPENDED: no new inbound admission, new provider Update admission, new conversation batch claim, new outbound claim, or new M006 poll lease/ack. Existing in-flight work follows GRACEFUL_DRAIN. Duplicate replay and late provider outcome/delivery reconciliation remain allowed where already supported.
- OFFBOARDING: same operational fence as SUSPENDED, plus a controlled cleanup/retention/hold workflow. It is not permission to purge immediately.
- TERMINATED: operationally closed, no reactivation via normal APIs, no physical deletion; retention and legal-hold obligations continue.

Business_Status is not a customer consent state and cannot override «توقف» or grant «شروع». Business suspension must not rewrite customer/contact permission records.

## 4. Identifier format and import

Recommended representation:
- business_id TEXT NOT NULL PRIMARY KEY
- opaque and stable; no semantic parsing by consumers;
- case-sensitive or case-normalized rule chosen once and enforced centrally;
- no reuse after termination;
- no name, phone number, domain, country or business category embedded as authority.

For legacy import:
1. prepare an explicit one-time source-to-canonical ID map;
2. validate uniqueness and all references in channel_accounts, customer_state and identity_operations;
3. preserve A001 and any other verified existing ID as-is unless the owner approves a separately audited remap;
4. stop on duplicate, missing or ambiguous mapping;
5. add the Business Registry FK only after preflight passes.

## 5. Why GRACEFUL_DRAIN is the faster/safer v1

The existing operational APIs already have a partial graceful behavior:
- account disablement blocks new inbound/Update admissions and new batch/attempt claims;
- active conversation batches can finish internal state/result processing;
- late provider outcomes and delivery receipts can reconcile;
- already claimed external HTTP sends cannot be recalled.

A HARD_STOP would require new fencing across state commit/result APIs, in-flight outbound attempts, provider reconciliation, poll request races and possibly identity administration. That is a broader design and test surface. Recommend GRACEFUL_DRAIN first, with a precise record of in-flight unknown outcomes.

## 6. Required approvals before implementation

The owner must explicitly approve or amend:
1. TEXT/opaque/immutable Business_ID and issuer.
2. Exact Business_Status values and transition graph.
3. GRACEFUL_DRAIN vs HARD_STOP.
4. Whether identity administration is allowed during SUSPENDED/OFFBOARDING.
5. Existing-ID import/canonicalization rules.
6. Migration ID/order and exact first-business bootstrap.
7. M005 retention policy class list, positive durations, clock starts, expiry actions, holds and bootstrap evidence.
8. Exact roles and function grants.

This recommendation does not authorize creating SQL, choosing a migration ID, applying migrations, editing Data_Dictionary/Crosswalk, or changing n8n runtime.

## 7. Current state

No database, Sheet, Data_Dictionary, Crosswalk, migration, SQL, role/grant, workflow, credential, provider/SMS, Qdrant, Docker or runtime state was changed. All recommendations remain drafts pending owner approval.


## 8. Clarification — respondent questionnaire, not external owner approval

The business owner is a questionnaire respondent only and receives no platform access. Business-specific facts/preferences are collected through `PHASE1_PHASE4_BUSINESS_INTAKE_QUESTIONNAIRE_AND_INTERNAL_DECISION_GOVERNANCE_FRAMEWORK_DRAFT_2026-11-17.md`, then validated and mapped by the platform operator. The owner does not approve role grants, source permissions, retention policy, consent rules, provider entitlements, schema/migration design or production release. Those are internal platform governance decisions. This clarification does not convert any recommendation into an approved technical implementation.
