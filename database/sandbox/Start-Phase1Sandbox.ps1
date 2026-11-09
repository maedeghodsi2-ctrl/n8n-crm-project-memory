$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "Sandbox.Common.ps1")

$existing = & docker compose -p $script:Phase1Project -f $script:Phase1Compose ps --status running -q db
if ($LASTEXITCODE -ne 0) {
    throw "Could not inspect the sandbox container. Is Docker Desktop running?"
}

if (-not [string]::IsNullOrWhiteSpace(($existing | Out-String).Trim())) {
    Write-Host "The isolated Phase 1 sandbox is already running; not recreating it."
} else {
    $securePassword = Read-Host "Choose a temporary password for the local sandbox postgres user" -AsSecureString
    $pointer = [IntPtr]::Zero
    try {
        $pointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($securePassword)
        $env:POSTGRES_PASSWORD = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($pointer)
        Invoke-Phase1Compose -Arguments @("up", "-d")
    }
    finally {
        Remove-Item Env:POSTGRES_PASSWORD -ErrorAction SilentlyContinue
        if ($pointer -ne [IntPtr]::Zero) {
            [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($pointer)
        }
        if ($null -ne $securePassword) {
            $securePassword.Dispose()
        }
    }
}

$ready = $false
for ($attempt = 1; $attempt -le 30; $attempt++) {
    & docker compose -p $script:Phase1Project -f $script:Phase1Compose exec -T db pg_isready -U postgres -d phase1_sandbox *> $null
    if ($LASTEXITCODE -eq 0) {
        $ready = $true
        break
    }
    Start-Sleep -Seconds 2
}
if (-not $ready) {
    throw "PostgreSQL sandbox did not become ready. Inspect Docker Compose logs for service db."
}

Assert-Phase1SandboxRunning
Write-Host "Ready: PostgreSQL 17 sandbox at 127.0.0.1:55432, database phase1_sandbox."
Write-Host "This container has its own tmpfs data directory and is not connected to crm_state or the n8n network."
