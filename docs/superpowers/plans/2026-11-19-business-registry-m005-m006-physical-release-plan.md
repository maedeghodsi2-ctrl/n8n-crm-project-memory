## SUPERSEDING ENGINEERING DEFAULTS — 2026-11-20

The platform owner has instructed engineering to choose routine technical defaults from the existing architecture and structural constraints, selecting the simplest effective V1 without removing required capability. This document's older wording that sends routine A1–A6 settings, retention tiers, role names or migration labels back to the owner is superseded by `PHASE1_PHASE4_ENGINEERING_DEFAULTS_AND_SIMPLIFICATION_DECISIONS_V1_2026-11-20_FA.md`.

Do not ask the owner to complete a technical decision form. Use the selected defaults in that addendum. Only evidence-dependent items (especially a trusted legacy Business_ID import manifest) or a real external legal/business requirement remain gates. No live migration, purge, source access, production activation or provider send/receive is implied.

---
# Business Registry + M005 Physical Release Plan (M006 deferred)

> **For agentic workers:** Implement this plan task-by-task only after the pre-implementation gates in Task 0 have been satisfied. Use synthetic fixtures and a disposable PostgreSQL 17.11 sandbox. Never apply this plan to the live database.

**Goal:** Verify the existing canonical Business Registry and implement M005 retention/lifecycle foundations without modifying frozen migrations M001–M004 or weakening tenant/policy isolation. M006 poll safe-ack is a separate future release only if polling is introduced.

**Architecture:** The additive Business Registry prerequisite is already represented by `004a_business_registry.sql`, matching guarded rollback, checksum and explicit sandbox Apply/Rollback entries. Keep M001–M004 frozen, then add M005 retention/lifecycle. M006 poll safe-ack is deferred unless polling is introduced. Business and Platform retention use separate policy namespaces; all Business row assignments use the composite `(policy_id, business_id, record_class)` FK. Existing dedicated per-Business workflow bundles and shared Answer Core remain unchanged.

**Tech Stack:** PostgreSQL 17.11, explicit SQL migrations and guarded rollback, current PowerShell sandbox tooling, GitHub Actions PostgreSQL validation, synthetic SQL fixtures and two-session concurrency tests.

**Spec:** `PHASE1_PHASE4_BUSINESS_REGISTRY_M005_M006_CANONICAL_IMPLEMENTATION_BASELINE_V1_2026-11-19.md`

## Global Constraints

- M001–M004 remain byte-for-byte frozen; no ID/checksum rewrite and no editing their embedded migration-ledger rows.
- Never execute, manifest, rename or transplant `database/migrations/005_phase1_provider_update_poll_state.sql`; it is an unmanifested incompatible poll-state prototype.
- Do not infer Business_ID values from operational tables, Sheets, names, model output or questionnaire answers.
- Business_ID remains exact-match TEXT; no silent trim/case/numeric coercion.
- Every lifecycle transition and its Business-scoped lifecycle event/retention assignment commit in one PostgreSQL transaction.
- Business and Platform retention never share a namespace or fallback; every Business row uses a same-Business/same-class composite policy FK.
- Runtime receives exact function EXECUTE rights only; no direct table DML/DDL and no blanket future-function grants.
- No Business suspension/activation operation changes customer/contact consent.
- GRACEFUL_DRAIN is the selected V1 behavior; no claim that an already-claimed external send can be recalled.
- No SQL or migration is executed against live `crm_state`; rehearsal uses the isolated PostgreSQL 17.11 tmpfs sandbox only.
- All tests use synthetic IDs and do not create global T-series acceptance IDs unless a separate approved register adds them.

## Review Focus

1. A Business_ID exists in channel_accounts/customer_state/identity_operations but is absent from the approved import manifest — preflight must stop before FK validation.
2. identity_operations references a valid identity_id but carries a different Business_ID/channel/account tuple — composite scope FK must reject it.
3. Two lifecycle requests use the same expected lifecycle_version or idempotency key — exactly one transition/event commits; stale or changed-payload replay conflicts.
4. A Business transitions to SUSPENDED while inbound, M003 processing, M006 poll or outbound work is in flight — no new admission/claim proceeds after its relevant account fence, but already-attempting provider work is never mislabeled cancelled.
5. A Business row or Platform governance row is assigned the wrong retention policy namespace/class — composite FK/resolver rejects it with no fallback.

---

## Task 0: Close the implementation-authority and migration-input gates

**Files:**
- Review: `PHASE1_PHASE4_BUSINESS_REGISTRY_M005_M006_CANONICAL_IMPLEMENTATION_BASELINE_V1_2026-11-19.md`
- Review: frozen `database/migrations/001...` through `004...` and the existing `004a_business_registry.sql`/rollback/checksum manifest.
- Review: the authoritative Business_ID provisioning/import manifest only if existing legacy identifiers must be backfilled; synthetic sandbox tests do not require a production import manifest.
- Review: the selected M005 Business/Platform retention tiers and the enabled class set in `PHASE1_PHASE4_ENGINEERING_DEFAULTS_AND_SIMPLIFICATION_DECISIONS_V1_2026-11-20_FA.md`.

**Interfaces:**
- Consumes: selected V1 engineering defaults, frozen migration checksums, synthetic Business_ID fixtures and (only for legacy backfill) a trusted import manifest.
- Produces: a verified 004a baseline, M005/M006 additive implementation package, exact manifests/tests and separate sandbox evidence.

- [ ] **Step 1: Verify repository and target preconditions.** Read current branch and frozen M001–M004 checksum values; do not infer live DB contents from the repository.
- [ ] **Step 2: Resolve legacy import evidence separately.** Obtain a trusted provisioning manifest only for existing Business_ID backfill. Never infer IDs from workflow constants, operational-table DISTINCT values or Sheet rows. Continue synthetic build/test work without that manifest.
- [ ] **Step 3: Apply the selected lifecycle defaults.** Use the five-state V1 graph and GRACEFUL_DRAIN from the engineering-defaults addendum. No separate owner approval form is required; write tests for every allowed and denied transition.
- [ ] **Step 4: Apply the selected M005 retention baseline.** Use 90 days for terminal content, 30 days for resolved diagnostics and 365 days for audit metadata, with the class-specific clock starts and redaction/hold rules in the engineering-defaults addendum. Seed only classes needed by enabled capabilities. Intake answer/decision storage and Package C/Qdrant classes remain disabled.
- [ ] **Step 5: Apply the selected principal layout.** Use `crm_owner`, `crm_migrator`, `crm_runtime`, one restricted `crm_platform_admin`, and separate exact `crm_poll_runtime` / `crm_retention_worker` capabilities. Use one authenticated platform administrator for V1 request/apply while retaining distinct audit fields. Bind the actual login outside migrations; do not add audit-reader, dual-approval or Package C roles before a real consumer exists.
- [ ] **Step 6: Verify the existing migration identity.** Use the already committed `004a_business_registry` SQL, rollback, checksum, Apply and Rollback entries. Plan M005 as `005_phase1_retention_policy_and_purge` and M006 as `006_phase1_provider_poll_safe_ack`. Keep the unmanifested legacy `005_phase1_provider_update_poll_state.sql` and rollback unchanged and excluded.
- [ ] **Step 7: Pass the evidence and sandbox checklist.** Stop only for missing trusted import evidence, checksum/manifest mismatch, unsafe target, failing structural tests or a genuine external legal requirement. Routine technical defaults do not require another owner approval. Author/apply only in the disposable PostgreSQL 17.11 sandbox.

## Task 1: Verify and rehearse the existing additive Business Registry prerequisite

**Files:**
- Verify existing: `database/migrations/004a_business_registry.sql`
- Verify existing: `database/migrations/004a_business_registry.rollback.sql`
- Verify its fixed checksum and explicit Sandbox.Common / Apply / Rollback / CI references; do not rename or regenerate the migration.
- Test: `database/tests/business_registry_smoke.sql`
- Test: `database/tests/business_registry_fk_smoke.sql`

**Interfaces:**
- Consumes: frozen M001–M004 source, existing 004a SQL/rollback and synthetic tenant fixtures.
- Produces: static consistency evidence and a disposable PostgreSQL 17.11 rehearsal result. Legacy import remains a separate manifest-backed operation; the rehearsal uses synthetic IDs only.

- [ ] **Step 1: Review the committed 004a SQL and rollback.** Confirm it creates only the Registry root, immutability/channel guards, count-only FK preflight and required NOT VALID tenant/scope constraints. Do not create a second Registry migration.
- [ ] **Step 2: Verify immutability and exact TEXT behavior.** In synthetic fixtures, prove blank/whitespace-only IDs are rejected, exact strings are preserved, Business_ID cannot be updated/deleted and duplicate IDs fail.
- [ ] **Step 3: Verify the count-only preflight.** Confirm unregistered tenant roots and identity tuple mismatches are reported as counts only; do not expose business/customer/provider identifiers or payloads.
- [ ] **Step 4: Verify the NOT VALID FK behavior.** Legacy rows may remain pending reconciliation, but every new or updated row must satisfy the Registry and composite identity constraints.
- [ ] **Step 5: Verify channel/lifecycle guards.** A channel cannot be enabled for an unregistered or non-ACTIVE business; a business cannot leave ACTIVE while any channel remains enabled.
- [ ] **Step 6: Verify guarded rollback on a clean disposable target.** It must refuse if Registry rows or dependent references remain; no CASCADE and no live database.
- [ ] **Step 7: Verify the existing normalized checksum exactly matches `01195a1ec9aa86274a4cfbb9d6dc583699f3398c3a5e7a9b31af00e5834a6b8a` in `Sandbox.Common.ps1`; confirm the same digest is embedded in the migration ledger entry.**
- [ ] **Step 8: Run the current explicit 001→002→003→004→004a manifest in a fresh disposable PostgreSQL 17.11 sandbox, then run the focused tests.**
- [ ] **Step 9: Record 004a as the verified existing baseline. Do not import any real legacy Business_ID until its trusted provisioning manifest is available; use synthetic IDs for the sandbox.**

## Task 2: Update the explicit migration runner, rollback, checksum and CI manifests as one change

**Files:**
- Modify: `database/sandbox/Sandbox.Common.ps1`
- Modify: `database/sandbox/Apply-Phase1Migrations.ps1`
- Modify: `database/sandbox/Rollback-Phase1.ps1`
- Modify: `database/sandbox/Run-Phase1SmokeTests.ps1`
- Modify: `database/sandbox/Verify-Phase1MigrationFiles.ps1` only if the shared explicit map requires it
- Modify: `.github/workflows/phase1-postgres-validation.yml`
- Modify: `database/migrations/README.md`
- Modify: `database/sandbox/README.md`

**Interfaces:**
- Consumes: final M005/M006 IDs, normalized checksums and matching rollback files, while preserving the existing 004a manifest entry.
- Produces: one coherent explicit apply/verify/rollback/CI manifest for the complete chain 001→002→003→004→004a→005→006.

- [ ] **Step 1: Add only the new M005 and M006 IDs/paths/checksums to the common map. Keep the existing 004a entry byte-for-byte and semantically unchanged.**
- [ ] **Step 2: Update Apply order.** Keep exact initial V1 order M001→M002→M003→M004→existing 004a Business Registry→M005. Do not include M006 until the separate polling release. Do not use wildcard discovery.
- [ ] **Step 3: Update Rollback in exact reverse dependency order for the initial chain.** Roll back M005 then 004a→004→003→002→001; verify installed checksum before each rollback and refuse on durable references. M006 is not in this manifest.
- [ ] **Step 4: Update the smoke runner and both CI jobs for M005 only.** Update checksum arrays, file lists, expected migration count, apply order, smoke fixtures, rollback order and final clean-schema checks. Do not reserve or add an M006 migration entry yet.
- [ ] **Step 5: Preserve frozen hashes.** Verify the normalized M001–M004 hashes are unchanged.
- [ ] **Step 6: Run Windows PowerShell 5.1 and PowerShell 7 parse/checksum validation.**
- [ ] **Step 7: Run checksum-only preflight.** Expected: every exact migration file matches its embedded/expected checksum; legacy 005 prototype remains excluded.
- [ ] **Step 8: Review the complete manifest as one change.** A partial Apply/Checksum/Rollback/CI update is a failure.

## Task 3: Author M005 retention namespaces, row assignments and first-business bootstrap

**Files:**
- Create: `database/migrations/005_phase1_retention_policy_and_purge.sql`
- Create: `database/migrations/005_phase1_retention_policy_and_purge.rollback.sql`
- Test: `database/tests/m005_retention_scope_smoke.sql`
- Test: `database/tests/business_first_bootstrap_smoke.sql`

**Interfaces:**
- Consumes: the canonical Business Registry, class catalog, selected V1 retention tiers, Platform bootstrap evidence and the selected principal layout.
- Produces: Business/Platform policy namespaces, class resolvers, composite assignment constraints, lifecycle event ledger and atomic onboarding/bootstrap API.

- [ ] **Step 1: Write failing Business/Platform isolation tests.** Business policy cannot satisfy Platform audit; Platform policy cannot satisfy Business content; wrong Business/wrong class assignment is rejected.
- [ ] **Step 2: Write failing bootstrap tests.** Missing Platform policy, missing Business lifecycle policy or incomplete feature-class policy set causes full transaction rollback.
- [ ] **Step 3: Create Business retention registry.** Add Business_ID FK, fixed class allowlist, policy version/effective interval, positive duration, clock start, expiry disposition, retained metadata, hold semantics and approved evidence.
- [ ] **Step 4: Create separate Platform retention registry.** No Business_ID column; only Platform classes; distinct resolver and exact Platform admin/executor capabilities.
- [ ] **Step 5: Create lifecycle-event table under M005.** Bind every event to Business_ID and the exact business_lifecycle_audit policy.
- [ ] **Step 6: Add composite row-assignment FK.** (retention_policy_id,business_id,retention_record_class) references (policy_id,business_id,record_class); fixed per-table class mapping.
- [ ] **Step 7: Bootstrap the first Platform policy.** Use only the approved migration artifact + schema_migrations evidence or another expressly approved bootstrap channel. Keep governance API disabled until verified.
- [ ] **Step 8: Implement first-business bootstrap as one transaction.** Registry row → required Business policy set → Platform governance audit entries → BUSINESS_REGISTERED event under its new Business policy. Any missing prerequisite rolls back the whole transaction.
- [ ] **Step 9: Implement fail-closed resolver and purge guards.** Unknown hold = held; active/current Config/pending rollback and in-flight references block purge.
- [ ] **Step 10: Run M005 targeted fixtures and rollback-only smoke.** Use synthetic values only; do not read or mutate real customer/source/provider payloads.

## Task 4: Implement Business lifecycle, account fencing and exact authorization APIs

**Files:**
- Create/additive SQL: only in the approved migration package(s) and exact owner-reviewed function contracts.
- Test: `database/tests/business_registry_suspension_smoke.sql`
- Test: `database/tests/business_registry_concurrency_ci.py`
- Test: exact signature/grant-denial assertions in the approved permission fixture.

**Interfaces:**
- Consumes: Business Registry, lifecycle event/retention policy, authenticated actor mapping and channel-account table.
- Produces: registration/read/transition/approval APIs; atomic SUSPENDED/OFFBOARDING account fence; separate account provision/verify/enable/disable boundaries.

- [ ] **Step 1: Write failing CAS/idempotency/concurrency tests.**
- [ ] **Step 2: Implement exact register/import API.** Authenticated issuer only; idempotency key + request fingerprint; approved import mode; no LLM/runtime/customer registration.
- [ ] **Step 3: Implement bounded Business read projection.** No Config payload, secrets, source locators or unrelated data.
- [ ] **Step 4: Implement V1 lifecycle authorization.** Resolve actor from the authenticated DB/session mapping; one trusted platform admin may request and apply in V1, while request/decision/evidence fields remain distinct. Require expected_lifecycle_version and return stable bounded conflicts for invalid/stale transitions.
- [ ] **Step 5: Implement SUSPENDED/OFFBOARDING transaction.** Business row → deterministic account row locks → disable enabled accounts → append retained event → increment lifecycle version; commit atomically.
- [ ] **Step 6: Implement reactivation separately.** Business may become ACTIVE after readiness; no account is auto-enabled.
- [ ] **Step 7: Keep channel-account operations distinct.** Business existence does not verify or enable a provider account.
- [ ] **Step 8: Verify consent isolation.** Business lifecycle does not change any contact's «شروع»/«توقف» state.
- [ ] **Step 9: Verify M002/M003/M006 races.** New admissions/claims are fenced; already-attempting sends remain unknown until provider reconciliation; M003 already-claimed finalization behavior is tested rather than assumed.
- [ ] **Step 10: Verify every exact GRANT/REVOKE and absence of direct runtime DML/DDL.**

## Deferred future task — M006 poll safe-ack (only if polling is introduced)

**Not part of the initial V1 release.** Do not create migration 006, add it to the explicit apply/rollback/CI manifests, initialize a poll cursor, create a poller workflow or request provider polling credentials as part of this plan. The webhook path remains the initial receive mode; its durable acknowledgement must be solved through commit-before-ack using the existing inbound PostgreSQL API.


**Files:**
- Create: `database/migrations/006_phase1_provider_poll_safe_ack.sql` (final filename/ID must match approved migration manifest)
- Create matching rollback.
- Test: `database/tests/m006_poll_suspension_smoke.sql`
- Test: `database/tests/m006_poll_concurrency_ci.py`

**Interfaces:**
- Consumes: verified channel-account binding, active M005 poll-failure/operation policies, M003 durable journal/conflict evidence and the selected restricted `crm_poll_runtime` capability.
- Produces: M006 poll cursor, singleton lease/generation, safe-ack API, sanitized failure/operation audit and coordinated recovery operations.

- [ ] **Step 1: Write failing cursor-independence tests.** M006 safe-ack is independent from M003 terminal processing status.
- [ ] **Step 2: Implement exact lease claim/heartbeat/release with generation fencing.**
- [ ] **Step 3: Implement safe-ack advance only over a contiguous durable M003 journal/conflict prefix.** No numeric skip and no M003-only gap bypass.
- [ ] **Step 4: Implement sanitized poll-failure/operation records.** Use canonical class key `provider_poll_failure_detail`; do not store raw provider payloads/secrets/private URLs.
- [ ] **Step 5: Require exact active M005 policy assignments for all new M006 durable records.**
- [ ] **Step 6: Implement suspension behavior.** Disable blocks new lease/heartbeat/ack. Exact lease release remains allowed. Already-issued HTTP request may return; only the narrowly approved sanitized failure path may run, with no new M003 journal write or safe-ack advance.
- [ ] **Step 7: Implement coordinated numeric-gap resolution as one transaction across account → poll cursor → M003 processing cursor and both audit ledgers.**
- [ ] **Step 8: Keep the unmanifested legacy 005 file excluded and unchanged.**
- [ ] **Step 9: Run targeted M006 smoke and two-session tests.**

## Task 6: Full disposable release rehearsal and checkpoint

**Files:**
- Update: `CURRENT_STATE.md`
- Update: `NEXT_ACTION.md`
- Update: release report and exact migration/source contract references.

- [ ] **Step 1: Run Sandbox Run 1** (verify checksums → fresh PostgreSQL 17.11 tmpfs → apply → targeted smoke → exact reverse SQL rollback → verify clean schemas → stop/remove container).
- [ ] **Step 2: Run Sandbox Run 2** (fresh container → apply → smoke prerequisites → concurrency harnesses → stop/remove container; no SQL rollback of committed audit/history rows).
- [ ] **Step 3: Run the entire focused authorization matrix** including runtime direct-DML denial, cross-tenant retention assignment, first-business bootstrap, suspension races and rollback refusal.
- [ ] **Step 4: Re-verify M001–M004 hashes, existing 004a checksum and legacy 005 exclusion.**
- [ ] **Step 5: Record evidence separately:** static source findings, sandbox apply/rollback, smoke results, concurrency results, CI results and any not-run gates.
- [ ] **Step 6: Update project checkpoints and stop.** Do not connect M006 to live Bale or activate any n8n channel workflow as part of this plan.

---

## Out of scope

- Phase 4 Google Sheets Data_Dictionary/Crosswalk edits and permission flags.
- Business Config revision/Config Engine physical schema; handled by its own plan.
- Resource Binding/Resolver and Qdrant projection API; handled by its own plan.
- Money-unit source adapter/formatter/Guard until the exact inventory source and metadata contract are revalidated.
- Main `bale_crm 2`, T-086, extractor harnesses and Phase 4 lifecycle workflows.
- Production send/receive, Provider/Bale/SMS calls, credential changes, Docker/deployment changes or live customer/price/source data reads.

**Execution gate (superseding 2026-11-20):** A1–A6 technical defaults are selected in the engineering-defaults addendum. Task 0 is an evidence/sandbox gate, not an owner questionnaire. Disposable PostgreSQL 17.11 work may proceed with synthetic IDs once repository checksum/manifest checks pass; a missing legacy import manifest blocks only legacy backfill/validation and any dependent live integration. No live `crm_state` migration or production backfill is authorized.


## Migration responsibility clarification — no lifecycle event before M005

The additive Business Registry prerequisite in Task 1 owns identity roots, approved Business_ID registration/import preflight, minimum status representation and tenant-root FKs only. It must not create ordinary Business lifecycle events or enable any lifecycle transition API that writes such events before M005 exists.

M005 creates the lifecycle event ledger and exact business_lifecycle_audit assignment. The first operational Business bootstrap (Registry row + initial required Business policies + Platform governance audit + BUSINESS_REGISTERED event) happens only after the first Platform retention policy is installed and verified, in one transaction. Imported identity roots may remain non-operational until their complete required M005 policy set is seeded. Task 4 lifecycle transition APIs remain gated until Task 3's ledger/policy bootstrap passes.
