# Phase 1 — Windows PowerShell Preflight CI Validation

**Result: PASS — Windows PowerShell 5.1 + PowerShell 7**  
**Workflow:** Phase 1 PostgreSQL 17 validation  
**Run:** [42853261202](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/42853261202) (run number 19)  
**Commit:** `b4e171adb7f5f47349987e5a7aeddf0051c6e155`  
**Job:** `windows-powershell-preflight` / job ID `129959370732`

## Executed checks

1. Windows PowerShell 5.1 parser processed all seven scripts in `database/sandbox`:
   - `Apply-Phase1Migrations.ps1`
   - `Rollback-Phase1.ps1`
   - `Run-Phase1SmokeTests.ps1`
   - `Sandbox.Common.ps1`
   - `Start-Phase1Sandbox.ps1`
   - `Stop-Phase1Sandbox.ps1`
   - `Verify-Phase1MigrationFiles.ps1`

   All seven emitted `POWERSHELL 5.1 PARSE PASS`; no parser errors occurred.

2. `Verify-Phase1MigrationFiles.ps1` executed under Windows PowerShell 5.1. It verified all four normalized UTF-8 SHA-256 values:
   - 001: `612c6dd617aca0fc2f63825557e2b49854d0cd50eccffa688c23611f51fdf941`
   - 002: `f037aaeb75b667ce7956e7a903512f59af529ce7d270991b47ad97ef7307e350`
   - 003: `2f1274866f61b02a90362bf83fe3a21d9300f832b130887e76b9208f0c8b0295`
   - 004: `cc3281da06b9c7e856025e974d99b88132e4f36f08784aa328dc0936f9b84b1a`

3. The same checksum verifier executed again under PowerShell 7. All four values matched.

## Scope and limitations

The run's three jobs all concluded `success`: sequential PostgreSQL 17 apply/smoke/rollback, identity plus provider two-session concurrency, and Windows PowerShell preflight.

This job is **syntax + file-integrity validation only**. It does not start Docker, create a PostgreSQL container, test Compose interpolation/port binding/tmpfs, run psql through `docker compose exec`, or execute Start/Apply/Smoke/Rollback/Stop against the owner's Windows Docker Desktop. Those runtime/operator checks remain open until performed in the owner's local clone.

No production database, n8n workflow, Sheet, Qdrant or provider state was accessed or changed by this Windows preflight.
