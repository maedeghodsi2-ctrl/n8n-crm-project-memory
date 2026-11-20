$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "Sandbox.Common.ps1")
Assert-Phase1SandboxRunning
Assert-Phase1MigrationChecksums

$state = Get-Phase1SandboxQuery -Sql "SELECT CASE WHEN to_regnamespace('crm_control') IS NULL AND to_regnamespace('crm_identity') IS NULL AND to_regnamespace('crm_runtime') IS NULL THEN 'clean' ELSE 'not_clean' END"
if ($state -ne "clean") {
    throw "Refusing to apply: target sandbox is not empty. Use the rollback script or stop and recreate the disposable sandbox."
}

$confirmation = Read-Host "Type APPLY PHASE1 SANDBOX to apply migrations 001 through M005 (legacy smoke before M005)"
if ($confirmation -cne "APPLY PHASE1 SANDBOX") {
    Write-Host "No migration was applied."
    exit 0
}

$files = @(
    "database/migrations/001_phase1_canonical_runtime_schema.sql",
    "database/migrations/002_phase1_atomic_runtime_functions.sql",
    "database/migrations/003_phase1_provider_update_ordering.sql",
    "database/migrations/004_phase1_identity_lifecycle.sql",
    "database/migrations/004a_business_registry.sql"
)
foreach ($file in $files) {
    Write-Host "Applying $file"
    Invoke-Phase1SandboxFile -RepositoryPath $file
}

# Legacy fixtures must run before M005: after M005, all durable Business writes require an approved class policy.
foreach ($fixture in @(
    "database/tests/002_phase1_atomic_runtime_api_smoke.sql",
    "database/tests/003_phase1_provider_update_ordering_smoke.sql",
    "database/tests/004_phase1_identity_lifecycle_smoke.sql",
    "database/tests/004a_business_registry_smoke.sql"
)) {
    Write-Host "Running pre-M005 rollback-only fixture: $fixture"
    Invoke-Phase1SandboxFile -RepositoryPath $fixture
}

Write-Host "Applying database/migrations/005_phase1_retention_policy_and_purge.sql"
Invoke-Phase1SandboxFile -RepositoryPath "database/migrations/005_phase1_retention_policy_and_purge.sql"

Assert-Phase1MigrationsInstalled
Write-Host "All six migrations are installed in the isolated phase1_sandbox database."
