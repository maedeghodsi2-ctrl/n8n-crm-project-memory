# Phase 1 — Identity, Ingress and Outbox Two-Session CI Validation

**Result: PASS — PostgreSQL 17.11, isolated GitHub Actions service**  
**Workflow run:** 42845176747 (run number 14)  
**Commit:** `e2a81db1023c31e219b29543eb0e4d8050964921`  
**Concurrency job:** `postgres-17-identity-concurrency` / job ID `129930613898`  
**Run URL:** https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/42845176747

## Environment and safety boundary

- PostgreSQL image: `postgres:17.11`
- Database: `phase1_sandbox`
- Roles created only inside this ephemeral service: `crm_owner`, `crm_migrator`, `crm_runtime`
- Synthetic business/account only: `SYNTHETIC_IDENTITY_CI / test_channel / test_account_ci`
- The workflow ran checksum validation, applied migrations 001→004 and executed rollback-only smoke fixtures 002/003/004 before concurrency testing.
- The two-session job then intentionally committed synthetic audit and lifecycle rows. It did **not** SQL-rollback them; GitHub Actions disposed the complete ephemeral PostgreSQL service after the job.
- No live `crm_state`, n8n workflow, Google Sheet, Qdrant collection, Bale account, or production credential was used or changed.

## Executed concurrency scenarios

| Scenario | First transaction | Competing transaction | Required observation | Result |
|---|---|---|---|---|
| A — inbound first | `accept_inbound_message` | `rebind_customer_identity` | B waits on advisory lock; after A commits, rebind returns `pending_work`; inbound stays linked to old verified Customer_ID | PASS |
| B — rebind first | `rebind_customer_identity` | `accept_inbound_message` | Inbound waits on advisory lock; after rebind commits, new inbound binds to replacement identity/Customer_ID | PASS |
| C — concurrent provisioning | Same exact `provision_customer_identity` request | Same participant, same idempotency key/request | One `provisioned`, one `duplicate_noop`; one open candidate and one audit row; changed request under same key returns `idempotency_conflict` | PASS |
| D1 — send claim first | `claim_outbound_intent` | `rebind_customer_identity` | Claim holds identity SHARE; operator waits on row/transaction lock, then sees `attempting` and returns `pending_work`; outbox attempt_count=1 and old identity stays verified | PASS |
| D2 — rebind first | `rebind_customer_identity` | `claim_outbound_intent` | Operator cancels pending outbox and supersedes old identity; waiting claim fails closed (`identity_not_currently_verified` or `no_pending_intent`); attempt_count remains 0 | PASS |

## Observed PostgreSQL lock waits

The job log explicitly recorded:
- Scenario A: `phase1-ci-a-rebind waited on Lock|advisory`.
- Scenario B: `phase1-ci-b-inbound waited on Lock|advisory`.
- Scenario C: `phase1-ci-c-provision-b waited on Lock|advisory`.
- Scenario D1: `phase1-ci-d1-rebind waited on Lock|transactionid` while the sender held the identity row SHARE lock.
- Scenario D2: `phase1-ci-d2-claim waited on Lock|transactionid` while rebind held the identity row FOR UPDATE lock.

All five expected assertions completed:
`PASS: A inbound-first ordering`, `PASS: B rebind-first ordering`, `PASS: C exact replay and changed-request conflict`, `PASS: D1 claim-first ordering`, `PASS: D2 operator-first ordering`.

The terminal line was:
`PASS: Migration 004 two-session concurrency scenarios A, B, C, D1 and D2.`

## CI harness corrections found on the way

The first run of the expanded workflow failed before running the concurrency script because the pinned `psycopg-binary==3.2.3` package was no longer available. The dependency was changed to `psycopg[binary]==3.2.13`.

The next run exposed a Python fixture helper issue: it called `fetchone()` after a plain channel-account INSERT. The setup now executes that INSERT without expecting a result row.

These were harness/CI issues; the SQL migration and all three SQL smoke prerequisites passed in both runs. The final run above includes the corrected harness and is the authoritative concurrency result.

## What this establishes

- The participant advisory lock actually serializes first-message ingress against identity rebind in both orderings.
- The idempotency lock serializes exact provision replay and prevents duplicate candidate/audit creation.
- Sender claim and operator rebind serialize on the identity row before outbox state changes.
- A pending unsent intent is cancelled by rebind; an already-attempting send prevents rebind until provider outcome reconciliation.
- These checks ran as separate PostgreSQL sessions against PostgreSQL 17.11, not as a sequential simulation.

## Remaining limitations and next gates

1. This CI does not validate the manual provider update ordering runbook for Migration 003; that runbook remains NOT EXECUTED.
2. The repository's PowerShell Start/Apply/Smoke/Rollback/Stop scripts have not yet been executed on the owner's Windows Docker environment. The Linux CI job exercises the SQL and Python paths directly.
3. Real Bale provider identity/account mapping, webhook 2xx/5xx behavior and actual inbound/outbound provider exchange remain unverified.
4. Retention Migration 005 remains design-only pending explicit owner decisions. No retention duration or legal-hold policy is assumed.
5. The finite acceptance register remains frozen at 45 scenarios (32 PASS_CANDIDATE, 11 BLOCKED, 2 NOT RUN). This concurrency CI is implementation rehearsal evidence, not a new acceptance-test ID.

**Decision:** Migration 004 now has PASS evidence for source review, sequential PostgreSQL 17.11 apply/smoke/reverse rollback, and two-session identity/ingress/outbox concurrency. It is still not production-deployed; the main `bale_crm 2` workflow remains inactive/unpublished.
