# M005 Registration and Lifecycle Concurrency Runbook

This is an optional local rehearsal of the same two-session test that GitHub Actions runs at `database/tests/005_phase1_retention_policy_lifecycle_concurrency_ci.py`.

## Safety

- Run only against the disposable `phase1_sandbox` PostgreSQL 17 cluster from `database/sandbox/compose.yaml`.
- The script **commits synthetic Business Registry and lifecycle rows**. It does not wrap its work in a rollback transaction.
- Use a fresh disposable sandbox or a second sandbox run reserved for concurrency testing. Do not use `crm_state`, production, or a database containing real Business_IDs.
- When finished, stop and remove the disposable tmpfs container. Do not manually delete retained rows or bypass lifecycle/rollback guards.

## Prerequisites

1. Start a fresh disposable cluster.
2. Verify checksums, apply migrations 001–005 and run the rollback-only Smoke fixtures.
3. Use the Python environment that has `psycopg[binary]==3.2.13`.

## Run

Set connection variables to the disposable PostgreSQL service (the CI defaults are host `127.0.0.1`, port `5432`, database `phase1_sandbox`, user `postgres`). Then run:

```powershell
python .\database\tests\005_phase1_retention_policy_lifecycle_concurrency_ci.py
```

The script refuses a database other than `phase1_sandbox` and a server outside PostgreSQL 17.

## Expected evidence

- Same-key/same-payload parallel registrations return exactly one `registered` and one `duplicate_noop`, with the same generated UUID v4 Business_ID.
- Two different Lifecycle transitions racing on expected version 2 return exactly one `transitioned` and one `version_conflict`.
- Final Lifecycle version is 3 and exactly three lifecycle events exist: registration, activation, and the one winning concurrent transition.

## Cleanup and record

This run commits only synthetic data, so do not use the SQL rollback script after the concurrency suite. Stop the disposable sandbox container; tmpfs disposal is the cleanup. Record that the concurrency sandbox was disposed, not SQL-rolled back. The separate clean Apply/Smoke/Rollback run is the rollback evidence.

GitHub-hosted execution evidence: CI run [44718103678](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/44718103678), job `postgres-17-identity-concurrency`, PASS.
