param(
    [string]$PackagePath,
    [switch]$FailOnWarning,
    [switch]$RequireBash,
    [switch]$Json
)

$ErrorActionPreference = "Stop"
$Results = New-Object System.Collections.Generic.List[object]

function Add-Result {
    param(
        [Parameter(Mandatory=$true)][string]$Level,
        [Parameter(Mandatory=$true)][string]$Area,
        [Parameter(Mandatory=$true)][string]$Item,
        [Parameter(Mandatory=$true)][string]$Message,
        [string]$Path = "",
        [string]$Recommendation = ""
    )

    $Results.Add([pscustomobject]@{
        level = $Level
        area = $Area
        item = $Item
        message = $Message
        path = $Path
        recommendation = $Recommendation
    }) | Out-Null
}

function Test-PackagePath {
    param([Parameter(Mandatory=$true)][string]$RelativePath)
    return Test-Path -LiteralPath (Join-Path $PackageRoot $RelativePath)
}

function Get-PackageText {
    param([Parameter(Mandatory=$true)][string]$RelativePath)
    $Path = Join-Path $PackageRoot $RelativePath
    if (!(Test-Path -LiteralPath $Path)) {
        return ""
    }
    return [System.IO.File]::ReadAllText($Path)
}

if (!$PackagePath) {
    $PackagePath = Resolve-Path (Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) "..")
}

if (!(Test-Path -LiteralPath $PackagePath)) {
    Add-Result "error" "package" "path" "Package path does not exist." $PackagePath "Pass the correct -PackagePath."
    $PackageRoot = $PackagePath
} else {
    $PackageRoot = (Resolve-Path -LiteralPath $PackagePath).Path
    Add-Result "pass" "package" "path" "Package path exists." $PackageRoot
}

$ManifestPath = Join-Path $PackageRoot "PACKAGE_MANIFEST.json"
$Manifest = $null
if (Test-Path -LiteralPath $ManifestPath) {
    try {
        $Manifest = Get-Content -LiteralPath $ManifestPath -Raw | ConvertFrom-Json
        Add-Result "pass" "manifest" "json" "PACKAGE_MANIFEST.json is valid JSON." "PACKAGE_MANIFEST.json"
    } catch {
        Add-Result "error" "manifest" "json" "PACKAGE_MANIFEST.json is invalid JSON: $($_.Exception.Message)" "PACKAGE_MANIFEST.json" "Fix manifest JSON syntax."
    }
} else {
    Add-Result "error" "manifest" "exists" "PACKAGE_MANIFEST.json is missing." "PACKAGE_MANIFEST.json" "Restore the manifest from the latest package version."
}

if ($Manifest) {
    foreach ($Directory in @($Manifest.required_directories)) {
        if (Test-PackagePath $Directory) {
            Add-Result "pass" "directories" $Directory "Required directory exists." $Directory
        } else {
            Add-Result "error" "directories" $Directory "Required directory is missing." $Directory "Restore this directory before distributing the package."
        }
    }

    foreach ($File in @($Manifest.required_files)) {
        if (Test-PackagePath $File) {
            Add-Result "pass" "files" $File "Required file exists." $File
        } else {
            Add-Result "error" "files" $File "Required file is missing." $File "Restore this file before distributing the package."
        }
    }

    foreach ($VersionFile in @("VERSION.md", "VERSION.zh-CN.md")) {
        $VersionText = Get-PackageText $VersionFile
        if ($VersionText -match [regex]::Escape($Manifest.version)) {
            Add-Result "pass" "version" $VersionFile "$VersionFile contains manifest version $($Manifest.version)." $VersionFile
        } else {
            Add-Result "error" "version" $VersionFile "$VersionFile does not contain manifest version $($Manifest.version)." $VersionFile "Keep version docs and PACKAGE_MANIFEST.json in sync."
        }
    }
}

foreach ($JsonFile in @("PACKAGE_MANIFEST.json", "PACKAGE_HASHES.json", "templates/tasks.json", "specification/TASKS_TEMPLATE.json")) {
    if (Test-PackagePath $JsonFile) {
        try {
            Get-Content -LiteralPath (Join-Path $PackageRoot $JsonFile) -Raw | ConvertFrom-Json | Out-Null
            Add-Result "pass" "json" $JsonFile "JSON parses successfully." $JsonFile
        } catch {
            Add-Result "error" "json" $JsonFile "JSON parse failed: $($_.Exception.Message)" $JsonFile "Fix JSON syntax."
        }
    }
}

if ($Manifest -and (Test-PackagePath "PACKAGE_HASHES.json")) {
    try {
        $HashManifest = Get-Content -LiteralPath (Join-Path $PackageRoot "PACKAGE_HASHES.json") -Raw | ConvertFrom-Json
        if ($HashManifest.algorithm -ne "SHA256") {
            Add-Result "error" "hashes" "algorithm" "PACKAGE_HASHES.json must use SHA256." "PACKAGE_HASHES.json" "Regenerate hashes with update-package-hashes.ps1."
        } else {
            Add-Result "pass" "hashes" "algorithm" "PACKAGE_HASHES.json uses SHA256." "PACKAGE_HASHES.json"
        }

        if ($HashManifest.version -ne $Manifest.version) {
            Add-Result "error" "hashes" "version" "PACKAGE_HASHES.json version $($HashManifest.version) does not match manifest version $($Manifest.version)." "PACKAGE_HASHES.json" "Regenerate hashes after version updates."
        } else {
            Add-Result "pass" "hashes" "version" "PACKAGE_HASHES.json version matches manifest version." "PACKAGE_HASHES.json"
        }

        $ExcludedHashFiles = @($HashManifest.excluded_files)
        $HashEntries = $HashManifest.files.PSObject.Properties
        $HashMap = @{}
        foreach ($Entry in $HashEntries) {
            $HashMap[$Entry.Name] = "$($Entry.Value)".ToLowerInvariant()
        }

        foreach ($File in @($Manifest.required_files)) {
            if ($ExcludedHashFiles -contains $File) {
                continue
            }
            if (!$HashMap.ContainsKey($File)) {
                Add-Result "error" "hashes" $File "Required file is missing from PACKAGE_HASHES.json." $File "Regenerate hashes with update-package-hashes.ps1."
            }
        }

        foreach ($Entry in $HashEntries) {
            $File = $Entry.Name
            $ExpectedHash = "$($Entry.Value)".ToLowerInvariant()
            $Path = Join-Path $PackageRoot $File

            if (!(Test-Path -LiteralPath $Path)) {
                Add-Result "error" "hashes" $File "Hashed file is missing." $File "Restore the file or regenerate hashes after removing it from the manifest."
                continue
            }

            $ActualHash = (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant()
            if ($ActualHash -eq $ExpectedHash) {
                Add-Result "pass" "hashes" $File "SHA256 hash matches." $File
            } else {
                Add-Result "error" "hashes" $File "SHA256 hash mismatch." $File "Review the file change. If intentional, run update-package-hashes.ps1."
            }
        }
    } catch {
        Add-Result "error" "hashes" "validation" "Hash validation failed: $($_.Exception.Message)" "PACKAGE_HASHES.json" "Fix or regenerate PACKAGE_HASHES.json."
    }
}

foreach ($Script in @("scripts/init-agent-project.ps1", "scripts/init-agent-workspace.ps1", "scripts/test-workspace-readiness.ps1", "scripts/generate-takeover-pack.ps1", "scripts/refresh-takeover-pack.ps1", "scripts/test-takeover-pack-freshness.ps1", "scripts/test-takeover-readiness.ps1", "scripts/test-package-integrity.ps1", "scripts/update-package-hashes.ps1", "scripts/bump-version.ps1", "scripts/test-bilingual-sync.ps1", "scripts/test-link-validity.ps1", "scripts/test-integration.ps1")) {
    if (Test-PackagePath $Script) {
        try {
            $null = [scriptblock]::Create([System.IO.File]::ReadAllText((Join-Path $PackageRoot $Script), [System.Text.Encoding]::UTF8))
            Add-Result "pass" "powershell" $Script "PowerShell script parses successfully." $Script
        } catch {
            Add-Result "error" "powershell" $Script "PowerShell script parse failed: $($_.Exception.Message)" $Script "Fix script syntax."
        }
    }
}

$BashCommand = Get-Command bash -ErrorAction SilentlyContinue
foreach ($Script in @("scripts/init-agent-project.sh", "scripts/init-agent-workspace.sh", "scripts/test-workspace-readiness.sh", "scripts/generate-takeover-pack.sh", "scripts/refresh-takeover-pack.sh", "scripts/test-takeover-pack-freshness.sh", "scripts/test-takeover-readiness.sh", "scripts/test-package-integrity.sh", "scripts/update-package-hashes.sh", "scripts/bump-version.sh", "scripts/test-bilingual-sync.sh", "scripts/test-link-validity.sh", "scripts/test-integration.sh")) {
    if (Test-PackagePath $Script) {
        if ($BashCommand) {
            & bash -n (Join-Path $PackageRoot $Script)
            if ($LASTEXITCODE -eq 0) {
                Add-Result "pass" "bash" $Script "Bash script parses successfully." $Script
            } else {
                Add-Result "error" "bash" $Script "Bash syntax check failed." $Script "Run bash -n and fix syntax."
            }
        } else {
            $Level = if ($RequireBash) { "warning" } else { "info" }
            Add-Result $Level "bash" $Script "bash is not available; skipped Bash syntax check." $Script "Run bash -n on Linux/macOS before release, or pass -RequireBash to make this a warning."
        }
    }
}

if (Test-PackagePath "specification/SECURITY_BOUNDS.md") {
    Add-Result "warning" "safety" "duplicate-security-bounds" "SECURITY_BOUNDS.md exists and may duplicate PERMISSIONS_AND_SAFETY.md." "specification/SECURITY_BOUNDS.md" "Keep PERMISSIONS_AND_SAFETY.md as the single authority."
} else {
    Add-Result "pass" "safety" "single-authority" "No duplicate SECURITY_BOUNDS.md file found." "specification/PERMISSIONS_AND_SAFETY.md"
}

if (Test-PackagePath "specification/PERMISSIONS_AND_SAFETY.md") {
    $SafetyText = Get-PackageText "specification/PERMISSIONS_AND_SAFETY.md"
    if ($SafetyText -match "唯一权威入口") {
        Add-Result "pass" "safety" "authority-wording" "PERMISSIONS_AND_SAFETY.md declares itself as the single authority." "specification/PERMISSIONS_AND_SAFETY.md"
    } else {
        Add-Result "warning" "safety" "authority-wording" "PERMISSIONS_AND_SAFETY.md does not clearly declare single-authority wording." "specification/PERMISSIONS_AND_SAFETY.md" "Keep the safety authority explicit for model handoff."
    }
}

$PassCount = @($Results | Where-Object { $_.level -eq "pass" }).Count
$WarningCount = @($Results | Where-Object { $_.level -eq "warning" }).Count
$ErrorCount = @($Results | Where-Object { $_.level -eq "error" }).Count

if ($ErrorCount -gt 0) {
    $Status = "invalid"
} elseif ($WarningCount -gt 0) {
    $Status = "valid_with_warnings"
} else {
    $Status = "valid"
}

$Payload = [pscustomobject]@{
    package = $PackageRoot
    status = $Status
    summary = [pscustomobject]@{
        pass = $PassCount
        warning = $WarningCount
        error = $ErrorCount
    }
    results = $Results
}

if ($Json) {
    $Payload | ConvertTo-Json -Depth 8
} else {
    Write-Host "AI-Coding-Takeover-SOP package integrity check"
    Write-Host "Package: $PackageRoot"
    Write-Host "Status: $Status"
    Write-Host "Summary: $PassCount pass, $WarningCount warning, $ErrorCount error"
    Write-Host ""

    foreach ($Result in $Results) {
        $Line = "[{0}] {1} - {2}: {3}" -f $Result.level.ToUpper(), $Result.area, $Result.item, $Result.message
        switch ($Result.level) {
            "pass" { Write-Host $Line -ForegroundColor Green }
            "warning" { Write-Host $Line -ForegroundColor Yellow }
            "error" { Write-Host $Line -ForegroundColor Red }
            default { Write-Host $Line }
        }
        if ($Result.path) {
            Write-Host "  Path: $($Result.path)"
        }
        if ($Result.recommendation) {
            Write-Host "  Next: $($Result.recommendation)"
        }
    }
}

if ($ErrorCount -gt 0) {
    exit 1
}

if ($FailOnWarning -and $WarningCount -gt 0) {
    exit 1
}

exit 0
