$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "Sandbox.Common.ps1")
Assert-Phase1MigrationChecksums
Write-Host "All eight migration files match their approved normalized SHA-256 values."
