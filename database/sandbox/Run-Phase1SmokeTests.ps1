$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "Sandbox.Common.ps1")
Assert-Phase1MigrationsInstalled

$files = @(
    "database/tests/002_phase1_atomic_runtime_api_smoke.sql",
    "database/tests/003_phase1_provider_update_ordering_smoke.sql",
    "database/tests/004_phase1_identity_lifecycle_smoke.sql",
    "database/tests/004a_business_registry_smoke.sql",
    "database/tests/005_phase1_retention_policy_lifecycle_smoke.sql",
    "database/tests/005_phase1_retention_purge_class_matrix_smoke.sql",
    "database/tests/006_phase1_business_config_revision_engine_smoke.sql"
)
foreach ($file in $files) {
    Write-Host "Running rollback-only fixture: $file"
    Invoke-Phase1SandboxFile -RepositoryPath $file
}

$syntheticRows = Get-Phase1SandboxQuery -Sql "SELECT count(*) FROM crm_control.channel_accounts WHERE business_id LIKE 'SYNTHETIC_%'"
if ($syntheticRows -ne "0") {
    throw "Smoke cleanup assertion failed: found $syntheticRows synthetic channel-account rows."
}
Write-Host "All rollback-only smoke fixtures completed and synthetic channel-account cleanup is clear."
