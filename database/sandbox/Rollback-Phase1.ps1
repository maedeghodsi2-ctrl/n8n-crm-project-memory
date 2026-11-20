$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "Sandbox.Common.ps1")
Assert-Phase1SandboxRunning
Assert-Phase1MigrationChecksums

$ledgerExists = Get-Phase1SandboxQuery -Sql "SELECT CASE WHEN to_regclass('crm_control.schema_migrations') IS NULL THEN 'no-ledger' ELSE 'ledger' END"
if ($ledgerExists -eq "no-ledger") {
    $schemaCount = Get-Phase1SandboxQuery -Sql "SELECT count(*) FROM pg_namespace WHERE nspname IN ('crm_control','crm_identity','crm_runtime')"
    if ($schemaCount -eq "0") {
        Write-Host "No Phase 1 migration objects are present; nothing to roll back."
        exit 0
    }
    throw "Schemas exist without a migration ledger. Stop and inspect this disposable sandbox manually."
}

$confirmation = Read-Host "Type ROLLBACK PHASE1 SANDBOX to drop only Phase 1 schemas in this disposable database"
if ($confirmation -cne "ROLLBACK PHASE1 SANDBOX") {
    Write-Host "No rollback was run."
    exit 0
}

$rollbackMap = @(
    @{ Id = "008_phase1_config_evidence_reverification"; File = "database/migrations/008_phase1_config_evidence_reverification.rollback.sql" },
    @{ Id = "007_phase1_business_config_guarded_evidence_and_pinning"; File = "database/migrations/007_phase1_business_config_guarded_evidence_and_pinning.rollback.sql" },
    @{ Id = "006_phase1_business_config_revision_engine"; File = "database/migrations/006_phase1_business_config_revision_engine.rollback.sql" },
    @{ Id = "005_phase1_retention_policy_and_purge"; File = "database/migrations/005_phase1_retention_policy_and_purge.rollback.sql" },
    @{ Id = "004a_business_registry"; File = "database/migrations/004a_business_registry.rollback.sql" },
    @{ Id = "004_phase1_identity_lifecycle"; File = "database/migrations/004_phase1_identity_lifecycle.rollback.sql" },
    @{ Id = "003_phase1_provider_update_ordering"; File = "database/migrations/003_phase1_provider_update_ordering.rollback.sql" },
    @{ Id = "002_phase1_atomic_runtime_functions"; File = "database/migrations/002_phase1_atomic_runtime_functions.rollback.sql" },
    @{ Id = "001_phase1_canonical_runtime_schema"; File = "database/migrations/001_phase1_canonical_runtime_schema.rollback.sql" }
)
foreach ($entry in $rollbackMap) {
    $installedChecksum = Get-Phase1SandboxQuery -Sql "SELECT coalesce((SELECT checksum_sha256 FROM crm_control.schema_migrations WHERE migration_id = '$($entry.Id)'), '')"
    if ($installedChecksum -ne "" -and $installedChecksum -ne $script:Phase1ExpectedChecksums[$entry.Id]) {
        throw "Refusing rollback: installed checksum for $($entry.Id) does not match the frozen migration file. Actual=$installedChecksum"
    }
    if ($installedChecksum -eq $script:Phase1ExpectedChecksums[$entry.Id]) {
        Write-Host "Running $($entry.File)"
        Invoke-Phase1SandboxFile -RepositoryPath $entry.File
    }
}

$remaining = Get-Phase1SandboxQuery -Sql "SELECT count(*) FROM pg_namespace WHERE nspname IN ('crm_control','crm_identity','crm_runtime')"
if ($remaining -ne "0") {
    throw "Rollback verification failed: found $remaining Phase 1 schemas."
}
Write-Host "Rollback verified: all nine Phase 1 migrations were unwound and Phase 1 schemas are absent."
Write-Host "Sandbox roles still exist only inside this disposable container; Stop-Phase1Sandbox.ps1 removes the container."
