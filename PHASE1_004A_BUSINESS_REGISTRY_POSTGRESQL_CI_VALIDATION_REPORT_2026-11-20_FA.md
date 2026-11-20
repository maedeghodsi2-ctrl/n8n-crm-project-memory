# گزارش اعتبارسنجی PostgreSQL مهاجرت 004a — 2026-11-20

## نتیجه

<badge>PASS — GitHub Actions</badge>

- PR: #3 — https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/pull/3
- PR branch commit tested: `fbd6d9cac3953122b87bad62c52a7abfb715f8a1`
- PR merge commit: `677ed63ac0e89babf4f403db2a6923a092f92142`
- GitHub Actions run: `44708193528` (run #48), completed / success.
- Target: isolated GitHub-hosted PostgreSQL 17.11 service, database `phase1_sandbox`.

## Test-only change

Only `database/tests/004a_business_registry_smoke.sql` changed in PR #3. The rollback-only synthetic fixture now also proves:

1. `A001` remains an exact text value.
2. `A001` and `a001` remain distinct values.
3. Numeric-looking text values `001` and `1` remain distinct; no numeric coercion occurs.
4. Leading/trailing whitespace is rejected instead of silently trimmed.
5. An exact duplicate `A001` is rejected by the Registry primary key.

No migration SQL was modified by this PR.

## CI job evidence

| Job | Result | What passed |
|---|---|---|
| `postgres-17-sandbox` | PASS | PostgreSQL 17.11 service, sandbox roles, migration checksums 001–004a, apply, rollback-only smoke fixtures including 004a, reverse rollback 004a→001, final schema cleanup |
| `postgres-17-identity-concurrency` | PASS | checksums, apply 001–004a, smoke prerequisites including 004a, two-session identity/ingress/outbox tests, two-session provider-update ordering tests, disposable-database assertion |
| `windows-powershell-preflight` | PASS | PowerShell 5.1 parser across sandbox scripts, checksum verifier under Windows PowerShell 5.1 and PowerShell 7 |

## Interpretation

- Existing `004a_business_registry.sql`, its rollback and checksum `01195a1ec9aa86274a4cfbb9d6dc583699f3398c3a5e7a9b31af00e5834a6b8a` pass the current isolated PostgreSQL 17.11 CI rehearsal and the enhanced rollback-only conformance fixture.
- The Registry migration is now backed by a successful run that includes the exact-text/case/numeric-lookalike assertions. The test-only fixture is merged to `main`.
- This validates the committed SQL and tests in GitHub-hosted ephemeral services. It is not the owner's local Docker/PowerShell rehearsal and does not test live `crm_state`.
- No existing production Business_ID was read/imported; no real business or customer data was used.

## Scope and non-actions

- `004a_business_registry.sql` and M001–M004 were not changed.
- No migration was applied to live `crm_state`.
- No role/grant was changed outside the disposable CI service.
- No n8n workflow, Google Sheet, Qdrant collection, provider account, credential, Docker deployment or runtime activation was changed.
- Main `bale_crm 2` remains inactive/unpublished and unchanged; Phase 4 remains paused.

## Next step

Proceed with the M005 retention and lifecycle foundation on a separate implementation branch. M006 poll safe-ack is deferred from the initial V1 because the receive path remains webhook-based; its design is preserved for a later polling release. M005 work must include policy-bound row writes, Business/Platform namespace isolation, bootstrap, lifecycle CAS/GRACEFUL_DRAIN, hold-aware expiry/redaction and bounded tests. Keep all work in disposable PostgreSQL 17.11 CI until fully validated.

