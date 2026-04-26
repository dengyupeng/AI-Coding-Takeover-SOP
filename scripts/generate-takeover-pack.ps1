param(
    [Parameter(Mandatory=$true)]
    [string]$TargetPath,

    [string]$OutputDir = "takeover-pack",
    [string]$FocusRepo = "",
    [string]$FocusSystem = "",
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"

if ($FocusRepo -and $FocusSystem) {
    throw "Use either -FocusRepo or -FocusSystem, not both."
}

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$PackageRoot = Resolve-Path (Join-Path $ScriptDir "..")
$ManifestPath = Join-Path $PackageRoot "PACKAGE_MANIFEST.json"
$GeneratorVersion = "unknown"

if (Test-Path -LiteralPath $ManifestPath) {
    try {
        $PackageManifest = Get-Content -LiteralPath $ManifestPath -Raw | ConvertFrom-Json
        if ($PackageManifest.version) {
            $GeneratorVersion = "$($PackageManifest.version)"
        }
    } catch {}
}

function Resolve-AbsolutePath {
    param(
        [Parameter(Mandatory=$true)][string]$BasePath,
        [Parameter(Mandatory=$true)][string]$Candidate
    )

    $ResolvedBasePath = [string]$BasePath
    $ResolvedCandidate = [string]$Candidate

    if ([string]::IsNullOrWhiteSpace($ResolvedCandidate)) {
        return [System.IO.Path]::GetFullPath($ResolvedBasePath)
    }

    if ([System.IO.Path]::IsPathRooted($ResolvedCandidate)) {
        return [System.IO.Path]::GetFullPath($ResolvedCandidate)
    }

    return [System.IO.Path]::GetFullPath((Join-Path $ResolvedBasePath $ResolvedCandidate))
}

function Get-Text {
    param([string]$Path)

    if (!(Test-Path -LiteralPath $Path)) {
        return ""
    }

    return [System.IO.File]::ReadAllText($Path)
}

function Get-IsoTimestamp {
    param([datetimeoffset]$Value)

    return $Value.ToString("o")
}

function Get-FileTimestamp {
    param([string]$Path)

    if (!(Test-Path -LiteralPath $Path)) {
        return ""
    }

    return Get-IsoTimestamp -Value ([System.IO.File]::GetLastWriteTimeUtc($Path))
}

function Get-PortablePath {
    param(
        [Parameter(Mandatory=$true)][string]$RootPath,
        [Parameter(Mandatory=$true)][string]$ItemPath
    )

    $TrimChars = [char[]]@('\', '/')
    $NormalizedRoot = [System.IO.Path]::GetFullPath([string]$RootPath).TrimEnd($TrimChars)
    $NormalizedPath = [System.IO.Path]::GetFullPath([string]$ItemPath).TrimEnd($TrimChars)

    if ($NormalizedPath.StartsWith($NormalizedRoot, [System.StringComparison]::OrdinalIgnoreCase)) {
        $Relative = $NormalizedPath.Substring($NormalizedRoot.Length).TrimStart($TrimChars)
        if ($Relative) {
            return ($Relative -replace '\\', '/')
        }
    }

    return ($NormalizedPath -replace '\\', '/')
}

function Get-MarkdownFieldValue {
    param(
        [string]$Text,
        [string]$FieldName
    )

    if (!$Text) {
        return ""
    }

    $Pattern = "(?im)^-\s*" + [regex]::Escape($FieldName) + ":\s*(.*)$"
    $Match = [regex]::Match($Text, $Pattern)
    if ($Match.Success) {
        return $Match.Groups[1].Value.Trim()
    }

    return ""
}

function Get-MarkdownSectionContent {
    param(
        [string]$Text,
        [string]$Heading
    )

    if (!$Text) {
        return ""
    }

    $Pattern = "(?ims)^##\s+" + [regex]::Escape($Heading) + "\s*\r?\n(.*?)(?=^##\s+|\z)"
    $Match = [regex]::Match($Text, $Pattern)
    if ($Match.Success) {
        return $Match.Groups[1].Value.Trim()
    }

    return ""
}

function Get-MeaningfulLines {
    param(
        [string]$Text,
        [int]$Limit = 0
    )

    $Lines = New-Object System.Collections.Generic.List[string]
    if (!$Text) {
        return [string[]]@()
    }

    foreach ($RawLine in ($Text -split "`r?`n")) {
        $Line = $RawLine.Trim()
        if (!$Line) { continue }
        if ($Line -match '^```') { continue }
        if ($Line -match '^\|') { continue }
        $Lines.Add($Line) | Out-Null
        if ($Limit -gt 0 -and $Lines.Count -ge $Limit) {
            break
        }
    }

    return [string[]]$Lines.ToArray()
}

function Get-BulletLinesFromSection {
    param(
        [string]$Text,
        [string]$Heading,
        [int]$Limit = 3
    )

    $Section = Get-MarkdownSectionContent -Text $Text -Heading $Heading
    $Lines = New-Object System.Collections.Generic.List[string]
    foreach ($Line in (Get-MeaningfulLines -Text $Section)) {
        if ($Line -match '^-+\s*(.+)$') {
            $Value = $Matches[1].Trim()
            if ($Value) {
                $Lines.Add($Value) | Out-Null
            }
        }
        if ($Limit -gt 0 -and $Lines.Count -ge $Limit) {
            break
        }
    }
    return [string[]]$Lines.ToArray()
}

function Get-FirstMeaningfulLineFromSection {
    param(
        [string]$Text,
        [string]$Heading
    )

    $Section = Get-MarkdownSectionContent -Text $Text -Heading $Heading
    $Lines = @(Get-MeaningfulLines -Text $Section -Limit 1)
    if ($Lines.Count -gt 0) {
        return [string]$Lines[0]
    }

    return ""
}

function Test-GitRepoRoot {
    param([string]$Path)

    try {
        $TopLevel = (& git -C $Path rev-parse --show-toplevel 2>$null | Select-Object -First 1)
        if ($LASTEXITCODE -eq 0 -and $TopLevel) {
            $TrimChars = [char[]]@('\', '/')
            $ResolvedPath = [System.IO.Path]::GetFullPath([string]$Path).TrimEnd($TrimChars)
            $ResolvedTopLevel = [System.IO.Path]::GetFullPath("$TopLevel".Trim()).TrimEnd($TrimChars)
            return $ResolvedPath.Equals($ResolvedTopLevel, [System.StringComparison]::OrdinalIgnoreCase)
        }
    } catch {}

    return Test-Path -LiteralPath (Join-Path $Path ".git")
}

function Get-GitSummary {
    param([string]$Path)

    $Summary = [ordered]@{
        is_repo = $false
        branch = ""
        working_tree = "not_repo"
        dirty = $false
        last_commit = ""
    }

    if (!(Test-GitRepoRoot $Path)) {
        return [pscustomobject]$Summary
    }

    $Summary.is_repo = $true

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
                $Summary.dirty = $true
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

function Get-TasksSummary {
    param([string]$TasksPath)

    $Summary = [ordered]@{
        total = 0
        pending = 0
        in_progress = 0
        completed = 0
        blocked = 0
        other = 0
    }

    if (!(Test-Path -LiteralPath $TasksPath)) {
        return [pscustomobject]$Summary
    }

    try {
        $TasksJson = Get-Content -LiteralPath $TasksPath -Raw | ConvertFrom-Json
        $Tasks = @($TasksJson.tasks)
        $Summary.total = $Tasks.Count

        foreach ($Task in $Tasks) {
            $Status = ""
            if ($Task.PSObject.Properties.Name -contains "status") {
                $Status = "$($Task.status)".Trim().ToLowerInvariant()
            }

            switch ($Status) {
                "pending" { $Summary.pending++ }
                "in_progress" { $Summary.in_progress++ }
                "in-progress" { $Summary.in_progress++ }
                "completed" { $Summary.completed++ }
                "done" { $Summary.completed++ }
                "blocked" { $Summary.blocked++ }
                default { $Summary.other++ }
            }
        }
    } catch {
        $Summary.other = -1
    }

    return [pscustomobject]$Summary
}

function New-ReadItem {
    param(
        [string]$Path,
        [string]$Reason
    )

    return [pscustomobject]@{
        path = $Path
        reason = $Reason
    }
}

function New-OptionalReadItem {
    param(
        [string]$Path,
        [string]$Reason
    )

    return [pscustomobject]@{
        path = $Path
        reason = $Reason
    }
}

function New-TrackedSourceItem {
    param(
        [Parameter(Mandatory=$true)][string]$RootPath,
        [Parameter(Mandatory=$true)][string]$ItemPath,
        [Parameter(Mandatory=$true)][string]$Role
    )

    return [pscustomobject]@{
        path = Get-PortablePath -RootPath $RootPath -ItemPath $ItemPath
        role = $Role
        last_modified_at = Get-FileTimestamp -Path $ItemPath
    }
}

function Get-LatestTimestamp {
    param([object[]]$TrackedSources)

    $Timestamps = @(
        $TrackedSources |
            ForEach-Object { "$($_.last_modified_at)".Trim() } |
            Where-Object { $_ }
    )

    if ($Timestamps.Count -eq 0) {
        return ""
    }

    $Latest = $Timestamps | Sort-Object | Select-Object -Last 1
    return "$Latest"
}

function Get-ProjectSnapshot {
    param(
        [Parameter(Mandatory=$true)][string]$ProjectPath,
        [Parameter(Mandatory=$true)][string]$RootPath
    )

    $ProjectRoot = Resolve-AbsolutePath -BasePath $RootPath -Candidate $ProjectPath
    $ProjectName = Split-Path $ProjectRoot -Leaf
    $Warnings = New-Object System.Collections.Generic.List[string]
    $ReadOrder = New-Object System.Collections.Generic.List[object]
    $OptionalReads = New-Object System.Collections.Generic.List[object]
    $TrackedSources = New-Object System.Collections.Generic.List[object]

    $AgentsPath = Join-Path $ProjectRoot "AGENTS.md"
    $WorkbookPath = Join-Path $ProjectRoot "docs\00_AI_WORKBOOK.md"
    $HandoffPath = Join-Path $ProjectRoot "HANDOFF.md"
    $WorkReportPath = Join-Path $ProjectRoot "WORK_REPORT.md"
    $ProgressDocPath = Join-Path $ProjectRoot "docs\06_PROGRESS.md"
    $TechNotesPath = Join-Path $ProjectRoot "docs\08_TECH_NOTES.md"
    $TasksPath = Join-Path $ProjectRoot "tasks.json"
    $ProgressLogPath = Join-Path $ProjectRoot "progress.md"
    $ChangelogPath = Join-Path $ProjectRoot "docs\07_CHANGELOG.md"
    $TechDesignPath = Join-Path $ProjectRoot "docs\03_TECH_DESIGN.md"
    $ApiSpecPath = Join-Path $ProjectRoot "docs\04_API_SPEC.md"
    $DataModelPath = Join-Path $ProjectRoot "docs\05_DATA_MODEL.md"

    if (!(Test-Path -LiteralPath $ProjectRoot)) {
        $Warnings.Add("Project path '$ProjectRoot' does not exist.") | Out-Null
    }

    $DocsDir = Join-Path $ProjectRoot "docs"
    if (!(Test-Path -LiteralPath $DocsDir)) {
        $Warnings.Add("Project '$ProjectName' is missing docs/ directory. Most project documentation will be unavailable.") | Out-Null
    }

    foreach ($Item in @(
        @{ path = $AgentsPath; reason = "project entrypoint" },
        @{ path = $WorkbookPath; reason = "project startup workflow" },
        @{ path = $HandoffPath; reason = "current project state and next step" },
        @{ path = $ProgressDocPath; reason = "human-readable project progress" },
        @{ path = $TechNotesPath; reason = "confirmed technical decisions and risks" },
        @{ path = $TasksPath; reason = "machine-readable task state" },
        @{ path = $ProgressLogPath; reason = "agent turn-by-turn handoff log" }
    )) {
        if (Test-Path -LiteralPath $Item.path) {
            $ReadOrder.Add((New-ReadItem -Path (Get-PortablePath -RootPath $RootPath -ItemPath $Item.path) -Reason $Item.reason)) | Out-Null
        }
    }

    foreach ($Item in @(
        @{ path = $WorkReportPath; reason = "human-facing summary and verification history" },
        @{ path = $ChangelogPath; reason = "recent project change history" },
        @{ path = $TechDesignPath; reason = "deeper technical design background" },
        @{ path = $ApiSpecPath; reason = "API contract details" },
        @{ path = $DataModelPath; reason = "data model details" }
    )) {
        if (Test-Path -LiteralPath $Item.path) {
            $OptionalReads.Add((New-OptionalReadItem -Path (Get-PortablePath -RootPath $RootPath -ItemPath $Item.path) -Reason $Item.reason)) | Out-Null
        }
    }

    foreach ($Item in @(
        @{ path = $AgentsPath; role = "project_entrypoint" },
        @{ path = $WorkbookPath; role = "project_workbook" },
        @{ path = $HandoffPath; role = "project_handoff" },
        @{ path = $WorkReportPath; role = "project_work_report" },
        @{ path = $ProgressDocPath; role = "project_progress_doc" },
        @{ path = $TechNotesPath; role = "project_tech_notes" },
        @{ path = $TasksPath; role = "project_tasks_state" },
        @{ path = $ProgressLogPath; role = "project_progress_log" }
    )) {
        if (Test-Path -LiteralPath $Item.path) {
            $TrackedSources.Add((New-TrackedSourceItem -RootPath $RootPath -ItemPath $Item.path -Role $Item.role)) | Out-Null
        }
    }

    if (!(Test-Path -LiteralPath $AgentsPath)) {
        $Warnings.Add("Project '$ProjectName' is missing AGENTS.md.") | Out-Null
    }
    if (!(Test-Path -LiteralPath $WorkbookPath)) {
        $Warnings.Add("Project '$ProjectName' is missing docs/00_AI_WORKBOOK.md.") | Out-Null
    }
    if (!(Test-Path -LiteralPath $HandoffPath)) {
        $Warnings.Add("Project '$ProjectName' is missing HANDOFF.md.") | Out-Null
    }

    $HandoffText = Get-Text $HandoffPath
    $CurrentPhase = Get-MarkdownFieldValue -Text $HandoffText -FieldName "Current phase"
    $CurrentTask = Get-MarkdownFieldValue -Text $HandoffText -FieldName "Current task"
    $LastVerified = Get-MarkdownFieldValue -Text $HandoffText -FieldName "Last verified"
    $NextStep = Get-FirstMeaningfulLineFromSection -Text $HandoffText -Heading "Next Recommended Step"
    $Blockers = @(
        Get-BulletLinesFromSection -Text $HandoffText -Heading "Blockers / Risks" -Limit 3
    ) | Where-Object { $_ -and $_ -notmatch '^Required human input:' }

    if (!$CurrentPhase) {
        $Warnings.Add("Project '$ProjectName' handoff does not clearly state Current phase.") | Out-Null
    }
    if (!$CurrentTask) {
        $Warnings.Add("Project '$ProjectName' handoff does not clearly state Current task.") | Out-Null
    }

    $TasksSummary = Get-TasksSummary -TasksPath $TasksPath
    if ($TasksSummary.other -eq -1) {
        $Warnings.Add("Project '$ProjectName' tasks.json could not be parsed.") | Out-Null
    }

    $GitSummary = Get-GitSummary -Path $ProjectRoot
    if (!$GitSummary.is_repo) {
        $Warnings.Add("Project '$ProjectName' is not a Git repository.") | Out-Null
    }
    if ($GitSummary.dirty) {
        $Warnings.Add("Project '$ProjectName' has uncommitted changes.") | Out-Null
    }

    $DisplayPath = Get-PortablePath -RootPath $RootPath -ItemPath $ProjectRoot
    $Snapshot = [ordered]@{}
    $Snapshot["name"] = $ProjectName
    $Snapshot["root_path"] = $ProjectRoot
    $Snapshot["display_path"] = $DisplayPath
    $Snapshot["current_phase"] = $CurrentPhase
    $Snapshot["current_task"] = $CurrentTask
    $Snapshot["last_verified"] = $LastVerified
    $Snapshot["next_step"] = $NextStep
    $Snapshot["blockers"] = [string[]]@($Blockers)
    $Snapshot["git"] = $GitSummary
    $Snapshot["tasks"] = $TasksSummary
    $Snapshot["read_order"] = [object[]]$ReadOrder.ToArray()
    $Snapshot["optional_reads"] = [object[]]$OptionalReads.ToArray()
    $Snapshot["tracked_sources"] = [object[]]$TrackedSources.ToArray()
    $Snapshot["latest_source_update_at"] = Get-LatestTimestamp -TrackedSources ([object[]]$TrackedSources.ToArray())
    $Snapshot["warnings"] = [string[]]$Warnings.ToArray()
    return [pscustomobject]$Snapshot
}

function Find-RepoEntry {
    param(
        [Parameter(Mandatory=$true)][array]$Repos,
        [Parameter(Mandatory=$true)][string]$WorkspaceRoot,
        [Parameter(Mandatory=$true)][string]$FocusRepo
    )

    foreach ($Repo in $Repos) {
        $RepoName = "$($Repo.name)".Trim()
        $RepoPath = "$($Repo.path)".Trim()
        $ResolvedRepoPath = Resolve-AbsolutePath -BasePath $WorkspaceRoot -Candidate $RepoPath
        $Leaf = Split-Path $ResolvedRepoPath -Leaf

        if ($FocusRepo -eq $RepoName -or $FocusRepo -eq $RepoPath -or $FocusRepo -eq $Leaf) {
            return $Repo
        }
    }

    return $null
}

function Get-UniqueSystems {
    param([array]$Repos)

    $Systems = @(
        $Repos |
            ForEach-Object { "$($_.system)".Trim() } |
            Where-Object { $_ } |
            Select-Object -Unique
    )
    return [string[]]$Systems
}

function Write-FileUtf8 {
    param(
        [Parameter(Mandatory=$true)][string]$Path,
        [Parameter(Mandatory=$true)][string]$Content
    )

    [System.IO.File]::WriteAllText($Path, ($Content + [Environment]::NewLine), [System.Text.Encoding]::UTF8)
}

function Build-BriefText {
    param([pscustomobject]$Manifest)

    $Lines = New-Object System.Collections.Generic.List[string]
    $Lines.Add("# Takeover Brief") | Out-Null
    $Lines.Add("") | Out-Null
    $Lines.Add("- Generated at: $($Manifest.generated_at)") | Out-Null
    $Lines.Add("- Generator version: $($Manifest.generator_version)") | Out-Null
    $Lines.Add("- Scope: $($Manifest.scope)") | Out-Null
    $Lines.Add("- Focus: $($Manifest.focus.type) $($Manifest.focus.name)") | Out-Null
    $Lines.Add("- Root path: $($Manifest.root_path)") | Out-Null
    $Lines.Add("") | Out-Null
    $Lines.Add("## Current State") | Out-Null
    $Lines.Add("") | Out-Null

    foreach ($Property in $Manifest.summary.PSObject.Properties) {
        $Value = "$($Property.Value)".Trim()
        if ($Value) {
            $Label = ($Property.Name -replace '_', ' ')
            $Label = (Get-Culture).TextInfo.ToTitleCase($Label)
            $Lines.Add(("- {0}: {1}" -f $Label, $Value)) | Out-Null
        }
    }

    if ($Manifest.PSObject.Properties.Name -contains "freshness") {
        $Lines.Add("") | Out-Null
        $Lines.Add("## Freshness") | Out-Null
        $Lines.Add("") | Out-Null
        $Lines.Add("- Latest source update at generation: $($Manifest.freshness.latest_source_update_at)") | Out-Null
        $Lines.Add("- Soft review warning after: $($Manifest.freshness.warning_if_older_than_hours) hours") | Out-Null
        foreach ($Rule in @($Manifest.freshness.stale_if)) {
            $Lines.Add("- Stale if: $Rule") | Out-Null
        }
    }

    if ($Manifest.PSObject.Properties.Name -contains "git_tracking") {
        $Lines.Add("") | Out-Null
        $Lines.Add("## Git Tracking") | Out-Null
        $Lines.Add("") | Out-Null
        $Lines.Add("- Default mode: $($Manifest.git_tracking.default_mode)") | Out-Null
        foreach ($Entry in @($Manifest.git_tracking.recommended_gitignore_entries)) {
            $Lines.Add(('- Recommended .gitignore entry: `{0}`' -f $Entry)) | Out-Null
        }
        foreach ($Rule in @($Manifest.git_tracking.track_when)) {
            $Lines.Add(('- Track only when: {0}' -f $Rule)) | Out-Null
        }
        if ($Manifest.git_tracking.commit_rule_if_tracked) {
            $Lines.Add("- If tracked: $($Manifest.git_tracking.commit_rule_if_tracked)") | Out-Null
        }
    }

    $Lines.Add("") | Out-Null
    $Lines.Add("## Minimal Read Order") | Out-Null
    $Lines.Add("") | Out-Null

    $Index = 1
    foreach ($Item in $Manifest.read_order) {
        $Lines.Add(("{0}. `{1}` - {2}" -f $Index, $Item.path, $Item.reason)) | Out-Null
        $Index++
    }

    if ($Manifest.optional_reads.Count -gt 0) {
        $Lines.Add("") | Out-Null
        $Lines.Add("## Optional Deep Reads") | Out-Null
        $Lines.Add("") | Out-Null
        foreach ($Item in $Manifest.optional_reads) {
            $Lines.Add(("- `{0}` - {1}" -f $Item.path, $Item.reason)) | Out-Null
        }
    }

    $Lines.Add("") | Out-Null
    $Lines.Add("## Known Risks") | Out-Null
    $Lines.Add("") | Out-Null
    $KnownRisks = @()
    if ($Manifest.PSObject.Properties.Name -contains "known_risks") {
        $KnownRisks = @($Manifest.known_risks)
    }
    if ($KnownRisks.Count -gt 0) {
        foreach ($Risk in $KnownRisks) {
            $Lines.Add("- $Risk") | Out-Null
        }
    } else {
        $Lines.Add("- No project-reported risks.") | Out-Null
    }

    if ($Manifest.warnings.Count -gt 0) {
        $Lines.Add("") | Out-Null
        $Lines.Add("## Generated Warnings") | Out-Null
        $Lines.Add("") | Out-Null
        foreach ($Warning in $Manifest.warnings) {
            $Lines.Add("- $Warning") | Out-Null
        }
    }

    $Lines.Add("") | Out-Null
    $Lines.Add("## Safe Next Step") | Out-Null
    $Lines.Add("") | Out-Null
    $Lines.Add("- $($Manifest.next_step)") | Out-Null
    $Lines.Add("") | Out-Null
    $Lines.Add("## Notes") | Out-Null
    $Lines.Add("") | Out-Null
    $Lines.Add("- This pack is generated. Source of truth remains the original files and Git.") | Out-Null

    return ($Lines -join [Environment]::NewLine)
}

if (!(Test-Path -LiteralPath $TargetPath)) {
    throw "Target path does not exist: $TargetPath"
}

$TargetRoot = (Resolve-Path -LiteralPath $TargetPath).Path
$WorkspaceConfigPath = Join-Path $TargetRoot "workspace.config.json"
$Scope = if (Test-Path -LiteralPath $WorkspaceConfigPath) { "workspace" } else { "project" }
$Warnings = New-Object System.Collections.Generic.List[string]
$ReadOrder = New-Object System.Collections.Generic.List[object]
$OptionalReads = New-Object System.Collections.Generic.List[object]
$KnownRisks = New-Object System.Collections.Generic.List[string]
$TrackedSources = New-Object System.Collections.Generic.List[object]
$GitSnapshots = New-Object System.Collections.Generic.List[object]

$Manifest = $null

if ($Scope -eq "project") {
    $Project = Get-ProjectSnapshot -ProjectPath $TargetRoot -RootPath $TargetRoot
    foreach ($Item in $Project.read_order) { $ReadOrder.Add($Item) | Out-Null }
    foreach ($Item in $Project.optional_reads) { $OptionalReads.Add($Item) | Out-Null }
    foreach ($Warning in $Project.warnings) { $Warnings.Add($Warning) | Out-Null }
    foreach ($Item in $Project.tracked_sources) { $TrackedSources.Add($Item) | Out-Null }
    $GitSnapshots.Add([pscustomobject]@{
        name = $Project.name
        path = $Project.display_path
        branch = $Project.git.branch
        last_commit = $Project.git.last_commit
        working_tree = $Project.git.working_tree
    }) | Out-Null

    $NextStep = if ($Project.next_step) {
        $Project.next_step
    } else {
        "Read AGENTS.md, docs/00_AI_WORKBOOK.md, and HANDOFF.md, then confirm git status before coding."
    }

    $ProjectFocus = [ordered]@{}
    $ProjectFocus["type"] = "project"
    $ProjectFocus["name"] = $Project.name
    $ProjectFocus["path"] = $Project.display_path

    $ProjectSummary = [ordered]@{}
    $ProjectSummary["current_phase"] = $Project.current_phase
    $ProjectSummary["current_task"] = $Project.current_task
    $ProjectSummary["git_branch"] = $Project.git.branch
    $ProjectSummary["last_commit"] = $Project.git.last_commit
    $ProjectSummary["working_tree"] = $Project.git.working_tree
    $ProjectSummary["last_verified"] = $Project.last_verified
    $ProjectSummary["task_counts"] = ("total={0}, pending={1}, in_progress={2}, completed={3}, blocked={4}" -f $Project.tasks.total, $Project.tasks.pending, $Project.tasks.in_progress, $Project.tasks.completed, $Project.tasks.blocked)

    $ManifestData = [ordered]@{}
    $ManifestData["schema_version"] = 1
    $ManifestData["generated_at"] = (Get-Date).ToString("o")
    $ManifestData["generator_version"] = $GeneratorVersion
    $ManifestData["scope"] = "project"
    $ManifestData["focus"] = [pscustomobject]$ProjectFocus
    $ManifestData["root_path"] = ($TargetRoot -replace '\\', '/')
    $ManifestData["summary"] = [pscustomobject]$ProjectSummary
    $ManifestData["read_order"] = [object[]]$ReadOrder.ToArray()
    $ManifestData["optional_reads"] = [object[]]$OptionalReads.ToArray()
    $ManifestData["known_risks"] = [string[]]@($Project.blockers | Select-Object -Unique)
    $ManifestData["warnings"] = [string[]]@($Warnings | Select-Object -Unique)
    $ManifestData["next_step"] = $NextStep
    $ManifestData["freshness"] = [pscustomobject]@{
        generated_at = (Get-Date).ToString("o")
        latest_source_update_at = $Project.latest_source_update_at
        tracked_sources = [object[]]$TrackedSources.ToArray()
        git_snapshots = [object[]]$GitSnapshots.ToArray()
        stale_if = [string[]]@(
            "Any listed source-of-truth file changes after generation.",
            "The focused Git branch, HEAD commit, or working tree state changes after generation."
        )
        warning_if_older_than_hours = 168
    }
    $ManifestData["git_tracking"] = [pscustomobject]@{
        default_mode = "ignore"
        recommended_gitignore_entries = [string[]]@("takeover-pack/")
        track_when = [string[]]@(
            "A committed handoff artifact is explicitly required for cross-machine or remote review workflows.",
            "Downstream automation or another IDE must read the generated pack directly from Git."
        )
        commit_rule_if_tracked = "Refresh at explicit handoff boundaries and commit it together with updated source-of-truth files."
    }
    $ManifestData["source_of_truth"] = [string[]]@(
        "AGENTS.md",
        "docs/00_AI_WORKBOOK.md",
        "HANDOFF.md",
        "WORK_REPORT.md",
        "docs/06_PROGRESS.md",
        "docs/08_TECH_NOTES.md",
        "tasks.json",
        "progress.md",
        "git"
    )
    $Manifest = [pscustomobject]$ManifestData
} else {
    $Config = Get-Content -LiteralPath $WorkspaceConfigPath -Raw | ConvertFrom-Json
    $WorkspaceName = "$($Config.workspace_name)".Trim()
    if (!$WorkspaceName) {
        $WorkspaceName = Split-Path $TargetRoot -Leaf
    }

    $Repos = @($Config.repos)
    $Systems = @(Get-UniqueSystems -Repos $Repos)
    $FocusType = "workspace"
    $FocusName = $WorkspaceName
    $FocusPath = "."
    $FocusedRepos = @()
    $FocusedSystemDoc = $null

    if ($FocusRepo) {
        $Repo = Find-RepoEntry -Repos $Repos -WorkspaceRoot $TargetRoot -FocusRepo $FocusRepo
        if ($null -eq $Repo) {
            throw "Focus repo '$FocusRepo' was not found in workspace.config.json."
        }
        $FocusType = "repo"
        $FocusName = "$($Repo.name)".Trim()
        $FocusPath = "$($Repo.path)".Trim()
        $FocusedRepos = @($Repo)
    } elseif ($FocusSystem) {
        $Matching = @($Repos | Where-Object { "$($_.system)".Trim() -eq $FocusSystem })
        if ($Matching.Count -eq 0) {
            throw "Focus system '$FocusSystem' was not found in workspace.config.json."
        }
        $FocusType = "system"
        $FocusName = $FocusSystem
        $FocusPath = "docs/systems/$FocusSystem.md"
        $FocusedRepos = @($Matching)
    } elseif ("$($Config.workspace_mode)".Trim() -eq "single_project" -and $Repos.Count -eq 1) {
        $FocusType = "repo"
        $FocusName = "$($Repos[0].name)".Trim()
        $FocusPath = "$($Repos[0].path)".Trim()
        $FocusedRepos = @($Repos[0])
    } elseif ("$($Config.workspace_mode)".Trim() -eq "multi_project_systems" -and $Systems.Count -eq 1) {
        $FocusType = "system"
        $FocusName = $Systems[0]
        $FocusPath = "docs/systems/$FocusName.md"
        $FocusedRepos = @($Repos | Where-Object { "$($_.system)".Trim() -eq $FocusName })
    }

    $WorkspaceAgentsPath = Join-Path $TargetRoot "AGENTS.md"
    $ProjectMapPath = Join-Path $TargetRoot "docs\WORKSPACE_PROJECT_MAP.md"

    if (Test-Path -LiteralPath $WorkspaceAgentsPath) {
        $ReadOrder.Add((New-ReadItem -Path "AGENTS.md" -Reason "workspace entrypoint")) | Out-Null
        $TrackedSources.Add((New-TrackedSourceItem -RootPath $TargetRoot -ItemPath $WorkspaceAgentsPath -Role "workspace_entrypoint")) | Out-Null
    }
    $ReadOrder.Add((New-ReadItem -Path "workspace.config.json" -Reason "machine-readable workspace mode, repo map, and git profiles")) | Out-Null
    $TrackedSources.Add((New-TrackedSourceItem -RootPath $TargetRoot -ItemPath $WorkspaceConfigPath -Role "workspace_config")) | Out-Null
    if (Test-Path -LiteralPath $ProjectMapPath) {
        $ReadOrder.Add((New-ReadItem -Path "docs/WORKSPACE_PROJECT_MAP.md" -Reason "human-readable workspace routing map")) | Out-Null
        $TrackedSources.Add((New-TrackedSourceItem -RootPath $TargetRoot -ItemPath $ProjectMapPath -Role "workspace_project_map")) | Out-Null
    }

    if ($FocusType -eq "system") {
        $SystemDocPath = Join-Path $TargetRoot "docs\systems\$FocusName.md"
        if (Test-Path -LiteralPath $SystemDocPath) {
            $FocusedSystemDoc = $SystemDocPath
            $ReadOrder.Add((New-ReadItem -Path (Get-PortablePath -RootPath $TargetRoot -ItemPath $SystemDocPath) -Reason "cross-repo system contract and integration order")) | Out-Null
            $TrackedSources.Add((New-TrackedSourceItem -RootPath $TargetRoot -ItemPath $SystemDocPath -Role "workspace_system_doc")) | Out-Null
        } else {
            $Warnings.Add("System '$FocusName' is missing docs/systems/$FocusName.md.") | Out-Null
        }
    }

    $ProjectSnapshots = New-Object System.Collections.Generic.List[object]
    foreach ($Repo in $FocusedRepos) {
        $RepoPath = Resolve-AbsolutePath -BasePath $TargetRoot -Candidate "$($Repo.path)"
        $Snapshot = Get-ProjectSnapshot -ProjectPath $RepoPath -RootPath $TargetRoot
        $ProjectSnapshots.Add($Snapshot) | Out-Null
        foreach ($Item in $Snapshot.read_order) { $ReadOrder.Add($Item) | Out-Null }
        foreach ($Item in $Snapshot.optional_reads) { $OptionalReads.Add($Item) | Out-Null }
        foreach ($Item in $Snapshot.tracked_sources) { $TrackedSources.Add($Item) | Out-Null }
        foreach ($Warning in $Snapshot.warnings) { $Warnings.Add($Warning) | Out-Null }
        foreach ($Risk in $Snapshot.blockers) { $KnownRisks.Add($Risk) | Out-Null }
        $GitSnapshots.Add([pscustomobject]@{
            name = $Snapshot.name
            path = $Snapshot.display_path
            branch = $Snapshot.git.branch
            last_commit = $Snapshot.git.last_commit
            working_tree = $Snapshot.git.working_tree
        }) | Out-Null

        if (($Repo.PSObject.Properties.Name -contains "takeover_enabled") -and -not [bool]$Repo.takeover_enabled) {
            $Warnings.Add("Repo '$($Snapshot.name)' is listed in workspace.config.json but takeover_enabled is false.") | Out-Null
        }
    }

    if ($FocusType -eq "workspace") {
        $Warnings.Add("No focused repo or system was selected; the pack stops at workspace routing.") | Out-Null
    }

    if ($Repos.Count -eq 0) {
        $Warnings.Add("workspace.config.json has no repo entries.") | Out-Null
    }

    $TakeoverEnabledCount = @($Repos | Where-Object {
        ($_.PSObject.Properties.Name -contains "takeover_enabled") -and [bool]$_.takeover_enabled
    }).Count

    $FocusedPhase = ""
    $FocusedTask = ""
    $FocusedBranch = ""
    $FocusedCommit = ""
    $FocusedTree = ""
    if ($ProjectSnapshots.Count -gt 0) {
        $Primary = $ProjectSnapshots[0]
        $FocusedPhase = $Primary.current_phase
        $FocusedTask = $Primary.current_task
        $FocusedBranch = $Primary.git.branch
        $FocusedCommit = $Primary.git.last_commit
        $FocusedTree = $Primary.git.working_tree
    }

    $NextStep = switch ($FocusType) {
        "repo" { "Enter `{0}`, read the first project files in the manifest, then confirm git status before coding." -f $FocusPath }
        "system" { "Read `{0}`, then restore context repo by repo using the listed project entry files." -f $FocusPath }
        default { "Pick a target repo or system, regenerate the pack with -FocusRepo or -FocusSystem if needed, then follow the listed read order." }
    }

    $WorkspaceFocus = [ordered]@{}
    $WorkspaceFocus["type"] = $FocusType
    $WorkspaceFocus["name"] = $FocusName
    $WorkspaceFocus["path"] = $FocusPath

    $WorkspaceSummary = [ordered]@{}
    $WorkspaceSummary["workspace_mode"] = "$($Config.workspace_mode)".Trim()
    $WorkspaceSummary["tracked_repos"] = $Repos.Count
    $WorkspaceSummary["tracked_systems"] = $Systems.Count
    $WorkspaceSummary["takeover_enabled_repos"] = $TakeoverEnabledCount
    $WorkspaceSummary["focused_phase"] = $FocusedPhase
    $WorkspaceSummary["focused_task"] = $FocusedTask
    $WorkspaceSummary["focused_branch"] = $FocusedBranch
    $WorkspaceSummary["focused_last_commit"] = $FocusedCommit
    $WorkspaceSummary["focused_working_tree"] = $FocusedTree

    $ManifestData = [ordered]@{}
    $ManifestData["schema_version"] = 1
    $ManifestData["generated_at"] = (Get-Date).ToString("o")
    $ManifestData["generator_version"] = $GeneratorVersion
    $ManifestData["scope"] = "workspace"
    $ManifestData["focus"] = [pscustomobject]$WorkspaceFocus
    $ManifestData["root_path"] = ($TargetRoot -replace '\\', '/')
    $ManifestData["summary"] = [pscustomobject]$WorkspaceSummary
    $ManifestData["read_order"] = [object[]]$ReadOrder.ToArray()
    $ManifestData["optional_reads"] = [object[]]@($OptionalReads | Select-Object -Unique path, reason)
    $ManifestData["known_risks"] = [string[]]@($KnownRisks | Select-Object -Unique)
    $ManifestData["warnings"] = [string[]]@($Warnings | Select-Object -Unique)
    $ManifestData["next_step"] = $NextStep
    $ManifestData["freshness"] = [pscustomobject]@{
        generated_at = (Get-Date).ToString("o")
        latest_source_update_at = Get-LatestTimestamp -TrackedSources ([object[]]$TrackedSources.ToArray())
        tracked_sources = [object[]]@($TrackedSources | Select-Object -Unique path, role, last_modified_at)
        git_snapshots = [object[]]$GitSnapshots.ToArray()
        stale_if = [string[]]@(
            "Any listed source-of-truth file changes after generation.",
            "Any focused repo Git branch, HEAD commit, or working tree state changes after generation."
        )
        warning_if_older_than_hours = 168
    }
    $ManifestData["git_tracking"] = [pscustomobject]@{
        default_mode = "ignore"
        recommended_gitignore_entries = [string[]]@("takeover-pack/")
        track_when = [string[]]@(
            "A committed handoff artifact is explicitly required for cross-machine or remote review workflows.",
            "Downstream automation or another IDE must read the generated pack directly from Git."
        )
        commit_rule_if_tracked = "Refresh at explicit handoff boundaries and commit it together with updated source-of-truth files."
    }
    $ManifestData["source_of_truth"] = [string[]]@(
        "workspace.config.json",
        "docs/WORKSPACE_PROJECT_MAP.md",
        "docs/systems/*.md",
        "project AGENTS.md",
        "project HANDOFF.md",
        "project WORK_REPORT.md",
        "project docs/06_PROGRESS.md",
        "project docs/08_TECH_NOTES.md",
        "tasks.json",
        "progress.md",
        "git"
    )
    $Manifest = [pscustomobject]$ManifestData
}

$BriefText = Build-BriefText -Manifest $Manifest
$ManifestJson = $Manifest | ConvertTo-Json -Depth 10

$OutputRoot = Resolve-AbsolutePath -BasePath $TargetRoot -Candidate $OutputDir
$BriefPath = Join-Path $OutputRoot "TAKEOVER_BRIEF.md"
$ManifestOutputPath = Join-Path $OutputRoot "TAKEOVER_MANIFEST.json"

if ($DryRun) {
    Write-Host "[dry-run] Would create directory $OutputRoot"
    Write-Host "[dry-run] Would write $BriefPath"
    Write-Host "[dry-run] Would write $ManifestOutputPath"
    Write-Host ""
    Write-Host "[dry-run] Generated takeover summary"
    Write-Host $BriefText
    exit 0
}

if (!(Test-Path -LiteralPath $OutputRoot)) {
    New-Item -ItemType Directory -Path $OutputRoot | Out-Null
}

Write-FileUtf8 -Path $BriefPath -Content $BriefText
Write-FileUtf8 -Path $ManifestOutputPath -Content $ManifestJson

Write-Host "Generated takeover pack at $OutputRoot"
Write-Host "- $BriefPath"
Write-Host "- $ManifestOutputPath"
