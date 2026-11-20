$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "Sandbox.Common.ps1")
Assert-Phase1SandboxRunning
Assert-Phase1MigrationChecksums

$state = Get-Phase1SandboxQuery -Sql "SELECT CASE WHEN to_regnamespace('crm_control') IS NULL AND to_regnamespace('crm_identity') IS NULL AND to_regnamespace('crm_runtime') IS NULL THEN 'clean' ELSE 'not_clean' END"
if ($state -ne "clean") {
    throw "Refusing to apply: target sandbox is not empty. Use the rollback script or stop and recreate the disposable sandbox."
}

$confirmation = Read-Host "Type APPLY PHASE1 SANDBOX to apply migrations 001 through 008"
if ($confirmation -cne "APPLY PHASE1 SANDBOX") {
    Write-Host "No migration was applied."
    exit 0
}

$files = @(
    "database/migrations/001_phase1_canonical_runtime_schema.sql",
    "database/migrations/002_phase1_atomic_runtime_functions.sql",
    "database/migrations/003_phase1_provider_update_ordering.sql",
    "database/migrations/004_phase1_identity_lifecycle.sql",
    "database/migrations/004a_business_registry.sql",
    "database/migrations/005_phase1_retention_policy_and_purge.sql",
    "database/migrations/006_phase1_business_config_revision_engine.sql",
    "database/migrations/007_phase1_business_config_guarded_evidence_and_pinning.sql",
    "database/migrations/008_phase1_config_evidence_reverification.sql"
)
foreach ($file in $files) {
    Write-Host "Applying $file"
    Invoke-Phase1SandboxFile -RepositoryPath $file
}

Assert-Phase1MigrationsInstalled
Write-Host "All nine migrations are installed in the isolated phase1_sandbox database."
