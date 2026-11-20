$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "Sandbox.Common.ps1")
Assert-Phase1MigrationChecksums
Write-Host "All six migration files match their frozen normalized SHA-256 values."
