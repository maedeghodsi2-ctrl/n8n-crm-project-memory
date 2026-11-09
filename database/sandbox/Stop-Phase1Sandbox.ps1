$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "Sandbox.Common.ps1")

$confirmation = Read-Host "Type DELETE DISPOSABLE PHASE1 SANDBOX to remove its container and tmpfs data"
if ($confirmation -cne "DELETE DISPOSABLE PHASE1 SANDBOX") {
    Write-Host "Sandbox was not removed."
    exit 0
}

Invoke-Phase1Compose -Arguments @("down", "--remove-orphans")
Write-Host "The isolated container and its tmpfs database have been removed. No named data volume was created."
