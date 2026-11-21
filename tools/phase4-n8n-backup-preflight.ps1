[CmdletBinding()]
param(
    [string]$ContainerName = "n8n_core",
    [string]$BackupRoot = "D:\n8n_backups\n8n_20261101_214814",
    [string]$ComposeFile = "D:\automation_project\docker-compose.yml"
)

# Read-only Phase 4 n8n recovery preflight.
# This script never prints or copies N8N_ENCRYPTION_KEY or config.encryptionKey.
# It does not stop/restart containers, mount volumes, create files, or change settings.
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

$rawInspect = & $docker.Source inspect $ContainerName 2>$null
if ($LASTEXITCODE -ne 0 -or -not $rawInspect) {
    [pscustomobject]@{
        Check = "n8n container"
        Status = "NOT_FOUND_OR_DOCKER_UNAVAILABLE"
        Container = $ContainerName
        Note = "No container changes were made."
    }
    return
}

$container = @($rawInspect | ConvertFrom-Json)[0]
$mount = @($container.Mounts | Where-Object { $_.Destination -eq "/home/node/.n8n" } | Select-Object -First 1)
$mount = if ($mount.Count -gt 0) { $mount[0] } else { $null }

$envKeyPresent = $false
$envPrefix = "N8N_ENCRYPTION_KEY="
foreach ($entry in @($container.Config.Env)) {
    if ($entry.StartsWith($envPrefix, [System.StringComparison]::Ordinal)) {
        # Inspect only whether a non-empty value follows the name; never output it.
        if ($entry.Length -gt $envPrefix.Length) { $envKeyPresent = $true }
    }
}

$versionOutput = & $docker.Source exec $ContainerName n8n --version 2>$null
$version = if ($LASTEXITCODE -eq 0) { (@($versionOutput)[0]).ToString().Trim() } else { "UNAVAILABLE" }

$nodeCheck = "try { const fs=require('fs'); const c=JSON.parse(fs.readFileSync('/home/node/.n8n/config','utf8')); console.log(c && typeof c.encryptionKey==='string' && c.encryptionKey.length>0 ? 'CONFIG_KEY_PRESENT' : 'CONFIG_KEY_MISSING'); } catch(e) { console.log('CONFIG_UNAVAILABLE'); }"
$configKeyState = & $docker.Source exec $ContainerName node -e $nodeCheck 2>$null
$configKeyState = if ($LASTEXITCODE -eq 0 -and $configKeyState) { (@($configKeyState)[0]).ToString().Trim() } else { "CHECK_UNAVAILABLE" }

$keySource = if ($envKeyPresent) {
    "CONTAINER_ENVIRONMENT_VARIABLE_PRESENT (host-side source not determined)"
}
elseif ($configKeyState -eq "CONFIG_KEY_PRESENT") {
    "CONTAINER_CONFIG_FILE_PRESENT"
}
else {
    "UNDETERMINED"
}

$backupExists = Test-Path -LiteralPath $BackupRoot -PathType Container
$fileCount = 0
$totalBytes = 0
$possibleSnapshots = @()
$archiveCount = 0

if ($backupExists) {
    $files = @(Get-ChildItem -LiteralPath $BackupRoot -File -Recurse -ErrorAction SilentlyContinue)
    $fileCount = $files.Count
    if ($fileCount -gt 0) {
        $totalBytes = [int64](($files | Measure-Object -Property Length -Sum).Sum)
    }

    # Raw directory snapshot: config and database.sqlite must be siblings.
    $configFiles = @($files | Where-Object { $_.Name -eq "config" })
    foreach ($configFile in $configFiles) {
        $databasePath = Join-Path $configFile.DirectoryName "database.sqlite"
        if (Test-Path -LiteralPath $databasePath -PathType Leaf) {
            $possibleSnapshots += "DIRECTORY_PAIR:" + $configFile.DirectoryName
        }
    }

    # Archive snapshot: both config and database.sqlite must be listed in the same archive.
    $archives = @($files | Where-Object {
        $_.Extension.ToLowerInvariant() -in @(".tar", ".tgz", ".gz", ".zip")
    })
    $archiveCount = $archives.Count

    foreach ($archive in $archives) {
        $entries = @(Get-ArchiveEntryList -Archive $archive)
        if ($entries.Count -eq 0) { continue }

        $hasConfig = [bool]($entries | Where-Object { $_ -match "(^|/)config$" } | Select-Object -First 1)
        $hasDatabase = [bool]($entries | Where-Object { $_ -match "(^|/)database\.sqlite$" } | Select-Object -First 1)

        if ($hasConfig -and $hasDatabase) {
            $possibleSnapshots += "ARCHIVE_PAIR:" + $archive.Name
        }
    }
}

$possibleFullSnapshot = $possibleSnapshots.Count -gt 0
$composeExists = Test-Path -LiteralPath $ComposeFile -PathType Leaf

[pscustomobject]@{
    RunMode = "READ_ONLY"
    SecretsPrintedOrCopied = $false
    ContainerName = $ContainerName
    ContainerStatus = $container.State.Status
    N8nVersion = $version
    UserFolderMountType = if ($mount) { $mount.Type } else { "NOT_MOUNTED_AT_EXPECTED_PATH" }
    UserFolderVolumeName = if ($mount -and $mount.Name) { $mount.Name } else { "UNAVAILABLE" }
    UserFolderMountDestination = if ($mount) { $mount.Destination } else { "UNAVAILABLE" }
    CustomEncryptionKeyEnvironmentVariablePresent = $envKeyPresent
    ConfigFileEncryptionKeyStatus = $configKeyState
    KeySourceIndicator = $keySource
    BackupDirectory = $BackupRoot
    BackupDirectoryExists = $backupExists
    BackupFileCount = $fileCount
    BackupTotalBytes = $totalBytes
    ArchiveCount = $archiveCount
    PossibleFullN8nSnapshotFound = $possibleFullSnapshot
    PossibleSnapshotCandidates = @($possibleSnapshots)
    ComposeFile = $ComposeFile
    ComposeFileExists = $composeExists
    BackupConsistency = "NOT_PROVABLE_FROM_THIS_READ_ONLY_INVENTORY"
    IsolatedRestoreDrill = "NOT_PERFORMED"
    ExistingCredentialDecryptionTest = "NOT_PERFORMED"
    RequiredNextStep = "Review this metadata, then perform a planned consistent SQLite backup and isolated restore; do not create Crypto credentials before that passes."
}
