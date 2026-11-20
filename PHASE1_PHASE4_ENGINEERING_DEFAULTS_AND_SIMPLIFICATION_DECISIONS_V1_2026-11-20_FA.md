## 5. M006 — defer polling-specific machinery from the initial V1

- The current Phase 1 receive design is webhook-based. The separate M006 poll cursor/lease/safe-ack machinery is needed only if/when the platform deliberately operates a provider polling adapter or performs a webhook-to-polling cutover.
- Do not block the Business Registry, M005, Config Engine, Source Binding, Money Unit, or durable webhook Answer Core work on M006. Keep M006's design document as a future contract; do not create/apply its migration or poller workflow in the initial V1 sequence.
- Keep the legacy unmanifested `005_phase1_provider_update_poll_state.sql` untouched and excluded. When polling is actually selected, implement M006 as a fresh additive migration after M005, preserve an independent poll safe-ack cursor, and require the separately governed receive-mode cutover baseline before enabling any poller.
- The existing webhook early-ack issue is not solved by M006. It must be addressed in the webhook adapter using the durable PostgreSQL inbound acceptance contract and commit-before-ack semantics. Do not switch to polling as a shortcut.
- This is a deferral, not deletion: all M006 safety requirements remain relevant if polling is later enabled.

---

## 6. Current continuation and release order

1. Verify and rehearse the existing `004a_business_registry` in disposable PostgreSQL 17.11.
2. Implement and validate M005 Registry lifecycle/retention foundation, with policy-triggered writes and bounded redaction tests.
3. Build Package B Config Engine; keep real Config activation gated until C1/D requirements pass.
4. Build C1 disabled/PENDING_VERIFICATION Source Binding; then Package D Money Unit/evidence/Guard.
5. Activate a real Config revision only after required metadata/evidence gates pass; then C2 Resolver/Source Sync/Qdrant.
6. Integrate Answer Core/Gateway/Customer State/Outbox through durable webhook ingress, separately tested in a synthetic integration environment.
7. Implement M006 only if a polling receive mode is explicitly introduced; then test the provider safe-ack contract and cutover separately.

**M006 deferral does not authorize webhook production activation or real provider send/receive.**

---
# Phase 1 + Phase 4 — Engineering Defaults and Simplification Decisions v1

**Date:** 2026-11-20
**Status:** CURRENT ENGINEERING DEFAULTS — routine technical decisions are selected by engineering; no owner questionnaire is required for the items below.
**Authority:** The platform owner's instruction on 2026-11-20: choose the simplest structurally compatible V1 that preserves the system's intended capabilities and safety boundaries; avoid unnecessary complexity, not capability.

## 1. Decision ownership rule

- Engineering selects routine schema, identifier, migration, lifecycle, role-layout, retention-mechanics and implementation defaults by inspecting the existing repository, runtime constraints and canonical contracts.
- Prefer existing PostgreSQL/n8n patterns, additive changes, exact function permissions, small bounded contracts and reuse of existing infrastructure. Do not add services, workflow families, credentials, registries or approval layers without a demonstrated need.
- Keep optional capabilities disabled until an actual Phase 1/Phase 4 feature requires them. Do not create durable data classes simply because a future design might use them.
- Preserve tenant isolation, immutable Business_ID, exact idempotency, fail-closed source/evidence behavior, consent separation, guarded state transitions and the no-direct-runtime-DML rule. Simplicity must not weaken these invariants.
- Ask the owner only for a genuine product/business/legal choice or an irreversible production release decision that cannot be safely inferred from architecture or evidence. A missing technical parameter is not, by itself, an owner gate.
- Distinguish a selected engineering default from live approval, legal certification, production deployment or successful execution. Documents and synthetic tests do not prove a live migration.

## 2. Package A — selected V1 defaults

### A1. Business_ID

- Keep Business_ID as immutable, exact-match TEXT. Preserve verified legacy identifiers byte-for-byte at the logical string level (including A001); do not trim, case-fold, numerically coerce, rename or derive identifiers from names, phone numbers, addresses, country, channel, workflow or LLM output.
- Generate every new V1 identifier inside the trusted PostgreSQL onboarding function using the built-in UUID v4 generator and store its canonical lowercase 36-character text form (gen_random_uuid()::text). No semantic prefix and no external identifier service are needed.
- Enforce uniqueness in the Registry. A collision is rejected; do not silently replace an identifier.
- Legacy import is a separate, one-time manifest operation. The manifest must be grounded in an authoritative provisioning source. An old workflow constant such as A001 alone is not import evidence. This is an evidence/preflight task, not a request for the owner to choose a string format.

### A2. Business lifecycle

- Use the five existing states: REGISTERED, ACTIVE, SUSPENDED, OFFBOARDING and TERMINATED.
- Use the already documented transition graph: REGISTERED to ACTIVE or OFFBOARDING; ACTIVE to SUSPENDED or OFFBOARDING; SUSPENDED to ACTIVE or OFFBOARDING; OFFBOARDING to TERMINATED. TERMINATED is terminal in normal APIs.
- Require expected_lifecycle_version, an authenticated actor reference, a bounded reason and idempotency for every transition. The database validates readiness and transition legality.
- Keep Business lifecycle independent from Config, channel-account verification/enabled state, deployment, source bindings and contact consent. Do not add extra lifecycle states in V1.

### A3. Suspension

- Select GRACEFUL_DRAIN for V1. In one transaction, fence currently enabled channel accounts, block new admissions/claims, append the lifecycle event under the active retention policy and update the lifecycle version.
- Already-attempting external provider sends cannot be recalled. Preserve them as unknown until reconciled; never label them cancelled or auto-resend them.
- Reactivation changes only Business lifecycle. It never auto-enables a channel or changes START/STOP consent.
- Do not build HARD_STOP or a second drain subsystem for V1.

### A4. Retention and intake — simple bounded baseline

- Use three operational retention tiers rather than inventing a unique policy duration for every class: (1) content-bearing terminal records: 90 days from terminal completion/explicit conflict disposition; (2) resolved sanitized diagnostic detail: 30 days from resolution; (3) audit/governance metadata: 365 days from the event. These are V1 engineering defaults, not a claim of legal compliance. A verified jurisdiction- or business-specific requirement can override them through a versioned policy before that business is activated.
- On content expiry, redact the content/detail columns while preserving only the approved minimum metadata needed for scope, ordering, idempotency, replay prevention, state version, hashes, status, references and audit. Do not cascade-delete logical identity, sequence, idempotency or terminal-outcome rows.
- Do not purge unresolved, retryable, claimed, processing, dead-letter, review-required, disputed, attempting, unknown-send or legal-hold records. Unknown hold status means held. Expiry clocks start only from durable PostgreSQL terminal/resolution timestamps, never n8n execution or LLM timestamps.
- Current customer_state is an operational snapshot, not an archive: no generic TTL. Remove/archive it only through a separate explicit customer-erasure/offboarding procedure after reference and hold checks.
- Identity history remains while referenced by live/replay/audit records; after supersession and after all dependent references are terminal, use the 365-day audit tier before approved redaction/deletion.
- Config snapshots remain while current or referenced by a deployment/rollback. After supersession and after all references expire, use the 365-day tier before removal.
- The optional business_intake_answer_snapshot and business_intake_decision_audit classes are OFF in V1. Questionnaire answers are transient processing input; persist only the minimum approved normalized Profile/Config result and its ordinary revision/audit metadata. Do not retain full respondent wording by default.
- business_config_projection is not a separate retained content class when the projection is pointer/hash-only. If a real copy is later introduced, map it to the Config snapshot policy; do not create an extra policy by default.
- Source event receipts, source bindings and Qdrant catalog projections remain disabled until Package C is implemented with a verified deletion/read-back route. Do not seed or activate their retention classes prematurely.
- Use separate Business and Platform policy namespaces. The first Platform retention_governance_audit policy is bootstrapped through the exact migration artifact plus schema_migrations ledger evidence; all later policy/hold/purge changes use that active Platform policy.
- Legal hold is a manual, audited platform-admin operation in V1: record scope, reason and evidence reference; unknown hold means no purge; release is a separate audited operation. A purge redacts, is idempotent and bounded, and is not reversible from the database once content has been erased. Correct a policy forward; never promise rollback of erased content.
- If an applicable law or customer contract requires a different period, the platform applies a new approved policy version before enabling the affected business/feature. This baseline must not be represented as a legal opinion or compliance certification.

### A5. Migration identity and legacy poll prototype

- The Registry prerequisite migration identity is already concretely present in the repository as 004a_business_registry. Its SQL, rollback, expected checksum, Apply runner and Rollback runner use that exact ID. Treat A5's identifier question as resolved by repository evidence; do not ask the owner to re-approve it.
- Keep M001-M004 frozen. Continue the intended sequence: 001 → 002 → 003 → 004 → 004a_business_registry → 005_phase1_retention_policy_and_purge → 006_phase1_provider_poll_safe_ack.
- Keep database/migrations/005_phase1_provider_update_poll_state.sql and its rollback outside every explicit manifest, unchanged and unused. It is a known incompatible prototype that reuses the M003 processing cursor; do not rename, execute, transplant or delete it as part of the V1 chain.
- Keep explicit Apply/Checksum/CI/Rollback lists. Do not use wildcard migration discovery.

### A6. Principals and capability layout

- Keep the existing crm_owner as NOLOGIN object/schema owner and crm_migrator as the controlled migration identity. Neither is a workflow credential.
- Keep crm_runtime limited to its exact existing runtime API functions. No direct table DML/DDL, registration, lifecycle, retention, platform administration or broad/future-function grants.
- Use one restricted NOLOGIN capability role, crm_platform_admin, for the single trusted V1 Control Plane operator identity. It may call separate exact functions for onboarding, lifecycle, channel provisioning/verification/enablement and Business/Platform retention administration. Every operation remains separately validated and audited; the role grants no direct table access.
- For V1, the same authenticated platform administrator may request and apply a lifecycle transition. Store actor/request/evidence fields distinctly so requester/approver separation can be added later without changing the state contract. Do not add dual-approval workflow or extra human roles until multiple operators or a real governance requirement justify it.
- Keep crm_poll_runtime limited to exact M006 polling/lease/safe-ack functions, and crm_retention_worker limited to the exact bounded purge function. These are separate from crm_runtime and crm_platform_admin because their failure modes and authority differ.
- Do not create a separate audit-reader role until an actual read-only audit interface is required. Do not create Package C scheduler/reader roles until Source Sync is implemented.
- Actual login credentials are provisioned outside the migration and mapped to these NOLOGIN capability roles through the trusted deployment/control-plane identity. Never create passwords, tokens or login roles in migration source.
- All SECURITY DEFINER functions use fixed search_path and schema-qualified objects; PUBLIC is revoked; grants target exact function signatures only.

## 3. Evidence reconciliation and current blockers

- A5 is already ahead of the 2026-11-19 owner packet: 004a_business_registry.sql and its guarded rollback exist; Sandbox.Common.ps1 contains the expected checksum and migration path; Apply-Phase1Migrations.ps1 includes 004a in order; Rollback-Phase1.ps1 reverses it. The owner packet's 'working label only' wording is superseded.
- The current 004a migration intentionally does not generate new IDs, import legacy Business IDs, write lifecycle events or expose normal lifecycle APIs. Those responsibilities belong in the trusted M005 onboarding/lifecycle functions and the controlled import preflight.
- The remaining A1 evidence task is to prove any legacy Business_ID import against an authoritative provisioning manifest. Do not treat A001 in a workflow constant as proof. If no trusted manifest exists, do not backfill from operational rows; keep the affected legacy integration pending.
- The retention tiers above can be used in synthetic/disposable tests and as the V1 default policy. They do not authorize a live purge, legal-hold decision for a real dispute, or production activation without the relevant source/contract evidence.
- Package B/C/D gates remain separate. Do not use these Package A defaults to authorize live Sheet reads/writes, Source Binding/Reader, Qdrant mutation, external-AI disclosure, price quotation, main workflow edits, or Provider/Bale send/receive.

## 4. Execution boundary and next sequence

1. Reconcile this addendum against the Package A baseline/plan and update any stale owner-gate wording.
2. Complete M005 and M006 as additive migrations in the disposable PostgreSQL 17.11 sandbox; keep all M001-M004 and the 004a checksum frozen.
3. Run finite targeted tests: exact TEXT ID behavior, new UUID issuance, import-manifest rejection, lifecycle CAS/idempotency, GRACEFUL_DRAIN races, policy namespace isolation, retention expiry/redaction, hold behavior, first Platform bootstrap, first Business bootstrap, M006 safe-ack independence and exact grants.
4. Run the explicit apply/rollback/checksum/CI rehearsal. Report static, sandbox and CI evidence separately.
5. Continue Package B, C1, D, B real Config activation, C2 and separate Answer Core integration in the already recorded dependency order.

**Safety boundary:** This is a documentation-level selection of V1 engineering defaults. It does not mean any live database migration, backfill, Sheet/source read or write, Qdrant change, credential/grant change, workflow edit, activation, deployment, provider call or message send has occurred or is authorized by this file alone.