[CmdletBinding()]
param(
    [string]$ContainerName = "n8n_core",
    [string]$BackupRoot = "D:\n8n_backups",
    [string]$ComposeFile = "D:\automation_project\docker-compose.yml"
)

# Read-only Phase 4 n8n backup inventory preflight.
# Entry-name checks are not proof of a complete volume backup, SQLite consistency, key recovery, or restore readiness.
# Secret values are inspected only inside the container for presence checks; they are never emitted, exported, or copied to host output.
# It does not stop/restart containers, mount volumes, create files, extract archives, or change settings.
$ErrorActionPreference = "Stop"

function Get-ArchiveEntryList {
    param([System.IO.FileInfo]$Archive)

    $extension = $Archive.Extension.ToLowerInvariant()

    if ($extension -eq ".zip") {
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        $zip = [System.IO.Compression.ZipFile]::OpenRead($Archive.FullName)
        try {
            return @($zip.Entries | ForEach-Object { $_.FullName })
        }
        finally {
            $zip.Dispose()
        }
    }

    if ($extension -in @(".tar", ".tgz", ".gz")) {
        $tar = Get-Command "tar.exe" -ErrorAction SilentlyContinue
        if (-not $tar) { return @() }
        $entries = & $tar.Source -tf $Archive.FullName 2>$null
        if ($LASTEXITCODE -eq 0) { return @($entries) }
    }

    return @()
}

$docker = Get-Command "docker" -ErrorAction SilentlyContinue
if (-not $docker) {
    [pscustomobject]@{
        Check = "Docker CLI"
        Status = "NOT_AVAILABLE"
        Note = "Docker command was not found; no changes were made."
    }
    return
}

# Keep Docker inspection templates free of nested quoted string literals.
# This avoids Windows PowerShell native-argument quote loss and does not read Config.Env.
$statusFormat = '{{.State.Status}}'
$containerStatusOutput = & $docker.Source inspect --format $statusFormat $ContainerName 2>$null
if ($LASTEXITCODE -ne 0 -or -not $containerStatusOutput) {
    [pscustomobject]@{
        Check = "n8n container"
        Status = "NOT_FOUND_OR_DOCKER_UNAVAILABLE"
        Container = $ContainerName
        Note = "No container changes were made."
    }
    return
}
$containerStatus = (@($containerStatusOutput)[0]).ToString().Trim()

$mountFormat = '{{range .Mounts}}{{.Type}}|{{.Name}}|{{.Destination}}{{println}}{{end}}'
$mountOutput = & $docker.Source inspect --format $mountFormat $ContainerName 2>$null
if ($LASTEXITCODE -ne 0) { $mountOutput = @() }
$mountLine = @($mountOutput | Where-Object { $_.ToString().Trim() -match '\|/home/node/\.n8n$' } | Select-Object -First 1)
if ($mountLine.Count -gt 0) {
    $mountParts = $mountLine[0].ToString().Trim() -split '\|', 3
} else {
    $mountParts = @()
}
$mountType = if ($mountParts.Count -ge 1 -and $mountParts[0]) { $mountParts[0] } else { "NOT_MOUNTED_AT_EXPECTED_PATH" }
$mountName = if ($mountParts.Count -ge 2 -and $mountParts[1]) { $mountParts[1] } else { "UNAVAILABLE" }
$mountDestination = if ($mountParts.Count -ge 3 -and $mountParts[2]) { $mountParts[2] } else { "UNAVAILABLE" }

# Inspect the environment variable through Node and return only a fixed boolean token.
# The secret value itself is never returned to PowerShell.
$envCheck = "console.log(process.env.N8N_ENCRYPTION_KEY ? 'ENV_KEY_PRESENT' : 'ENV_KEY_ABSENT')"
$envCheckOutput = & $docker.Source exec $ContainerName node -e $envCheck 2>$null
$envKeyPresent = ($LASTEXITCODE -eq 0 -and $envCheckOutput -eq "ENV_KEY_PRESENT")

$versionOutput = & $docker.Source exec $ContainerName n8n --version 2>$null
$version = if ($LASTEXITCODE -eq 0) { (@($versionOutput)[0]).ToString().Trim() } else { "UNAVAILABLE" }

$nodeCheck = "try { const fs=require('fs'); const c=JSON.parse(fs.readFileSync('/home/node/.n8n/config','utf8')); console.log(c && typeof c.encryptionKey==='string' && c.encryptionKey.length>0 ? 'CONFIG_KEY_PRESENT' : 'CONFIG_KEY_MISSING'); } catch(e) { console.log('CONFIG_UNAVAILABLE'); }"
$configKeyStateOutput = & $docker.Source exec $ContainerName node -e $nodeCheck 2>$null
$configKeyState = if ($LASTEXITCODE -eq 0 -and $configKeyStateOutput) { (@($configKeyStateOutput)[0]).ToString().Trim() } else { "CHECK_UNAVAILABLE" }

$keySource = if ($envKeyPresent) {
    "CONTAINER_ENVIRONMENT_VARIABLE_PRESENT (host-side source not determined)"
}
elseif ($configKeyState -eq "CONFIG_KEY_PRESENT") {
    "CONTAINER_CONFIG_FILE_PRESENT"
}
else {
    "UNDETERMINED"
}

function Get-SnapshotEntryAudit {
    param(
        [string[]]$Entries,
        [string]$Candidate
    )

    $normalized = @($Entries | ForEach-Object {
        $entry = $_ -replace '\\', '/'
        $entry = $entry -replace '^\./', ''
        $entry.TrimStart('/')
    } | Where-Object { $_ })

    $results = @()
    $configEntries = @($normalized | Where-Object { $_ -match '(^|/)config$' })

    foreach ($configEntry in $configEntries) {
        $parent = if ($configEntry -match '^(.*)/config$') { $Matches[1] } else { "" }
        $prefix = if ($parent) { $parent.TrimEnd('/') + '/' } else { "" }
        $databaseEntry = $prefix + "database.sqlite"

        # Only count sibling pairs, not unrelated files elsewhere in one archive/tree.
        if ($normalized -notcontains $databaseEntry) { continue }

        $nodesRoot = $prefix + "nodes"
        $storageRoot = $prefix + "storage"
        $nodesPresent = [bool]($normalized | Where-Object {
            $_ -eq $nodesRoot -or $_.StartsWith($nodesRoot + "/")
        } | Select-Object -First 1)
        $storagePresent = [bool]($normalized | Where-Object {
            $_ -eq $storageRoot -or $_.StartsWith($storageRoot + "/")
        } | Select-Object -First 1)

        $nodesPrefix = $nodesRoot + "/"
        $llmlayerPresent = [bool]($normalized | Where-Object {
            $_.StartsWith($nodesPrefix) -and $_ -match '(^|/)n8n-nodes-llmlayer(/|$)'
        } | Select-Object -First 1)
        $qdrantPresent = [bool]($normalized | Where-Object {
            $_.StartsWith($nodesPrefix) -and $_ -match '(^|/)n8n-nodes-qdrant(/|$)'
        } | Select-Object -First 1)

        $walPresent = $normalized -contains ($prefix + "database.sqlite-wal")
        $shmPresent = $normalized -contains ($prefix + "database.sqlite-shm")
        $missing = @()
        if (-not $nodesPresent) { $missing += "nodes/" }
        if (-not $storagePresent) { $missing += "storage/" }
        if (-not $llmlayerPresent) { $missing += "n8n-nodes-llmlayer" }
        if (-not $qdrantPresent) { $missing += "n8n-nodes-qdrant" }

        $results += [pscustomobject]@{
            Candidate = $Candidate
            ConfigAndDatabaseSiblingPair = $true
            NodesRootPresent = $nodesPresent
            StorageRootPresent = $storagePresent
            LlmlayerCustomNodePresent = $llmlayerPresent
            QdrantCustomNodePresent = $qdrantPresent
            SqliteWalEntryPresent = $walPresent
            SqliteShmEntryPresent = $shmPresent
            MissingInventoryEntries = @($missing)
            EntryNameCoverage = if ($missing.Count -eq 0) { "EXPECTED_NAMES_PRESENT_ONLY" } else { "INCOMPLETE_EXPECTED_NAME_SET" }
            FullVolumeSnapshotProven = $false
            RestoreReady = $false
        }
    }

    return @($results)
}

$backupExists = Test-Path -LiteralPath $BackupRoot -PathType Container
$fileCount = 0
$totalBytes = 0
$corePairCandidates = @()
$entryAudits = @()
$archiveCount = 0

if ($backupExists) {
    $files = @(Get-ChildItem -LiteralPath $BackupRoot -File -Recurse -ErrorAction SilentlyContinue)
    $fileCount = $files.Count
    if ($fileCount -gt 0) {
        $totalBytes = [int64](($files | Measure-Object -Property Length -Sum).Sum)
    }

    # Directory candidates: audit paths relative to each config file's directory.
    $configFiles = @($files | Where-Object { $_.Name -eq "config" })
    foreach ($configFile in $configFiles) {
        $candidateRoot = $configFile.DirectoryName
        $allItems = @(Get-ChildItem -LiteralPath $candidateRoot -Force -Recurse -ErrorAction SilentlyContinue)
        $relativeEntries = @($allItems | ForEach-Object {
            $_.FullName.Substring($candidateRoot.Length).TrimStart([char[]]@('\', '/')) -replace '\\', '/'
        })
        $relativeEntries += @("config")
        $audit = @(Get-SnapshotEntryAudit -Entries $relativeEntries -Candidate ("DIRECTORY:" + $candidateRoot))
        foreach ($item in $audit) {
            $entryAudits += $item
            $corePairCandidates += $item.Candidate
        }
    }

    # Archive candidates: list names only; never extract or modify archive contents.
    $archives = @($files | Where-Object {
        $_.Extension.ToLowerInvariant() -in @(".tar", ".tgz", ".gz", ".zip")
    })
    $archiveCount = $archives.Count

    foreach ($archive in $archives) {
        $entries = @(Get-ArchiveEntryList -Archive $archive)
        if ($entries.Count -eq 0) { continue }
        $audit = @(Get-SnapshotEntryAudit -Entries $entries -Candidate ("ARCHIVE:" + $archive.Name))
        foreach ($item in $audit) {
            $entryAudits += $item
            $corePairCandidates += $item.Candidate
        }
    }
}

$composeExists = Test-Path -LiteralPath $ComposeFile -PathType Leaf

[pscustomobject]@{
    RunMode = "READ_ONLY"
    SecretsPrintedOrCopied = $false
    ContainerName = $ContainerName
    ContainerStatus = $containerStatus
    N8nVersion = $version
    UserFolderMountType = $mountType
    UserFolderVolumeName = $mountName
    UserFolderMountDestination = $mountDestination
    CustomEncryptionKeyEnvironmentVariablePresent = $envKeyPresent
    ConfigFileEncryptionKeyStatus = $configKeyState
    KeySourceIndicator = $keySource
    BackupDirectory = $BackupRoot
    BackupDirectoryExists = $backupExists
    BackupFileCount = $fileCount
    BackupTotalBytes = $totalBytes
    ArchiveCount = $archiveCount
    CoreConfigAndDatabasePairCandidateCount = $corePairCandidates.Count
    CorePairCandidates = @($corePairCandidates)
    SnapshotEntryAudits = @($entryAudits)
    FullVolumeSnapshotProven = $false
    RestoreReady = $false
    ComposeFile = $ComposeFile
    ComposeFileExists = $composeExists
    BackupConsistency = "NOT_PROVABLE_FROM_THIS_READ_ONLY_INVENTORY"
    EncryptionKeyRecovery = "NOT_PROVEN_BY_PRESENCE_CHECK"
    SQLiteWalConsistency = "NOT_PROVEN_BY_ENTRY_NAME"
    IsolatedRestoreDrill = "NOT_PERFORMED"
    ExistingCredentialDecryptionTest = "NOT_PERFORMED"
    RequiredNextStep = "Treat every candidate as inventory evidence only. Plan a transactionally consistent full-volume snapshot preserving config, SQLite/WAL state, custom nodes and storage, then prove isolated restore and credential decryption before declaring recovery-ready."
}
