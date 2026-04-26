param(
    [Parameter(Mandatory=$true)]
    [string]$TargetPath,

    [switch]$RequirePackage,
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

function Test-RelativePath {
    param([Parameter(Mandatory=$true)][string]$RelativePath)
    return Test-Path -LiteralPath (Join-Path $Target $RelativePath)
}

function Get-RelativeText {
    param([Parameter(Mandatory=$true)][string]$RelativePath)

    $Path = Join-Path $Target $RelativePath
    if (!(Test-Path -LiteralPath $Path)) {
        return ""
    }

    return [System.IO.File]::ReadAllText($Path)
}

function Test-TextContains {
    param(
        [Parameter(Mandatory=$true)][string]$Text,
        [Parameter(Mandatory=$true)][string[]]$Patterns
    )

    foreach ($Pattern in $Patterns) {
        if ($Text -match [regex]::Escape($Pattern)) {
            return $true
        }
    }

    return $false
}

function Write-HumanReport {
    param(
        [string]$TargetPath,
        [string]$Status,
        [int]$PassCount,
        [int]$WarningCount,
        [int]$ErrorCount
    )

    Write-Host "AI takeover readiness check"
    Write-Host "Target: $TargetPath"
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

if (!(Test-Path -LiteralPath $TargetPath)) {
    Add-Result "error" "target" "path" "Target path does not exist." $TargetPath "Create the project directory or pass the correct -TargetPath."
    $Payload = [pscustomobject]@{
        target = $TargetPath
        status = "not_ready"
        summary = [pscustomobject]@{ pass = 0; warning = 0; error = 1 }
        results = $Results
    }
    if ($Json) {
        $Payload | ConvertTo-Json -Depth 8
    } else {
        Write-HumanReport $TargetPath "not_ready" 0 0 1
    }
    exit 1
}

$Target = (Resolve-Path -LiteralPath $TargetPath).Path

$RequiredFiles = @(
    "AGENTS.md",
    "HANDOFF.md",
    "WORK_REPORT.md",
    "tasks.json",
    "progress.md",
    "docs\00_AI_WORKBOOK.md",
    "docs\06_PROGRESS.md",
    "docs\07_CHANGELOG.md",
    "docs\08_TECH_NOTES.md"
)

$RecommendedFiles = @(
    "docs\01_PRODUCT_SPEC.md",
    "docs\02_REQUIREMENTS.md",
    "docs\03_TECH_DESIGN.md",
    "docs\04_API_SPEC.md",
    "docs\05_DATA_MODEL.md",
    "docs\09_DEPLOY_GUIDE.md",
    "docs\10_GIT_WORKFLOW.md",
    ".env.example"
)

foreach ($RelativePath in $RequiredFiles) {
    if (Test-RelativePath $RelativePath) {
        Add-Result "pass" "files" $RelativePath "Required takeover file exists." $RelativePath
    } else {
        Add-Result "error" "files" $RelativePath "Required takeover file is missing." $RelativePath "Run init-agent-project.ps1 or copy the missing file from templates."
    }
}

foreach ($RelativePath in $RecommendedFiles) {
    if (Test-RelativePath $RelativePath) {
        Add-Result "pass" "files" $RelativePath "Recommended project document exists." $RelativePath
    } else {
        Add-Result "warning" "files" $RelativePath "Recommended project document is missing." $RelativePath "Create it when this topic becomes relevant."
    }
}

$AgentsText = Get-RelativeText "AGENTS.md"
if ($AgentsText) {
    if (Test-TextContains $AgentsText @("docs/00_AI_WORKBOOK.md", "docs\00_AI_WORKBOOK.md")) {
        Add-Result "pass" "agents" "workbook-reference" "AGENTS.md points agents to the AI workbook." "AGENTS.md"
    } else {
        Add-Result "warning" "agents" "workbook-reference" "AGENTS.md does not clearly reference docs/00_AI_WORKBOOK.md." "AGENTS.md" "Add the workbook to Required Reading."
    }

    if (Test-TextContains $AgentsText @("HANDOFF.md")) {
        Add-Result "pass" "agents" "handoff-reference" "AGENTS.md references HANDOFF.md." "AGENTS.md"
    } else {
        Add-Result "warning" "agents" "handoff-reference" "AGENTS.md does not clearly reference HANDOFF.md." "AGENTS.md" "Add HANDOFF.md to project state files."
    }

    if (Test-TextContains $AgentsText @("WORK_REPORT.md")) {
        Add-Result "pass" "agents" "report-reference" "AGENTS.md references WORK_REPORT.md." "AGENTS.md"
    } else {
        Add-Result "warning" "agents" "report-reference" "AGENTS.md does not clearly reference WORK_REPORT.md." "AGENTS.md" "Add WORK_REPORT.md to task completion requirements."
    }

    if (Test-TextContains $AgentsText @("PERMISSIONS_AND_SAFETY.md", "Permission And Safety", "Permission Boundaries")) {
        Add-Result "pass" "agents" "safety-reference" "AGENTS.md contains a safety or permission boundary entry." "AGENTS.md"
    } else {
        Add-Result "warning" "agents" "safety-reference" "AGENTS.md does not clearly reference safety and permission boundaries." "AGENTS.md" "Add PERMISSIONS_AND_SAFETY.md or a Permission And Safety Boundaries section."
    }
}

$WorkbookText = Get-RelativeText "docs\00_AI_WORKBOOK.md"
if ($WorkbookText) {
    $WorkbookChecks = @(
        @{ item = "takeover-preflight"; patterns = @("Takeover Preflight", "接管前") },
        @{ item = "permission-boundaries"; patterns = @("Permission Boundaries", "权限边界") },
        @{ item = "acceptance-gate"; patterns = @("Safety And Acceptance Gate", "验收门禁") },
        @{ item = "human-intervention"; patterns = @("Human Intervention", "人工介入") },
        @{ item = "environment-isolation"; patterns = @("Environment Isolation", "环境隔离") }
    )

    foreach ($Check in $WorkbookChecks) {
        if (Test-TextContains $WorkbookText $Check.patterns) {
            Add-Result "pass" "workbook" $Check.item "AI workbook contains this required operating rule." "docs/00_AI_WORKBOOK.md"
        } else {
            Add-Result "warning" "workbook" $Check.item "AI workbook is missing this operating rule." "docs/00_AI_WORKBOOK.md" "Update from templates/docs/00_AI_WORKBOOK.md."
        }
    }
}

if (Test-RelativePath "tasks.json") {
    try {
        $TasksJson = Get-Content -LiteralPath (Join-Path $Target "tasks.json") -Raw | ConvertFrom-Json
        Add-Result "pass" "tasks" "json" "tasks.json is valid JSON." "tasks.json"

        if ($null -eq $TasksJson.tasks) {
            Add-Result "error" "tasks" "tasks-array" "tasks.json does not contain a tasks array." "tasks.json" "Use specification/TASKS_TEMPLATE.json as the shape."
        } else {
            $Tasks = @($TasksJson.tasks)
            if ($Tasks.Count -eq 0) {
                Add-Result "warning" "tasks" "task-count" "tasks.json contains no tasks." "tasks.json" "Add at least one small, verifiable takeover task."
            } else {
                Add-Result "pass" "tasks" "task-count" "tasks.json contains $($Tasks.Count) task(s)." "tasks.json"
            }

            $RequiredTaskFields = @(
                "id",
                "title",
                "description",
                "status",
                "acceptance",
                "verify",
                "permission_level",
                "environment",
                "human_intervention",
                "verification_evidence",
                "acceptance_gate",
                "commit"
            )

            for ($Index = 0; $Index -lt $Tasks.Count; $Index++) {
                $Task = $Tasks[$Index]
                $Names = @($Task.PSObject.Properties.Name)
                foreach ($Field in $RequiredTaskFields) {
                    if ($Names -contains $Field) {
                        Add-Result "pass" "tasks" "task[$Index].$Field" "Task field exists." "tasks.json"
                    } else {
                        Add-Result "warning" "tasks" "task[$Index].$Field" "Task field is missing." "tasks.json" "Add this field so future agents can evaluate readiness consistently."
                    }
                }

                # Check runtime fields format if present
                if ($Names -contains "completed_at") {
                    $CompletedAt = $Task.completed_at
                    if ($CompletedAt -match '^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}') {
                        Add-Result "pass" "tasks" "task[$Index].completed_at" "completed_at has valid ISO 8601 format." "tasks.json"
                    } else {
                        Add-Result "warning" "tasks" "task[$Index].completed_at" "completed_at does not match ISO 8601 format." "tasks.json" "Use ISO 8601 format: YYYY-MM-DDTHH:MM:SS."
                    }
                }
            }

            # Optional: Full JSON Schema validation if external tool is available
            $SchemaPath = Join-Path $Target "AI-Coding-Takeover-SOP\specification\tasks.schema.json"
            if (Test-Path -LiteralPath $SchemaPath) {
                Add-Result "info" "tasks" "schema" "tasks.schema.json found. For full schema validation, use an external JSON Schema validator (e.g., ajv, jsonschema)." "tasks.json" "Run: npx ajv validate -s specification/tasks.schema.json -d tasks.json"
            }
        }
    } catch {
        Add-Result "error" "tasks" "json" "tasks.json is not valid JSON: $($_.Exception.Message)" "tasks.json" "Fix JSON syntax before AI takeover."
    }
}

$GitDir = Join-Path $Target ".git"
$IsGitRepo = Test-Path -LiteralPath $GitDir
if ($IsGitRepo) {
    Add-Result "pass" "git" "repository" "Target project has a .git directory." ".git"
    try {
        $Status = git -C $Target status --short 2>$null
        if ($LASTEXITCODE -ne 0) {
            Add-Result "warning" "git" "status" "git status failed." "" "Check Git installation and repository health."
        } elseif ($Status) {
            Add-Result "warning" "git" "working-tree" "Working tree has uncommitted changes." "" "Review git status before editing; do not overwrite existing work."
        } else {
            Add-Result "pass" "git" "working-tree" "Working tree is clean." ""
        }

        git -C $Target rev-parse --verify HEAD *> $null
        if ($LASTEXITCODE -eq 0) {
            Add-Result "pass" "git" "head" "Repository has at least one commit." ""
        } else {
            Add-Result "warning" "git" "head" "Repository has no commit yet." "" "Create an initial commit after reviewing generated takeover files."
        }
    } catch {
        Add-Result "warning" "git" "command" "Git command failed: $($_.Exception.Message)" "" "Check Git installation and repository health."
    }
} else {
    Add-Result "warning" "git" "repository" "Target project is not a Git repository." ".git" "Run init-agent-project.ps1 -InitGit or initialize Git before long-running AI work."
}

$PackageRoot = Join-Path $Target "AI-Coding-Takeover-SOP"
$PackageExists = Test-Path -LiteralPath $PackageRoot
$PackageSafetySpec = Join-Path $PackageRoot "specification\PERMISSIONS_AND_SAFETY.md"
$LocalSafetySpec = Join-Path $Target "specification\PERMISSIONS_AND_SAFETY.md"

if ($PackageExists) {
    Add-Result "pass" "package" "package-root" "Full SOP package exists in target project." "AI-Coding-Takeover-SOP"
} elseif ($RequirePackage) {
    Add-Result "error" "package" "package-root" "Full SOP package is required but missing." "AI-Coding-Takeover-SOP" "Re-run init-agent-project.ps1 with -CopyPackage."
} else {
    Add-Result "warning" "package" "package-root" "Full SOP package is not copied into the target project." "AI-Coding-Takeover-SOP" "This is acceptable if the parent workspace keeps the SOP package available."
}

if ((Test-Path -LiteralPath $PackageSafetySpec) -or (Test-Path -LiteralPath $LocalSafetySpec)) {
    Add-Result "pass" "package" "safety-spec" "Permissions and safety specification is available." "PERMISSIONS_AND_SAFETY.md"
} elseif ($RequirePackage) {
    Add-Result "error" "package" "safety-spec" "Permissions and safety specification is missing." "PERMISSIONS_AND_SAFETY.md" "Copy AI-Coding-Takeover-SOP/specification/PERMISSIONS_AND_SAFETY.md into the project."
} else {
    Add-Result "warning" "package" "safety-spec" "Permissions and safety specification is not available inside the target project." "PERMISSIONS_AND_SAFETY.md" "Copy the full SOP package or add a local specification reference."
}

if ($PackageExists) {
    $PackageChecks = @(
        "README.zh-CN.md",
        "USAGE.zh-CN.md",
        "EVOLUTION.md",
        "VERSION.md",
        "scripts\init-agent-project.ps1",
        "skills\README.md"
    )

    foreach ($RelativePath in $PackageChecks) {
        $Path = Join-Path $PackageRoot $RelativePath
        if (Test-Path -LiteralPath $Path) {
            Add-Result "pass" "package" $RelativePath "SOP package file exists." "AI-Coding-Takeover-SOP\$RelativePath"
        } else {
            Add-Result "warning" "package" $RelativePath "SOP package file is missing." "AI-Coding-Takeover-SOP\$RelativePath" "Refresh the copied SOP package from the source package."
        }
    }
}

if (Test-RelativePath "WORK_REPORT.md") {
    $ReportText = Get-RelativeText "WORK_REPORT.md"
    if (Test-TextContains $ReportText @("Verification Log", "验证")) {
        Add-Result "pass" "reporting" "verification-log" "WORK_REPORT.md has a verification section." "WORK_REPORT.md"
    } else {
        Add-Result "warning" "reporting" "verification-log" "WORK_REPORT.md does not clearly include a verification section." "WORK_REPORT.md" "Refresh from templates/WORK_REPORT.md."
    }

    if (Test-TextContains $ReportText @("Safety / Permission Audit", "权限审计")) {
        Add-Result "pass" "reporting" "safety-audit" "WORK_REPORT.md has a safety/permission audit section." "WORK_REPORT.md"
    } else {
        Add-Result "warning" "reporting" "safety-audit" "WORK_REPORT.md does not clearly include a safety/permission audit section." "WORK_REPORT.md" "Refresh from templates/WORK_REPORT.md."
    }
}

if (Test-RelativePath "HANDOFF.md") {
    $HandoffText = Get-RelativeText "HANDOFF.md"
    if (Test-TextContains $HandoffText @("Next Recommended Step", "下一步")) {
        Add-Result "pass" "handoff" "next-step" "HANDOFF.md has a next-step field." "HANDOFF.md"
    } else {
        Add-Result "warning" "handoff" "next-step" "HANDOFF.md does not clearly include a next-step field." "HANDOFF.md" "Refresh from templates/HANDOFF.md."
    }

    if (Test-TextContains $HandoffText @("Verification State", "验证")) {
        Add-Result "pass" "handoff" "verification-state" "HANDOFF.md has a verification state field." "HANDOFF.md"
    } else {
        Add-Result "warning" "handoff" "verification-state" "HANDOFF.md does not clearly include verification state." "HANDOFF.md" "Refresh from templates/HANDOFF.md."
    }
}

if ($IsGitRepo) {
    try {
        $TrackedSensitiveFiles = git -C $Target ls-files 2>$null | Where-Object {
            $_ -match '(^|/)\.env($|\.)' -or
            $_ -match '\.pem$' -or
            $_ -match '\.key$' -or
            $_ -match '(^|/)id_rsa$'
        }

        if ($TrackedSensitiveFiles) {
            Add-Result "error" "security" "tracked-sensitive-files" "Potential sensitive files are tracked by Git." "" "Remove secrets from Git and rotate exposed credentials."
        } else {
            Add-Result "pass" "security" "tracked-sensitive-files" "No common sensitive root patterns were found in tracked Git files." ""
        }
    } catch {
        Add-Result "warning" "security" "tracked-sensitive-files" "Could not inspect tracked sensitive files: $($_.Exception.Message)" "" "Run git ls-files manually before takeover."
    }
}

$RootEnv = Join-Path $Target ".env"
if (Test-Path -LiteralPath $RootEnv) {
    Add-Result "warning" "security" ".env" "Root .env file exists." ".env" "Ensure it is untracked and do not expose its contents to AI prompts or logs."
} else {
    Add-Result "pass" "security" ".env" "No root .env file found." ".env"
}

$PassCount = @($Results | Where-Object { $_.level -eq "pass" }).Count
$WarningCount = @($Results | Where-Object { $_.level -eq "warning" }).Count
$ErrorCount = @($Results | Where-Object { $_.level -eq "error" }).Count

if ($ErrorCount -gt 0) {
    $Status = "not_ready"
} elseif ($WarningCount -gt 0) {
    $Status = "ready_with_warnings"
} else {
    $Status = "ready"
}

$Payload = [pscustomobject]@{
    target = $Target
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
    Write-HumanReport $Target $Status $PassCount $WarningCount $ErrorCount
}

if ($ErrorCount -gt 0) {
    exit 1
}

if ($FailOnWarning -and $WarningCount -gt 0) {
    exit 1
}

exit 0
