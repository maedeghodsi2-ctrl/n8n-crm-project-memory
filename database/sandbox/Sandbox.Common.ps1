$script:Phase1Project = "phase1-pg17-sandbox"
$script:Phase1Compose = Join-Path $PSScriptRoot "compose.yaml"
$script:Phase1ExpectedChecksums = @{
    "001_phase1_canonical_runtime_schema" = "612c6dd617aca0fc2f63825557e2b49854d0cd50eccffa688c23611f51fdf941"
    "002_phase1_atomic_runtime_functions" = "f037aaeb75b667ce7956e7a903512f59af529ce7d270991b47ad97ef7307e350"
    "003_phase1_provider_update_ordering" = "2f1274866f61b02a90362bf83fe3a21d9300f832b130887e76b9208f0c8b0295"
    "004_phase1_identity_lifecycle" = "db7d87d53c93724dc2314b9c6bb29c8d45ef9d7af5ff4236ebb43573c5be37d7"
    "004a_business_registry" = "01195a1ec9aa86274a4cfbb9d6dc583699f3398c3a5e7a9b31af00e5834a6b8a"
    "005_phase1_retention_policy_and_purge" = "606720a46107644d3cb83bed92d8848993452e0a7ecc6c3e826b6b6ccf1e6d0a"
    "006_phase1_business_config_revision_engine" = "ac1dd77f9191b765158083cbae03c2c5e14daffcf3a862c8f849ae861daeaf72"
    "007_phase1_business_config_guarded_evidence_and_pinning" = "064e1fbede9d3ddb69ef82e0c8373ce11966b1a03823f8420b070fd0045dca43"
    "008_phase1_config_evidence_reverification" = "e2291d2de3387d489a776c78d9a0e01eb2cc06f2e4c7047179cf1d949cef2fee"
}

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
    # Normalize native-command output to LF so multi-row ledger comparisons behave identically on Windows PowerShell and PowerShell 7.
    $outputText = ($result | Out-String).Replace("`r`n", "`n").Replace("`r", "`n")
    return $outputText.Trim()
}

function Invoke-Phase1SandboxFile {
    param([Parameter(Mandatory = $true)][string]$RepositoryPath)

    $containerPath = "/workspace/$($RepositoryPath -replace '\\','/')"
    & docker compose -p $script:Phase1Project -f $script:Phase1Compose exec -T db psql -X -U postgres -d phase1_sandbox -v ON_ERROR_STOP=1 -f $containerPath
    if ($LASTEXITCODE -ne 0) {
        throw "psql failed while running $RepositoryPath (exit code $LASTEXITCODE)."
    }
}

function Get-Phase1NormalizedMigrationChecksum {
    param(
        [Parameter(Mandatory = $true)][string]$MigrationId,
        [Parameter(Mandatory = $true)][string]$RepositoryPath
    )

    $repositoryRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
    $filePath = Join-Path $repositoryRoot $RepositoryPath
    if (-not (Test-Path -LiteralPath $filePath -PathType Leaf)) {
        throw "Migration source file not found: $filePath"
    }

    # Normalize Windows checkout line endings to the canonical LF bytes used by GitHub.
    $content = [System.IO.File]::ReadAllText($filePath)
    $content = $content.Replace("`r`n", "`n").Replace("`r", "`n")
    $escapedId = [regex]::Escape($MigrationId)
    $pattern = "(?s)INSERT\s+INTO\s+crm_control\.schema_migrations\s*\(migration_id,\s*description,\s*checksum_sha256\)\s*VALUES\s*\(\s*'$escapedId'\s*,\s*'[^']*'\s*,\s*'(?<digest>[0-9a-f]{64})'\s*\)"
    $regexMatches = [regex]::Matches($content, $pattern)
    if ($regexMatches.Count -ne 1) {
        throw "Expected exactly one schema_migrations checksum record for $MigrationId; found $($regexMatches.Count)."
    }

    $digestGroup = $regexMatches[0].Groups['digest']
    $embedded = $digestGroup.Value
    $normalized = $content.Substring(0, $digestGroup.Index) + ('0' * 64) + $content.Substring($digestGroup.Index + $digestGroup.Length)
    $encoding = [System.Text.UTF8Encoding]::new($false)
    $algorithm = [System.Security.Cryptography.SHA256]::Create()
    try {
        $actual = [BitConverter]::ToString($algorithm.ComputeHash($encoding.GetBytes($normalized))).Replace('-', '').ToLowerInvariant()
    }
    finally {
        $algorithm.Dispose()
    }

    if ($embedded -ne $actual) {
        throw "Embedded checksum mismatch in $RepositoryPath. Embedded=$embedded; recomputed=$actual."
    }
    return $actual
}

function Assert-Phase1MigrationChecksums {
    $paths = @{
        "001_phase1_canonical_runtime_schema" = "database/migrations/001_phase1_canonical_runtime_schema.sql"
        "002_phase1_atomic_runtime_functions" = "database/migrations/002_phase1_atomic_runtime_functions.sql"
        "003_phase1_provider_update_ordering" = "database/migrations/003_phase1_provider_update_ordering.sql"
        "004_phase1_identity_lifecycle" = "database/migrations/004_phase1_identity_lifecycle.sql"
        "004a_business_registry" = "database/migrations/004a_business_registry.sql"
        "005_phase1_retention_policy_and_purge" = "database/migrations/005_phase1_retention_policy_and_purge.sql"
        "006_phase1_business_config_revision_engine" = "database/migrations/006_phase1_business_config_revision_engine.sql"
        "007_phase1_business_config_guarded_evidence_and_pinning" = "database/migrations/007_phase1_business_config_guarded_evidence_and_pinning.sql"
        "008_phase1_config_evidence_reverification" = "database/migrations/008_phase1_config_evidence_reverification.sql"
    }
    foreach ($migrationId in @(
        "001_phase1_canonical_runtime_schema",
        "002_phase1_atomic_runtime_functions",
        "003_phase1_provider_update_ordering",
        "004_phase1_identity_lifecycle",
        "004a_business_registry",
        "005_phase1_retention_policy_and_purge",
        "006_phase1_business_config_revision_engine",
        "007_phase1_business_config_guarded_evidence_and_pinning",
        "008_phase1_config_evidence_reverification"
    )) {
        $actual = Get-Phase1NormalizedMigrationChecksum -MigrationId $migrationId -RepositoryPath $paths[$migrationId]
        if ($actual -ne $script:Phase1ExpectedChecksums[$migrationId]) {
            throw "Migration $migrationId does not match the approved rehearsal checksum. Expected=$($script:Phase1ExpectedChecksums[$migrationId]); actual=$actual."
        }
        Write-Host "Checksum verified: $migrationId"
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
    Assert-Phase1MigrationChecksums
    $actual = Get-Phase1SandboxQuery -Sql "SELECT migration_id || '|' || checksum_sha256 FROM crm_control.schema_migrations WHERE migration_id IN ('001_phase1_canonical_runtime_schema','002_phase1_atomic_runtime_functions','003_phase1_provider_update_ordering','004_phase1_identity_lifecycle','004a_business_registry','005_phase1_retention_policy_and_purge','006_phase1_business_config_revision_engine','007_phase1_business_config_guarded_evidence_and_pinning','008_phase1_config_evidence_reverification') ORDER BY migration_id"
    $expectedRows = @(
        '001_phase1_canonical_runtime_schema',
        '002_phase1_atomic_runtime_functions',
        '003_phase1_provider_update_ordering',
        '004_phase1_identity_lifecycle',
        '004a_business_registry',
        '005_phase1_retention_policy_and_purge',
        '006_phase1_business_config_revision_engine',
        '007_phase1_business_config_guarded_evidence_and_pinning',
        '008_phase1_config_evidence_reverification'
    )
    $expected = ($expectedRows | ForEach-Object { $_ + '|' + $script:Phase1ExpectedChecksums[$_] }) -join "`n"
    if ($actual -ne $expected) {
        throw "Installed migration ledger checksums do not match the approved files. Actual: $actual"
    }
}
