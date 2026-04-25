param(
    [Parameter(Mandatory=$true)]
    [string]$TargetPath,

    [string]$PackDir = "takeover-pack",
    [switch]$FailOnWarning,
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

function Write-HumanReport {
    param(
        [string]$Target,
        [string]$Status,
        [int]$PassCount,
        [int]$WarningCount,
        [int]$ErrorCount
    )

    Write-Host "Takeover pack freshness check"
    Write-Host "Target: $Target"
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

function Finish-And-Exit {
    param([string]$ResolvedTarget)

    $PassCount = @($Results | Where-Object { $_.level -eq "pass" }).Count
    $WarningCount = @($Results | Where-Object { $_.level -eq "warning" }).Count
    $ErrorCount = @($Results | Where-Object { $_.level -eq "error" }).Count

    if ($ErrorCount -gt 0) {
        $Status = "stale"
    } elseif ($WarningCount -gt 0) {
        $Status = "fresh_with_warnings"
    } else {
        $Status = "fresh"
    }

    $Payload = [pscustomobject]@{
        target = $ResolvedTarget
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
        Write-HumanReport $ResolvedTarget $Status $PassCount $WarningCount $ErrorCount
    }

    if ($ErrorCount -gt 0) {
        exit 1
    }

    if ($FailOnWarning -and $WarningCount -gt 0) {
        exit 1
    }

    exit 0
}

function Resolve-AbsolutePath {
    param(
        [Parameter(Mandatory=$true)][string]$BasePath,
        [Parameter(Mandatory=$true)][string]$Candidate
    )

    if ([string]::IsNullOrWhiteSpace($Candidate)) {
        return [System.IO.Path]::GetFullPath([string]$BasePath)
    }

    if ([System.IO.Path]::IsPathRooted($Candidate)) {
        return [System.IO.Path]::GetFullPath([string]$Candidate)
    }

    return [System.IO.Path]::GetFullPath((Join-Path ([string]$BasePath) ([string]$Candidate)))
}

function Get-FileTimestamp {
    param([string]$Path)

    if (!(Test-Path -LiteralPath $Path)) {
        return ""
    }

    return ([System.IO.File]::GetLastWriteTimeUtc($Path)).ToString("o")
}

function Get-GitSummary {
    param([string]$Path)

    $Summary = [ordered]@{
        is_repo = $false
        branch = ""
        working_tree = "not_repo"
        last_commit = ""
    }

    try {
        $TopLevel = (& git -C $Path rev-parse --show-toplevel 2>$null | Select-Object -First 1)
        if ($LASTEXITCODE -eq 0 -and $TopLevel) {
            $ResolvedPath = [System.IO.Path]::GetFullPath([string]$Path).TrimEnd('\', '/')
            $ResolvedTop = [System.IO.Path]::GetFullPath("$TopLevel".Trim()).TrimEnd('\', '/')
            if ($ResolvedPath.Equals($ResolvedTop, [System.StringComparison]::OrdinalIgnoreCase)) {
                $Summary.is_repo = $true
            }
        }
    } catch {}

    if (!$Summary.is_repo) {
        return [pscustomobject]$Summary
    }

    try {
        $Branch = (& git -C $Path branch --show-current 2>$null | Select-Object -First 1)
        if ($LASTEXITCODE -eq 0 -and $Branch) {
            $Summary.branch = "$Branch".Trim()
        }
    } catch {}

    try {
        $Status = & git -C $Path status --short 2>$null
        if ($LASTEXITCODE -eq 0) {
            if ($Status) {
                $Summary.working_tree = "dirty"
            } else {
                $Summary.working_tree = "clean"
            }
        } else {
            $Summary.working_tree = "unknown"
        }
    } catch {
        $Summary.working_tree = "unknown"
    }

    try {
        $Commit = (& git -C $Path log -1 --pretty=format:"%h %s" 2>$null | Select-Object -First 1)
        if ($LASTEXITCODE -eq 0 -and $Commit) {
            $Summary.last_commit = "$Commit".Trim()
        }
    } catch {}

    return [pscustomobject]$Summary
}

if (!(Test-Path -LiteralPath $TargetPath)) {
    Add-Result "error" "target" "path" "Target path does not exist." $TargetPath "Pass the correct -TargetPath."
    Finish-And-Exit $TargetPath
}

$TargetRoot = (Resolve-Path -LiteralPath $TargetPath).Path
$PackRoot = Resolve-AbsolutePath -BasePath $TargetRoot -Candidate $PackDir
$BriefPath = Join-Path $PackRoot "TAKEOVER_BRIEF.md"
$ManifestPath = Join-Path $PackRoot "TAKEOVER_MANIFEST.json"

if (!(Test-Path -LiteralPath $PackRoot)) {
    Add-Result "error" "pack" "directory" "takeover-pack directory is missing." $PackRoot "Run refresh-takeover-pack before relying on takeover-pack freshness."
    Finish-And-Exit $TargetRoot
}

if (Test-Path -LiteralPath $BriefPath) {
    Add-Result "pass" "pack" "brief" "TAKEOVER_BRIEF.md exists." $BriefPath
} else {
    Add-Result "error" "pack" "brief" "TAKEOVER_BRIEF.md is missing." $BriefPath "Regenerate the takeover pack."
}

if (!(Test-Path -LiteralPath $ManifestPath)) {
    Add-Result "error" "pack" "manifest" "TAKEOVER_MANIFEST.json is missing." $ManifestPath "Regenerate the takeover pack."
    Finish-And-Exit $TargetRoot
}

try {
    $Manifest = Get-Content -LiteralPath $ManifestPath -Raw | ConvertFrom-Json
    Add-Result "pass" "pack" "manifest-json" "TAKEOVER_MANIFEST.json is valid JSON." $ManifestPath
} catch {
    Add-Result "error" "pack" "manifest-json" "TAKEOVER_MANIFEST.json is invalid JSON: $($_.Exception.Message)" $ManifestPath "Regenerate the takeover pack."
    Finish-And-Exit $TargetRoot
}

if (!(@($Manifest.PSObject.Properties.Name) -contains "freshness")) {
    Add-Result "error" "freshness" "metadata" "Manifest does not contain freshness metadata." $ManifestPath "Regenerate the takeover pack with a package version that supports freshness metadata."
    Finish-And-Exit $TargetRoot
}

$Freshness = $Manifest.freshness
$ManifestGeneratedAt = ""
if (@($Manifest.PSObject.Properties.Name) -contains "generated_at") {
    $ManifestGeneratedAt = "$($Manifest.generated_at)".Trim()
}

$TrackedSources = @($Freshness.tracked_sources)
if ($TrackedSources.Count -eq 0) {
    Add-Result "warning" "freshness" "tracked-sources" "Manifest tracks no source files, so freshness can only be judged by Git snapshot and age." $ManifestPath "Regenerate after source-of-truth files exist."
} else {
    Add-Result "pass" "freshness" "tracked-sources" "Manifest tracks $($TrackedSources.Count) source file(s)." $ManifestPath
}

foreach ($TrackedSource in $TrackedSources) {
    $SourcePath = Resolve-AbsolutePath -BasePath $TargetRoot -Candidate "$($TrackedSource.path)"
    $StoredTimestamp = "$($TrackedSource.last_modified_at)".Trim()
    $Label = if ($TrackedSource.role) { "$($TrackedSource.role)" } else { "$($TrackedSource.path)" }

    if (!(Test-Path -LiteralPath $SourcePath)) {
        Add-Result "error" "freshness" "source:$Label" "Tracked source file is missing." $SourcePath "Regenerate the takeover pack after restoring or replacing the missing source file."
        continue
    }

    $CurrentTimestamp = Get-FileTimestamp -Path $SourcePath
    if ($StoredTimestamp -and $CurrentTimestamp -eq $StoredTimestamp) {
        Add-Result "pass" "freshness" "source:$Label" "Tracked source file matches the stored timestamp." $SourcePath
    } elseif ($StoredTimestamp -and $CurrentTimestamp -gt $StoredTimestamp) {
        Add-Result "error" "freshness" "source:$Label" "Tracked source file changed after the pack was generated." $SourcePath "Run refresh-takeover-pack to rebuild the pack from current source-of-truth files."
    } else {
        Add-Result "warning" "freshness" "source:$Label" "Tracked source file timestamp could not be compared cleanly." $SourcePath "Regenerate the takeover pack to refresh stored source metadata."
    }
}

$GitSnapshots = @($Freshness.git_snapshots)
if ($GitSnapshots.Count -eq 0) {
    Add-Result "warning" "freshness" "git-snapshots" "Manifest contains no Git snapshots." $ManifestPath "Regenerate the takeover pack from a Git-aware target."
}

foreach ($GitSnapshot in $GitSnapshots) {
    $SnapshotPathValue = "$($GitSnapshot.path)".Trim()
    $SnapshotPath = Resolve-AbsolutePath -BasePath $TargetRoot -Candidate $SnapshotPathValue
    $SnapshotName = "$($GitSnapshot.name)".Trim()
    if (!$SnapshotName) {
        $SnapshotName = $SnapshotPathValue
    }

    if (!(Test-Path -LiteralPath $SnapshotPath)) {
        Add-Result "error" "git" $SnapshotName "Tracked Git path no longer exists." $SnapshotPath "Restore the repo path or regenerate the takeover pack."
        continue
    }

    $CurrentGit = Get-GitSummary -Path $SnapshotPath
    if (!$CurrentGit.is_repo) {
        Add-Result "error" "git" $SnapshotName "Tracked path is no longer a Git repository root." $SnapshotPath "Restore Git state or regenerate the takeover pack."
        continue
    }

    $StoredBranch = "$($GitSnapshot.branch)".Trim()
    $StoredCommit = "$($GitSnapshot.last_commit)".Trim()
    $StoredTree = "$($GitSnapshot.working_tree)".Trim()

    if ($StoredBranch -eq $CurrentGit.branch -and $StoredCommit -eq $CurrentGit.last_commit -and $StoredTree -eq $CurrentGit.working_tree) {
        Add-Result "pass" "git" $SnapshotName "Git branch, last commit, and working tree match the stored snapshot." $SnapshotPath
    } else {
        Add-Result "error" "git" $SnapshotName "Git snapshot changed after pack generation." $SnapshotPath "Run refresh-takeover-pack after Git state and handoff files are stable."
    }
}

$WarningHours = 0
if (@($Freshness.PSObject.Properties.Name) -contains "warning_if_older_than_hours") {
    $WarningHours = [int]$Freshness.warning_if_older_than_hours
}

if ($ManifestGeneratedAt) {
    try {
        $GeneratedAt = [datetimeoffset]::Parse($ManifestGeneratedAt)
        Add-Result "pass" "freshness" "generated-at" "Manifest generation timestamp is valid." $ManifestPath
        if ($WarningHours -gt 0) {
            $AgeHours = [math]::Floor(((Get-Date).ToUniversalTime() - $GeneratedAt.UtcDateTime).TotalHours)
            if ($AgeHours -gt $WarningHours) {
                Add-Result "warning" "freshness" "age" "Pack is $AgeHours hour(s) old, above the soft warning threshold of $WarningHours." $ManifestPath "Review whether a fresh handoff snapshot is needed."
            } else {
                Add-Result "pass" "freshness" "age" "Pack age ($AgeHours hour(s)) is within the soft warning threshold." $ManifestPath
            }
        }
    } catch {
        Add-Result "warning" "freshness" "generated-at" "Manifest generation timestamp could not be parsed." $ManifestPath "Regenerate the takeover pack to refresh timestamp metadata."
    }
} else {
    Add-Result "warning" "freshness" "generated-at" "Manifest does not expose generated_at." $ManifestPath "Regenerate the takeover pack."
}

Finish-And-Exit $TargetRoot
