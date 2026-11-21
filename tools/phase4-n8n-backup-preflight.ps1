[CmdletBinding()]
param(
    [string]$ContainerName = "n8n_core",
    [string]$BackupRoot = "D:\n8n_backups\n8n_20261101_214814",
    [string]$ComposeFile = "D:\automation_project\docker-compose.yml"
)

# Read-only Phase 4 n8n recovery preflight.
# Secret values are inspected only inside the container for presence checks; they are never emitted, exported, or copied to host output.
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

$inspectFormat = '{{.State.Status}}|{{range .Mounts}}{{if eq .Destination "/home/node/.n8n"}}{{.Type}}|{{.Name}}|{{.Destination}}{{end}}{{end}}'
$inspectOutput = & $docker.Source inspect --format $inspectFormat $ContainerName 2>$null
if ($LASTEXITCODE -ne 0 -or -not $inspectOutput) {
    [pscustomobject]@{
        Check = "n8n container"
        Status = "NOT_FOUND_OR_DOCKER_UNAVAILABLE"
        Container = $ContainerName
        Note = "No container changes were made."
    }
    return
}

$inspectParts = $inspectOutput.ToString().Trim() -split '\|', 4
$containerStatus = $inspectParts[0]
$mountType = if ($inspectParts.Count -ge 2 -and $inspectParts[1]) { $inspectParts[1] } else { "NOT_MOUNTED_AT_EXPECTED_PATH" }
$mountName = if ($inspectParts.Count -ge 3 -and $inspectParts[2]) { $inspectParts[2] } else { "UNAVAILABLE" }
$mountDestination = if ($inspectParts.Count -ge 4 -and $inspectParts[3]) { $inspectParts[3] } else { "UNAVAILABLE" }

# Evaluate the environment variable only inside the container and return a boolean token.
# Only a fixed presence token is returned to PowerShell; the secret value is never returned.
$envCheck = 'if [ -n "${N8N_ENCRYPTION_KEY:-}" ]; then printf "ENV_KEY_PRESENT"; else printf "ENV_KEY_ABSENT"; fi'
$envCheckOutput = & $docker.Source exec $ContainerName sh -lc $envCheck 2>$null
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
    PossibleFullN8nSnapshotFound = $possibleFullSnapshot
    PossibleSnapshotCandidates = @($possibleSnapshots)
    ComposeFile = $ComposeFile
    ComposeFileExists = $composeExists
    BackupConsistency = "NOT_PROVABLE_FROM_THIS_READ_ONLY_INVENTORY"
    IsolatedRestoreDrill = "NOT_PERFORMED"
    ExistingCredentialDecryptionTest = "NOT_PERFORMED"
    RequiredNextStep = "Review this metadata, then perform a planned consistent SQLite backup and isolated restore; do not create Crypto credentials before that passes."
}
