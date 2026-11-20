$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "Sandbox.Common.ps1")
Assert-Phase1MigrationsInstalled

$files = @(
    "database/tests/m005_retention_scope_smoke.sql"
)
foreach ($file in $files) {
    Write-Host "Running rollback-only fixture: $file"
    Invoke-Phase1SandboxFile -RepositoryPath $file
}

$syntheticRows = Get-Phase1SandboxQuery -Sql "SELECT count(*) FROM crm_control.channel_accounts WHERE business_id LIKE 'SYNTHETIC_%'"
if ($syntheticRows -ne "0") {
    throw "Smoke cleanup assertion failed: found $syntheticRows synthetic channel-account rows."
}
Write-Host "M005 rollback-only retention/bootstrap/purge fixture completed; synthetic tenant cleanup is clear."
