# Phase 1 — Additive Business Registry Migration Release Engineering Checklist

**Date:** 2026-11-17  
**Status:** RELEASE ENGINEERING PLAN — NO SQL / NO MIGRATION ID / NO EXECUTION  
**Purpose:** Map the approved future Business Registry + M005 + M006 design onto the exact existing sandbox and CI tooling, without changing the current frozen 001–004 chain.

## 1. Existing tooling facts verified

The repository does not auto-discover migration files. The current migration package is explicitly pinned to four migrations:

- database/sandbox/Apply-Phase1Migrations.ps1 checks the target is clean, requires the exact interactive confirmation APPLY PHASE1 SANDBOX, then applies exactly 001→002→003→004.
- database/sandbox/Rollback-Phase1.ps1 requires ROLLBACK PHASE1 SANDBOX, verifies each installed checksum, and executes exactly 004→003→002→001. It checks the migration ledger and refuses to continue from schemas without a ledger.
- database/sandbox/Sandbox.Common.ps1 hard-codes the four expected SHA-256 checksums, migration paths, installed-ledger list and verification count.
- database/sandbox/Run-Phase1SmokeTests.ps1 runs the exact three rollback-only fixtures (002/003/004) and checks synthetic channel-account cleanup.
- database/sandbox/Verify-Phase1MigrationFiles.ps1 delegates to the common checksum verifier; it does not start Docker.
- .github/workflows/phase1-postgres-validation.yml repeats the explicit four-file checksum list, four-file apply order, migration count = 4, smoke fixture list, rollback order and final clean-schema assertion in both PostgreSQL jobs.
- The workflow also parses the sandbox PowerShell scripts under Windows PowerShell 5.1 and verifies frozen checksums under Windows PowerShell 5.1 and PowerShell 7.
- database/sandbox/README.md explicitly describes the two-run local procedure: Run 1 apply/smoke/SQL rollback; Run 2 concurrency and container disposal (no SQL rollback after committed audit/history fixtures).

**Implication:** Adding a migration file alone does not include it in Apply, Rollback, CI, checksum validation or installed-ledger verification. The entire manifest must be updated intentionally.

## 2. Proposed migration order — owner approval still required

Do not assign a final identifier until the migration owner approves it. The dependency target for review is:

1. Existing 001 — canonical base schema (frozen).
2. Existing 002 — atomic runtime functions (frozen).
3. Existing 003 — provider update ordering (frozen).
4. Existing 004 — customer identity lifecycle (frozen).
5. New additive Business Registry prerequisite — exact migration ID/file name OPEN.
6. M005 — Business + Platform retention registries, policy assignment, holds, conflict disposition and purge; owner decisions still open.
7. M006 — provisional Bale poll safe-ack cursor/failure ledger; depends on exact approved M005 policy rows.
8. Later source connection/source binding/source sync registry; remains downstream.

The Business Registry migration is a separate additive prerequisite in the recommended design. M005 remains retention, M006 remains polling. Do not edit or rename 001–004, and do not change their embedded/expected checksum values.

## 3. One reviewed manifest must be updated as a unit

Once all owner decisions pass, one change set must update:

| File | Exact change required |
|---|---|
| New database/migrations/<approved-id>_business_registry.sql | Create Business Registry, required root FKs, approved Business status schema/reference, and only the objects assigned to this migration |
| Matching .rollback.sql | Reverse dependency order; refuse rollback if Business_ID rows, account/customer/identity/policy/event references or durable audit/history exist |
| database/sandbox/Sandbox.Common.ps1 | Add exact new migration ID → expected normalized SHA-256 and path; include it in all exact-order/checksum/installed-ledger arrays |
| database/sandbox/Apply-Phase1Migrations.ps1 | Add the new migration exactly after 004 and before M005; keep explicit ordering and exact typed confirmation; do not use wildcard discovery such as Get-ChildItem *.sql |
| database/sandbox/Rollback-Phase1.ps1 | Add the exact new rollback entry in reverse order; verify its installed checksum before rollback; ensure later M005/M006 dependencies are already rolled back |
| database/sandbox/Run-Phase1SmokeTests.ps1 | Add the dedicated Business Registry smoke fixture(s), preserving the existing rollback-only fixtures and synthetic-cleanup assertions |
| database/sandbox/Verify-Phase1MigrationFiles.ps1 | Reuse the common explicit map; ensure the new migration is part of the checksum-only verification without starting Docker |
| .github/workflows/phase1-postgres-validation.yml | Update both PostgreSQL jobs: checksum arrays, apply order, expected migration count, smoke fixtures, reverse rollback and final schema cleanup; include required registry concurrency tests |
| database/migrations/README.md | Update manifest and exact responsibilities/dependencies; clearly distinguish new registry migration vs M005 vs M006 |
| database/sandbox/README.md | Update exact number/order of migrations, apply/rollback instructions, test/run separation and expected CI coverage |
| PHASE1 source contracts / CURRENT_STATE.md / NEXT_ACTION.md | Record exact accepted migration ID, checksums, owner approvals, test evidence and the fact that M001–M004 remain frozen |

Do not partially update one of Apply/Checksum/Rollback/CI; a half-updated manifest must fail preflight rather than appear ready.

## 4. Business Registry migration contents and exclusions

Subject to owner decisions, the additive registry migration is limited to:
- one canonical Business Registry root keyed by immutable Business_ID;
- the owner-approved business lifecycle state representation, exact allowed values and versioning;
- creation/registration evidence fields that do not store secrets;
- direct Business_ID FK for channel_accounts;
- direct Business_ID FK for customer_state;
- direct Business_ID FK and identity-scope consistency FK for identity_operations (M004 remains frozen; the new migration must preflight and add only the approved additive constraints);
- supporting registration/lookup/enablement functions only if their retention, event-audit and least-privilege prerequisites are satisfied.

Do not put Business Profile values, config JSON, customer content, channel credentials, source locators, Qdrant names, workflow IDs, template/provider entitlements or contact permissions in the Business Registry root.

Business lifecycle event audit and its business-retention policy are created/activated only according to the approved M005 bootstrap contract. Do not create a lifecycle transition API that can commit a state change without its required audited event/policy.

## 5. M005 and M006 acceptance prerequisites

### M005
- Business policy namespace: Business_ID + record_class, with real FK to Business Registry and no cross-business/global fallback.
- Platform policy namespace: separate platform-only policy for retention_governance_audit, no fake Business_ID and no tenant fallback.
- Explicit policy class list, owner-approved positive durations, clock starts, expiry actions, legal-hold rules and retained metadata.
- Bootstrap of the first platform policy requires explicit owner approval captured by the migration artifact/ledger or another approved bootstrap audit channel.
- First-business onboarding atomically inserts Business Registry + initial per-business policy set + platform governance audit entries + initial lifecycle event after its required Business policy exists.
- Business/config revision/audit, lifecycle audit, M006 poll, source sync and catalog projection classes all retain separate class identities and cannot inherit each other's TTL.

### M006
- claim_provider_poll_lease requires verified + enabled channel account.
- heartbeat_provider_poll_lease and advance_provider_poll_safe_ack do not progress after account disablement.
- Exact lease release remains possible when disabled.
- A request already authorized/in flight before suspension may return, but new M003 journal writes are denied and M006 must not advance the ack while disabled.
- Keep M006 after M005; no provider API request is part of migration rehearsal.

## 6. Required new smoke fixtures (targeted only)

Add distinct rollback-only fixtures, not a blanket rerun of unrelated acceptance tests:

- business_registry_smoke.sql: immutable Business_ID, approved lifecycle status reference, unique registration idempotency, current state version/CAS, invalid transition rejection and exact role grants.
- business_registry_fk_smoke.sql: unknown Business_ID rejected by channel_accounts/customer_state/identity_operations; identity_operations composite tuple mismatch rejected; existing child composite FK chains remain intact.
- business_registry_suspension_smoke.sql: suspension disables only currently enabled accounts; all-or-nothing rollback; exact inbound/provider Update duplicate replay; new admissions/claims blocked; active conversation batch semantics match GRACEFUL_DRAIN/HARD_STOP owner decision; pending/attempting/unknown send handling; reactivation does not automatically re-enable accounts.
- m005_retention_scope_smoke.sql: Business policy cannot resolve platform class; platform policy cannot resolve Business class; missing policy fails closed; first platform bootstrap evidence; first-business atomic bootstrap; hold/disposition/purge/redaction idempotency; no tenant/platform cross-purge.
- Later m006_poll_suspension_smoke.sql: lease claim/heartbeat/safe-ack disabled behavior, exact release, replay after reactivation, no ack across an unjournaled Update.

These tests must use synthetic business IDs only and roll back their writes where the test strategy requires. No real customer/provider data or secret.

## 7. Required concurrency / negative permission harness

Add two-session tests for:
1. suspend vs channel-account enable (one outcome wins; no enabled account remains under suspended business);
2. suspend vs inbound acceptance (either inbound commits before suspension or it is rejected after; no partial state);
3. suspend vs conversation batch claim (new batch blocked, already active batch follows chosen drain policy);
4. suspend vs outbound claim (pre-claimed attempt remains an in-flight ambiguity; no new claim after suspension);
5. suspend vs poll lease/heartbeat/safe-ack after M006 is implemented;
6. two concurrent registrations with same idempotency key;
7. two lifecycle transitions with same expected current revision (one winner, one stale conflict);
8. two first-business policy bootstraps for the same idempotency key;
9. runtime cannot register/suspend/reactivate, edit policy, write audit tables or purge;
10. config editor cannot use schema migration, platform retention admin or provider operator functions;
11. purge worker cannot update Business_Status, channel-account enabled flags or current config pointers.

All exact function signatures and GRANT/REVOKE statements must be asserted. No broad GRANT EXECUTE ON ALL FUNCTIONS or runtime direct table DML/DDL.

## 8. Apply and rollback choreography

**Sandbox Run 1 — clean apply/smoke/SQL rollback**
- verify all migration checksums (no Docker required);
- start the dedicated PostgreSQL 17.11 tmpfs sandbox;
- check exact clean target and migration ledger;
- apply the full explicit ordered manifest;
- run rollback-only smoke fixtures;
- verify synthetic rows/objects are cleaned;
- execute strict reverse rollback in reverse dependency order;
- verify all Phase 1 schemas/objects and migration ledger entries are absent;
- stop and remove the disposable container.

**Sandbox Run 2 — concurrency**
- start a fresh tmpfs sandbox;
- verify/apply the same manifest;
- run smoke prerequisites and two-session tests;
- do not delete committed audit/lifecycle records or bypass rollback guards to force SQL rollback;
- dispose only by stopping/removing the disposable container;
- record that SQL rollback was proven in Run 1, while Run 2 used container disposal.

CI must mirror the explicit migration list in both PostgreSQL jobs, use only the temporary service, verify the clean schema after reverse rollback in Run 1, and retain separate test evidence for concurrency.

## 9. Stop conditions

Stop preflight/apply and do not attempt automatic repair if:
- the installed migration ledger differs from the exact approved migration IDs/checksums;
- any of the three tenant-root Business_ID sets contain an unmatched/ambiguous ID;
- any identity_operations row's identity_id does not match its repeated Business_ID/channel/account scope;
- any owner-approved Business_ID import is missing/duplicated/invalid;
- a Business status value/transition is not part of the approved state machine;
- any required retention policy is missing/expired/unapproved;
- a role grant exceeds its reviewed exact function/table boundary;
- a rollback would delete registered businesses, committed audit, policies, channel accounts, customer state or identity history;
- CI is updated incompletely across either PostgreSQL job or the Windows PowerShell preflight.

## 10. Current state

This is a release-engineering plan only. No PowerShell, SQL, CI workflow, README, migration manifest, checksum, rollback, PostgreSQL container, database object, role/grant, Business_ID, Sheet/Crosswalk value, workflow, provider/SMS operation, Qdrant object, Docker setting or runtime state was changed. M001–M004 remain frozen; no new migration ID is selected; M005/M006 remain unimplemented.
