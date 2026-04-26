param(
    [Parameter(Mandatory=$true)]
    [string]$NewVersion,

    [Parameter(Mandatory=$false)]
    [string]$ReleaseDate = (Get-Date -Format "yyyy-MM-dd"),

    [Parameter(Mandatory=$false)]
    [string[]]$ChangelogEntry,

    [Parameter(Mandatory=$false)]
    [switch]$DryRun,

    [Parameter(Mandatory=$false)]
    [string]$PackagePath = "."
)

# Bumps the SOP package version across all required files atomically.
# Prevents version mismatch between PACKAGE_MANIFEST.json, CHANGELOG.md, and PACKAGE_HASHES.json.
#
# Usage:
#   powershell -ExecutionPolicy Bypass -File bump-version.ps1 -NewVersion "0.21.0" -ReleaseDate "2026-04-27"
#   powershell -ExecutionPolicy Bypass -File bump-version.ps1 -NewVersion "0.21.0" -ReleaseDate "2026-04-27" -ChangelogEntry @("Added xyz","Fixed abc")

$ErrorActionPreference = "Stop"

# --- Resolve paths ---
if (-not [System.IO.Path]::IsPathRooted($PackagePath)) {
    $PackagePath = Join-Path (Split-Path $PSScriptRoot -Parent) $PackagePath
}
$PackagePath = [System.IO.Path]::GetFullPath($PackagePath)

$MANIFEST = Join-Path $PackagePath "PACKAGE_MANIFEST.json"
$CHANGELOG = Join-Path $PackagePath "CHANGELOG.md"
$HASH_SCRIPT = Join-Path $PSScriptRoot "update-package-hashes.ps1"

# --- Validate ---
if (-not (Test-Path $MANIFEST)) { Write-Error "PACKAGE_MANIFEST.json not found at: $MANIFEST"; exit 1 }
if (-not (Test-Path $CHANGELOG)) { Write-Error "CHANGELOG.md not found at: $CHANGELOG"; exit 1 }
if (-not (Test-Path $HASH_SCRIPT))  { Write-Error "update-package-hashes.ps1 not found at: $HASH_SCRIPT"; exit 1 }

# Validate version format (X.Y.Z)
if ($NewVersion -notmatch '^\d+\.\d+\.\d+$') {
    Write-Error "Version must be in X.Y.Z format. Got: $NewVersion"; exit 1
}

# Read current version
$manifestObj = Get-Content $MANIFEST -Raw | ConvertFrom-Json
$oldVersion = $manifestObj.version
Write-Host "Current version : $oldVersion"
Write-Host "New version     : $NewVersion"
Write-Host "Release date    : $ReleaseDate"
if ($DryRun) { Write-Host "[DRY-RUN] No files will be modified." }

# --- 1. Update PACKAGE_MANIFEST.json ---
Write-Host "`n[1/3] Updating PACKAGE_MANIFEST.json..."
$manifestText = Get-Content $MANIFEST -Raw
$newManifestText = $manifestText -replace '("version"\s*:\s*")[^"]+(")', "`$1$NewVersion`$2"
$newManifestText = $newManifestText -replace '("release_date"\s*:\s*")[^"]+(")', "`$1$ReleaseDate`$2"
if (-not $DryRun) {
    Set-Content $MANIFEST $newManifestText -NoNewline -Encoding UTF8
    Write-Host "  OK - version: $oldVersion -> $NewVersion"
} else {
    Write-Host "  [DRY-RUN] Would update version: $oldVersion -> $NewVersion"
}

# --- 2. Update CHANGELOG.md ---
Write-Host "`n[2/3] Updating CHANGELOG.md..."
$changelogText = Get-Content $CHANGELOG -Raw
$versionHeader = "## $ReleaseDate ($NewVersion)"

if ($changelogText -match [regex]::Escape($versionHeader)) {
    Write-Host "  SKIP - Version block already exists: $versionHeader"
} else {
    $newBlock = "## $ReleaseDate ($NewVersion)`n`n"
    if ($ChangelogEntry -and $ChangelogEntry.Count -gt 0) {
        foreach ($entry in $ChangelogEntry) {
            $newBlock += "- $entry`n"
        }
    } else {
        $newBlock += "- (fill in changelog entries here)`n"
    }
    $newBlock += "`n"
    # Escape $ in $newBlock so subsequent -replace treats them as literal $ (not capture group refs).
    # In PowerShell -replace replacement, $$ → literal $, so to output $$ we need $$$$.
    $safeBlock = $newBlock -replace '\$', '$$$$'
    $updatedChangelog = $changelogText -replace '(# Changelog\s*(\r?\n))', "`$1`$safeBlock"
    if (-not $DryRun) {
        Set-Content $CHANGELOG $updatedChangelog -NoNewline -Encoding UTF8
        Write-Host "  OK - inserted version block: $versionHeader"
    } else {
        Write-Host "  [DRY-RUN] Would insert version block: $versionHeader"
    }
}

# --- 3. Rehash all files ---
Write-Host "`n[3/3] Rehashing package files..."
if (-not $DryRun) {
    & $HASH_SCRIPT -PackagePath $PackagePath
    Write-Host "  OK - PACKAGE_HASHES.json updated."
} else {
    Write-Host "  [DRY-RUN] Would run: update-package-hashes.ps1"
}

# --- Summary ---
Write-Host "`n========================================"
if ($DryRun) {
    Write-Host "DRY-RUN COMPLETE - no files modified."
} else {
    Write-Host "VERSION BUMP COMPLETE: $oldVersion -> $NewVersion"
    Write-Host "Files modified:"
    Write-Host "  - PACKAGE_MANIFEST.json (version + release_date)"
    Write-Host "  - CHANGELOG.md (new version block inserted)"
    Write-Host "  - PACKAGE_HASHES.json (all files rehashed)"
}
Write-Host "========================================`n"
