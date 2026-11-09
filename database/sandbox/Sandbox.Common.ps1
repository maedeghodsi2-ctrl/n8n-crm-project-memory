$script:Phase1Project = "phase1-pg17-sandbox"
$script:Phase1Compose = Join-Path $PSScriptRoot "compose.yaml"

function Invoke-Phase1Compose {
    param([Parameter(Mandatory = $true)][string[]]$Arguments)

    & docker compose -p $script:Phase1Project -f $script:Phase1Compose @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "docker compose failed (exit code $LASTEXITCODE)."
    }
}

function Get-Phase1SandboxQuery {
    param([Parameter(Mandatory = $true)][string]$Sql)

    $result = & docker compose -p $script:Phase1Project -f $script:Phase1Compose exec -T db psql -X -U postgres -d phase1_sandbox -A -t -F "|" -v ON_ERROR_STOP=1 -c $Sql
    if ($LASTEXITCODE -ne 0) {
        throw "Sandbox SQL query failed (exit code $LASTEXITCODE)."
    }
    return (($result | Out-String).Trim())
}

function Invoke-Phase1SandboxFile {
    param([Parameter(Mandatory = $true)][string]$RepositoryPath)

    $containerPath = "/workspace/$($RepositoryPath -replace '\\','/')"
    & docker compose -p $script:Phase1Project -f $script:Phase1Compose exec -T db psql -X -U postgres -d phase1_sandbox -v ON_ERROR_STOP=1 -f $containerPath
    if ($LASTEXITCODE -ne 0) {
        throw "psql failed while running $RepositoryPath (exit code $LASTEXITCODE)."
    }
}

function Assert-Phase1SandboxRunning {
    $status = Get-Phase1SandboxQuery -Sql "SELECT current_database() || '|' || split_part(current_setting('server_version'), '.', 1)"
    if ($status -ne "phase1_sandbox|17") {
        throw "Refusing to continue: expected phase1_sandbox on PostgreSQL 17; received '$status'."
    }
}

function Assert-Phase1MigrationsInstalled {
    Assert-Phase1SandboxRunning
    $count = Get-Phase1SandboxQuery -Sql "SELECT count(*) FROM crm_control.schema_migrations WHERE migration_id IN ('001_phase1_canonical_runtime_schema','002_phase1_atomic_runtime_functions','003_phase1_provider_update_ordering')"
    if ($count -ne "3") {
        throw "Expected all three Phase 1 migrations in the disposable sandbox; found '$count'."
    }
}
