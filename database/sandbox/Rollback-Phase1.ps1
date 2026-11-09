$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "Sandbox.Common.ps1")
Assert-Phase1MigrationsInstalled

$confirmation = Read-Host "Type ROLLBACK PHASE1 SANDBOX to drop only Phase 1 schemas in this disposable database"
if ($confirmation -cne "ROLLBACK PHASE1 SANDBOX") {
    Write-Host "No rollback was run."
    exit 0
}

$files = @(
    "database/migrations/003_phase1_provider_update_ordering.rollback.sql",
    "database/migrations/002_phase1_atomic_runtime_functions.rollback.sql",
    "database/migrations/001_phase1_canonical_runtime_schema.rollback.sql"
)
foreach ($file in $files) {
    Write-Host "Running $file"
    Invoke-Phase1SandboxFile -RepositoryPath $file
}

$remaining = Get-Phase1SandboxQuery -Sql "SELECT count(*) FROM pg_namespace WHERE nspname IN ('crm_control','crm_identity','crm_runtime')"
if ($remaining -ne "0") {
    throw "Rollback verification failed: found $remaining Phase 1 schemas."
}
Write-Host "Rollback verified: all three Phase 1 schemas are absent."
Write-Host "Sandbox roles still exist only inside this disposable container; Stop-Phase1Sandbox.ps1 removes the container."
