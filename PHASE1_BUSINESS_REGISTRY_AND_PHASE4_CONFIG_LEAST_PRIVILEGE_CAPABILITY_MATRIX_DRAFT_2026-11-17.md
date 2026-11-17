# Phase 1 Business Registry + Phase 4 Configuration — Least-Privilege Capability Matrix

**Date:** 2026-11-17  
**Status:** ENGINEERING DESIGN DRAFT — NOT OWNER-APPROVED / NOT IMPLEMENTED  
**Scope:** Business Registry, channel-account administration, Business Config revision history, identity operations, M005 retention and M006 polling.  
**Purpose:** Translate the existing database role/function pattern into a capability-level authorization plan without creating roles, changing grants, or assuming owner approval.

## 1. Executive outcome

The existing database design already has a useful three-principal foundation:

- `crm_owner`: dedicated NOLOGIN owner of schemas and database objects.
- `crm_migrator`: controlled deployment/migration identity, also granted a small number of explicit operational operator APIs in M003/M004.
- `crm_runtime`: least-privilege workflow/runtime identity with exact EXECUTE grants and no direct table DML/DDL.

The future Business Registry, Business Config editor/approver, runtime configuration reader, retention workers and platform-retention administrator are **not** represented by approved roles or grants today. This matrix names their capabilities, not physical PostgreSQL roles. No new role name, credential, grant, API signature or actor identity is selected here.

**Main recommendation:** do not expand `crm_migrator` into a general business administrator, configuration editor/approver or purge worker. Keep schema deployment, business administration, configuration approval, runtime processing and retention execution as separate capabilities. Where practical, separate the existing identity-operator capability from schema migration in a later additive privilege review; do not alter frozen M001–M004.

## 2. Verified current privilege model (static source review)

| Principal | Verified current responsibility | Explicitly verified boundary |
|---|---|---|
| `crm_owner` | Pre-provisioned NOLOGIN owner; M001–M004 migration sessions use `SET LOCAL ROLE crm_owner` to create/own objects | Must not be a workflow LOGIN identity. No new credentials are created by the migration package. |
| `crm_migrator` | Controlled migration/operator identity; migration release checklist requires that it may assume `crm_owner` for deployment | M003 grants exactly three provider operator/provisioning functions; M004 grants five identity lifecycle operator functions and the bounded identity-review listing API. This is broader than schema deployment alone and must not be expanded by convenience. |
| `crm_runtime` | Workflow/runtime service identity | M002 grants EXECUTE on exactly 16 named runtime functions; M003 grants seven additional provider-journal runtime functions; M004 grants the bounded identity-review inbound listing API. It does not receive direct table DML or DDL. |
| `PUBLIC` | No application capability | Sensitive tables/functions are explicitly revoked from PUBLIC; SECURITY DEFINER helper functions are not broadly exposed. |

### 2.1 Exact current function-grant groups

**M002 — 16 functions granted to `crm_runtime`:**
- Inbound acceptance and identity resolution: `accept_inbound_message`, `resolve_inbound_identity`.
- Conversation work: `claim_due_conversation_batch`, `read_claimed_batch_messages`, `heartbeat_conversation_lease`, `complete_conversation_batch`, `retry_conversation_batch`.
- Bounded state/result access: `read_customer_state_for_inbound`, `read_response_result_for_active_batch`, `commit_customer_state_delta`, `commit_response_result`.
- Outbound lifecycle: `create_outbound_intent`, `claim_outbound_intent`, `mark_stale_outbound_attempts_unknown`, `record_provider_outcome`, `record_delivery_receipt`.

**M003 — provider Update journal:**
- `crm_runtime` receives seven exact operational functions: `record_provider_update`, `claim_provider_update_batch`, `read_claimed_provider_updates`, `heartbeat_provider_update_batch`, `finalize_provider_update`, `complete_provider_update_batch`, `retry_provider_update_batch`.
- `crm_migrator` receives three exact operator/provisioning functions: `initialize_provider_update_cursor`, `resolve_provider_update_hold`, `release_provider_update_dead_letter`.

**M004 — identity lifecycle:**
- `crm_migrator` receives the five exact operator functions: `provision_customer_identity`, `verify_customer_identity`, `reject_customer_identity`, `revoke_customer_identity`, `rebind_customer_identity`.
- `list_identity_review_inbounds` is granted to `crm_runtime` and `crm_migrator` as a bounded review-list operation.
- Internal helper functions `identity_operation_replay`, `write_identity_operation` and `identity_pending_work_state` are revoked from PUBLIC, runtime and migrator; they are not a public API.
- M004 replaces `accept_inbound_message` while preserving its runtime grant.

The runtime function allowlist is intentionally explicit; there is no blanket `GRANT EXECUTE ON ALL FUNCTIONS` grant. SECURITY DEFINER functions must retain fixed search paths and exact signatures.

### 2.2 Migration-number / manifest anomaly — release blocker

A repository-wide static inspection found the file `database/migrations/005_phase1_provider_update_poll_state.sql`. It defines `read_provider_update_poll_state` and grants that exact function to `crm_runtime`, and contains a migration-ledger insert using the identifier `005_phase1_provider_update_poll_state`.

However, the current migration README, sandbox scripts and CI release manifest explicitly enumerate only M001–M004. The README separately identifies the retention migration as the proposed M005 and the Bale safe-ack design as provisional M006. The provider-poll-state SQL file is therefore an **unmanifested source artifact**, not part of the verified ordered migration chain or CI apply/rollback contract.

Do not execute it, add it to CI/sandbox arrays, rename it, or reuse its identifier until the migration owner resolves whether it is an abandoned draft, a candidate component of M006, or a separately numbered additive migration. The future M005 retention ID must not collide with this embedded identifier. This is a source/manifest finding only; no live database state was queried.

## 3. Capability matrix — proposed future separation

The labels below are capability names for design clarity, **not approved PostgreSQL role names**.

| Capability | Minimum allowed operation | Recommended scope and enforcement | Must not receive |
|---|---|---|---|
| **Schema deployment** | Apply/rollback only the exact owner-approved migration manifest | Existing `crm_migrator` deployment path, with `crm_owner` as NOLOGIN object owner; exact checksum/order/rollback preflight | Routine business lifecycle, config approval, customer-state editing, retention purge, provider send |
| **Business onboarding / ID issuance** | Create one canonical Business Registry identity from a trusted onboarding transaction | Trusted control-plane issuer; immutable Business_ID; owner-approved onboarding evidence; no caller/LLM-supplied tenant authority | Runtime-issued IDs, customer/inbound-SMS authority, direct source-sheet ID promotion, workflow self-registration |
| **Business lifecycle administration** | Request/approve controlled REGISTERED/ACTIVE/SUSPENDED/OFFBOARDING/TERMINATED transitions after owner settles the exact state graph | Dedicated lifecycle API; compare-and-swap lifecycle version; append required event and policy assignment atomically; GRACEFUL_DRAIN candidate remains unapproved | Editing config revisions, granting consent, changing a contact's opt-in state, direct channel-account DML, physical cascade deletion |
| **Channel-account administration** | Provision, verify, explicitly enable/disable or retire one Business_ID/channel/account tuple | Separate account administration API; check canonical Business_ID and eligible Business status; activation must verify credentials/account readiness; suspension may disable enabled accounts in its transaction | Business_ID issuance, consent override, arbitrary provider credentials, runtime table writes, automatic re-enable on business reactivation |
| **Business Config editor** | Create/validate a draft immutable config revision | Exact Business_ID from trusted context; expected-current-revision compare-and-swap; schema validation; append-only draft and provenance APIs | Approve/activate own draft by default, permission grants encoded inside JSON, source-resource credentials, consent/template/provider/send permissions, direct history-table DML |
| **Business Config approver / activator** | Approve or activate a validated revision with trusted approver/evidence reference | Separate approval capability; check business lifecycle, schema version, required retention policy and current revision; activation changes pointer atomically | Draft content mutation, arbitrary Business_ID selection, changing Crosswalk grants, external-AI grants, credential selectors |
| **Runtime current-config reader** | Read only the approved, effective current configuration projection needed by one trusted workflow/business | A narrow SECURITY DEFINER read API granted by exact signature to runtime after policy approval; Business_ID derived from trusted channel/workflow binding, not an LLM prompt | Historical snapshots by default, drafts, credentials, arbitrary source locators, config write/approve, broad table SELECT |
| **Identity operator** | Provision/verify/reject/revoke/rebind identities through M004's audited operator APIs | Preserve existing M004 semantics; consider separating this capability from schema migration in a future additive privilege change; require actor/reason/evidence/idempotency | Direct identity-table DML, historical message reassignment outside the approved API, runtime identity administration |
| **Business retention executor** | Execute bounded purge/redaction for a Business_ID + exact record class after expiry/hold checks | Dedicated worker capability; require assigned active Business policy, exact composite policy binding, legal-hold clearance, idempotent audit; no cross-business scope | Policy approval, arbitrary class selection, direct broad DELETE, platform-policy fallback, runtime sends/config activation |
| **Platform retention administrator** | Bootstrap/change platform-scoped governance retention policy and review platform governance audit | Separate Platform namespace/resolver and explicit owner-approved bootstrap values | Business content-policy fallback, fake/system Business_ID, purging tenant content through platform scope |
| **Audit / history reader** | Read a bounded, approved audit projection for investigation | Separate read-only access; field minimization, purpose/evidence, tenant scoping and retention | Update/delete, activation, purge execution, secrets or unrestricted customer content |
| **Workflow deployment operator** | Materialize/update one dedicated business-specific workflow bundle from an approved template/revision | Keep deployment lifecycle separate from Business lifecycle and Config revision lifecycle; enforce per-business workflow binding and release evidence | Issuing Business_ID, granting data-source/LLM/provider permissions, changing consent, activating SMS/provider send without its separate release gate |

## 4. Minimum separation-of-duties rules

1. **Migration is not business administration.** Do not grant Business Registry CRUD, config editing/approval or retention purge merely because `crm_migrator` can deploy schema and currently holds M003/M004 operator APIs.
2. **Draft is not approval.** Config author and approver should be different trusted principals by default. Any exception requires explicit owner approval and an auditable reason.
3. **Business activation is not channel activation.** Business ACTIVE status must not automatically set `channel_accounts.enabled=true`; each account needs its own readiness-checked enable operation.
4. **Business state is not customer consent.** SUSPENDED/ACTIVE/TERMINATED must not create, revoke or override the customer's «شروع» / «توقف» state.
5. **Business policy is not platform policy.** Platform governance audit has a separate namespace and resolver; it is never a fallback for missing Business_ID + record_class policy.
6. **Purge is not policy administration.** The executor may act only under already-approved, active policies and valid holds; it cannot define its own duration, class or disposition.
7. **Runtime is not a generic database client.** It receives narrow, exact functions/projections only. No direct DML/DDL, no historical config access by default, and no grant embedded in business config JSON.

## 5. Recommended API and grant construction pattern

For each future capability:
- Define one bounded operation with a trusted actor/business context, validated input schema and explicit result contract.
- Use a SECURITY DEFINER function only where needed; use a fixed `search_path`, explicit schema-qualified object references, and exact signature grants.
- Revoke PUBLIC access explicitly. Do not use blanket future-function grants.
- Avoid caller-supplied `Business_ID`, actor name, approval status or retention duration as proof of authority. Resolve the caller from a trusted connection/principal or separately verified control-plane assertion.
- For tenant operations, enforce canonical Business Registry FK plus exact composite scope constraints. A Business_ID parameter alone is not authorization.
- Keep table ownership and DDL with `crm_owner`; runtime and ordinary administrators do not own schemas.
- Do not create LOGIN roles, passwords, service credentials or n8n credentials in a design document. Provision only through a separately approved credential process.

Physical role names, authentication method, role membership, API signatures, approval threshold, actor identity source, audit-reader scope and grants remain owner decisions.

## 6. Required verification before any implementation

The final disposable-PostgreSQL acceptance set should include:

- Verify `crm_runtime` has no direct INSERT/UPDATE/DELETE/TRUNCATE/REFERENCES/TRIGGER privileges on control, identity, runtime, registry, config-history or retention tables; no CREATE/ALTER/DROP/ownership or role-management privileges.
- Verify runtime can EXECUTE every explicitly approved function and cannot EXECUTE any unapproved operator, approval, purge or helper function. Include function signatures, not only names.
- Verify PUBLIC has no unintended table/function/schema access; verify there is no blanket future-function EXECUTE grant.
- Verify `crm_migrator` can apply only the approved migration path and has only exact operational operator APIs. A later split of identity administration from migration must be tested without changing M001–M004.
- Verify a runtime or LLM-supplied Business_ID cannot register, switch or cross-read another business.
- Verify a config editor cannot approve/activate; an approver cannot mutate draft content; stale expected revisions fail compare-and-swap.
- Verify a missing, inactive, wrong-Business or wrong-record-class retention policy fails closed via the full composite assignment key; Platform policy cannot satisfy Business scope and vice versa.
- Verify purge refuses active/legal/unknown holds, current pointers and in-flight rollback references, and is idempotent.
- Verify suspension blocks new claims while preserving permitted late-outcome reconciliation; reactivation does not auto-enable accounts; no lifecycle operation mutates customer consent.
- Verify the unmanifested `005_phase1_provider_update_poll_state.sql` cannot accidentally enter the runner or be counted as the approved M005 retention migration.

These are proposed tests; none were run in this document update.

## 7. Owner decisions still required

- Which trusted principal/system issues Business_ID and performs first-business onboarding?
- Who can request versus approve lifecycle transitions, and what is the approved transition graph?
- Does identity administration remain under the current `crm_migrator` capability or split into a separate operational principal?
- Who drafts, approves and activates Business Config revisions, and is separation of duties mandatory?
- Does runtime require a current-config read API, and which exact fields are projected?
- Who can provision/verify/enable channel accounts, and which checks are mandatory?
- Which distinct principals execute Business retention and administer Platform retention policies?
- Who may read historical configuration/lifecycle/identity audit, and what is the minimum safe projection?
- What is the approved resolution for the unmanifested migration-005 poll-state file and its embedded migration identifier?
- What physical role names, login/credential model, memberships and exact function grants are approved?

Until these are answered and recorded, all proposed capability rows remain design-only.

## 8. Evidence reviewed

- `database/migrations/001_phase1_canonical_runtime_schema.sql`
- `database/migrations/002_phase1_atomic_runtime_functions.sql`
- `database/migrations/003_phase1_provider_update_ordering.sql`
- `database/migrations/004_phase1_identity_lifecycle.sql`
- `database/migrations/005_phase1_provider_update_poll_state.sql` (unmanifested artifact; not treated as part of the official chain)
- `database/migrations/README.md`
- `.github/workflows/phase1-postgres-validation.yml`
- `PHASE1_ADDITIVE_BUSINESS_REGISTRY_MIGRATION_RELEASE_ENGINEERING_CHECKLIST_DRAFT_2026-11-17.md`
- `PHASE4_BUSINESS_CONFIG_HISTORY_M005_RETENTION_AND_ROLE_ALIGNMENT_DRAFT_2026-11-17.md`

**Evidence boundary:** Static repository inspection only. No live PostgreSQL query, SQL execution, grant change, role creation, credential update, Sheets edit, workflow mutation, provider call, Qdrant write, Docker change or runtime change occurred.


## 9. Further compatibility assessment of the unmanifested 005 poll-state file

A targeted static read of `005_phase1_provider_update_poll_state.sql` shows that its `read_provider_update_poll_state` function derives `next_offset` from M003's `provider_update_cursors.last_contiguous_update_id + 1`. When the next expected row already exists in `provider_update_journal` with `handling_status='received'`, it returns `outcome='journal_pending'` and `poll_allowed=false`, instructing the caller to process that update before polling again.

That behavior couples external provider polling to the M003 CRM-processing cursor. The newer M006 contract intentionally separates these dimensions: its own `safe_ack_update_id` advances when the contiguous prefix is durably represented in M003's journal/conflict evidence, while later CRM dispatch/processing may still be pending or under review. M006 also introduces a separate poll lease/generation and payload-free failure/operation ledgers. The unmanifested 005 function is therefore not a drop-in M006 helper and should not be transplanted by renumbering alone.

**Recommended disposition for owner review:** treat `005_phase1_provider_update_poll_state.sql` as a superseded, unmanifested prototype; quarantine it from every apply/rollback/CI manifest and do not execute, rename-to-006 or merge it directly into M006. Preserve the source for audit until the migration owner decides archive/removal. If a poll-state read API is still required, define a new bounded read contract over the authoritative M006 poll cursor and its `safe_ack_update_id`, without waiting for M003 business processing to become terminal. Re-author it as part of the reviewed M006 migration package, after M005 retention policies are approved.

This is a technical recommendation, not an owner disposition. No file was moved, renamed, edited or executed.


## 9. Operation-level API contract reference

The capability rows in this matrix are now mapped to operation boundaries, trusted-context rules, atomicity/idempotency requirements and focused security cases in:

- `PHASE1_PHASE4_CONTROL_PLANE_API_AUTHORIZATION_AND_ACCEPTANCE_CONTRACT_DRAFT_2026-11-17.md`

Review both documents together. The contract does not select physical roles or SQL signatures and does not authorize new grants. M006 poll runtime/operator assignments remain provisional; do not extend crm_runtime or crm_migrator by inheritance.


## 10. No external business-owner principal

The initial customer-facing onboarding model provisions no business-owner login, role, panel, API key or direct resource access. The business owner is only a questionnaire respondent. Business onboarding/registry, Config editing/approval, source mapping, credentials, retention and deployment capabilities remain internal platform/operator capabilities; do not interpret capability labels as customer roles.

See `PHASE1_PHASE4_BUSINESS_INTAKE_QUESTIONNAIRE_AND_INTERNAL_DECISION_GOVERNANCE_FRAMEWORK_DRAFT_2026-11-17.md` for the questionnaire-only workflow and the distinction between Business Intake Inputs, Operator Setup Tasks, Platform Governance Decisions and Internal Architecture Decisions.
