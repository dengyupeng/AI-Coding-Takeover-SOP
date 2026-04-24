param(
    [Parameter(Mandatory=$true)]
    [string]$WorkspacePath,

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
        [string]$TargetPath,
        [string]$Status,
        [int]$PassCount,
        [int]$WarningCount,
        [int]$ErrorCount
    )

    Write-Host "Workspace takeover readiness check"
    Write-Host "Workspace: $TargetPath"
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

function Finalize-And-Exit {
    param([string]$ResolvedWorkspace)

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
        workspace = $ResolvedWorkspace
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
        Write-HumanReport $ResolvedWorkspace $Status $PassCount $WarningCount $ErrorCount
    }

    if ($ErrorCount -gt 0) {
        exit 1
    }

    if ($FailOnWarning -and $WarningCount -gt 0) {
        exit 1
    }

    exit 0
}

function Has-Property {
    param(
        [Parameter(Mandatory=$true)][object]$Object,
        [Parameter(Mandatory=$true)][string]$Name
    )

    return @($Object.PSObject.Properties.Name) -contains $Name
}

function Get-TrimmedValue {
    param([object]$Value)

    if ($null -eq $Value) {
        return ""
    }

    return "$Value".Trim()
}

function Resolve-ConfiguredPath {
    param(
        [Parameter(Mandatory=$true)][string]$BasePath,
        [Parameter(Mandatory=$true)][string]$ConfiguredPath
    )

    if ([System.IO.Path]::IsPathRooted($ConfiguredPath)) {
        return [System.IO.Path]::GetFullPath($ConfiguredPath)
    }

    return [System.IO.Path]::GetFullPath((Join-Path $BasePath $ConfiguredPath))
}

function Test-GitRepository {
    param([Parameter(Mandatory=$true)][string]$Path)

    try {
        $TopLevel = (& git -C $Path rev-parse --show-toplevel 2>$null | Select-Object -First 1)
        if ($LASTEXITCODE -eq 0 -and $TopLevel) {
            $ResolvedPath = [System.IO.Path]::GetFullPath($Path).TrimEnd('\', '/')
            $ResolvedTopLevel = [System.IO.Path]::GetFullPath("$TopLevel".Trim()).TrimEnd('\', '/')
            return $ResolvedTopLevel.Equals($ResolvedPath, [System.StringComparison]::OrdinalIgnoreCase)
        }
    } catch {}

    return Test-Path -LiteralPath (Join-Path $Path ".git")
}

function Get-GitConfigValue {
    param(
        [Parameter(Mandatory=$true)][string]$Path,
        [Parameter(Mandatory=$true)][string[]]$Arguments
    )

    try {
        $Value = (& git -C $Path @Arguments 2>$null | Select-Object -First 1)
        if ($LASTEXITCODE -eq 0 -and $Value) {
            return "$Value".Trim()
        }
    } catch {}

    return ""
}

if (!(Test-Path -LiteralPath $WorkspacePath)) {
    Add-Result "error" "workspace" "path" "Workspace path does not exist." $WorkspacePath "Create the workspace directory or pass the correct -WorkspacePath."
    Finalize-And-Exit $WorkspacePath
}

$WorkspaceRoot = (Resolve-Path -LiteralPath $WorkspacePath).Path
$ConfigPath = Join-Path $WorkspaceRoot "workspace.config.json"

if (!(Test-Path -LiteralPath $ConfigPath)) {
    Add-Result "error" "config" "exists" "workspace.config.json is missing." "workspace.config.json" "Run init-agent-workspace.ps1 first, then edit workspace.config.json."
    Finalize-And-Exit $WorkspaceRoot
}

try {
    $Config = Get-Content -LiteralPath $ConfigPath -Raw | ConvertFrom-Json
    Add-Result "pass" "config" "json" "workspace.config.json is valid JSON." "workspace.config.json"
} catch {
    Add-Result "error" "config" "json" "workspace.config.json is invalid JSON: $($_.Exception.Message)" "workspace.config.json" "Fix JSON syntax before running workspace takeover."
    Finalize-And-Exit $WorkspaceRoot
}

$SupportedModes = @("single_project", "multi_project_independent", "multi_project_systems")

if (Has-Property $Config "schema_version") {
    if ("$($Config.schema_version)" -eq "1") {
        Add-Result "pass" "config" "schema_version" "Config schema version is 1." "workspace.config.json"
    } else {
        Add-Result "warning" "config" "schema_version" "Unsupported schema_version '$($Config.schema_version)'." "workspace.config.json" "Update the package or migrate workspace.config.json to schema version 1."
    }
} else {
    Add-Result "error" "config" "schema_version" "workspace.config.json is missing schema_version." "workspace.config.json" "Add schema_version to the config root."
}

$WorkspaceName = ""
if (Has-Property $Config "workspace_name") {
    $WorkspaceName = Get-TrimmedValue $Config.workspace_name
}
if ($WorkspaceName) {
    Add-Result "pass" "config" "workspace_name" "Workspace name is '$WorkspaceName'." "workspace.config.json"
} else {
    Add-Result "warning" "config" "workspace_name" "workspace_name is empty." "workspace.config.json" "Fill workspace_name so future agents can identify the workspace quickly."
}

$ConfiguredRootPath = ""
if (Has-Property $Config "root_path") {
    $ConfiguredRootPath = Get-TrimmedValue $Config.root_path
}

if ($ConfiguredRootPath) {
    $ResolvedConfiguredRoot = Resolve-ConfiguredPath $WorkspaceRoot $ConfiguredRootPath
    if ($ResolvedConfiguredRoot -eq $WorkspaceRoot) {
        Add-Result "pass" "config" "root_path" "root_path matches the current workspace path." "workspace.config.json"
    } else {
        Add-Result "warning" "config" "root_path" "root_path does not match the current workspace path." "workspace.config.json" "Update root_path after moving or copying the workspace."
    }
} else {
    Add-Result "warning" "config" "root_path" "root_path is empty." "workspace.config.json" "Set root_path to the current workspace root."
}

$WorkspaceMode = ""
if (Has-Property $Config "workspace_mode") {
    $WorkspaceMode = Get-TrimmedValue $Config.workspace_mode
}

if ($SupportedModes -contains $WorkspaceMode) {
    Add-Result "pass" "config" "workspace_mode" "workspace_mode is '$WorkspaceMode'." "workspace.config.json"
} else {
    Add-Result "error" "config" "workspace_mode" "workspace_mode must be one of: $($SupportedModes -join ', ')." "workspace.config.json" "Set workspace_mode before running workspace takeover."
}

$WorkspaceLayer = $null
$WorkspaceLayerEnabled = $false
$AgentsRequired = $false
$ProjectMapRequired = $false
$SystemsDirRequired = $false
$WorkspaceGitRequired = $false

if ((Has-Property $Config "workspace_layer") -and $null -ne $Config.workspace_layer) {
    $WorkspaceLayer = $Config.workspace_layer
    Add-Result "pass" "config" "workspace_layer" "workspace_layer section exists." "workspace.config.json"
} else {
    Add-Result "error" "config" "workspace_layer" "workspace_layer section is missing." "workspace.config.json" "Add workspace_layer settings to the config."
}

if ($WorkspaceLayer) {
    foreach ($Field in @("enabled", "agents_required", "project_map_required", "systems_dir_required", "git_repo")) {
        if (Has-Property $WorkspaceLayer $Field) {
            Add-Result "pass" "config" "workspace_layer.$Field" "workspace_layer.$Field is set." "workspace.config.json"
        } else {
            Add-Result "error" "config" "workspace_layer.$Field" "workspace_layer.$Field is missing." "workspace.config.json" "Add this boolean field to workspace_layer."
        }
    }

    if (Has-Property $WorkspaceLayer "enabled") { $WorkspaceLayerEnabled = [bool]$WorkspaceLayer.enabled }
    if (Has-Property $WorkspaceLayer "agents_required") { $AgentsRequired = [bool]$WorkspaceLayer.agents_required }
    if (Has-Property $WorkspaceLayer "project_map_required") { $ProjectMapRequired = [bool]$WorkspaceLayer.project_map_required }
    if (Has-Property $WorkspaceLayer "systems_dir_required") { $SystemsDirRequired = [bool]$WorkspaceLayer.systems_dir_required }
    if (Has-Property $WorkspaceLayer "git_repo") { $WorkspaceGitRequired = [bool]$WorkspaceLayer.git_repo }

    if (!$WorkspaceLayerEnabled -and ($AgentsRequired -or $ProjectMapRequired -or $SystemsDirRequired)) {
        Add-Result "error" "config" "workspace_layer.enabled" "workspace_layer.enabled is false while required workspace files are enabled." "workspace.config.json" "Set workspace_layer.enabled to true or turn off the required workspace-layer flags."
    }

    switch ($WorkspaceMode) {
        "single_project" {
            if ($SystemsDirRequired) {
                Add-Result "warning" "config" "workspace_mode.single_project" "single_project mode usually does not require docs/systems/." "workspace.config.json" "Turn off systems_dir_required unless this root is acting as a true workspace."
            }
        }
        "multi_project_independent" {
            if (!$WorkspaceLayerEnabled) {
                Add-Result "error" "config" "workspace_mode.multi_project_independent" "multi_project_independent mode requires workspace_layer.enabled = true." "workspace.config.json" "Enable workspace_layer for multi-project routing."
            }
            if (!$ProjectMapRequired) {
                Add-Result "error" "config" "workspace_mode.multi_project_independent" "multi_project_independent mode requires project_map_required = true." "workspace.config.json" "Require docs/WORKSPACE_PROJECT_MAP.md for multi-project routing."
            }
        }
        "multi_project_systems" {
            if (!$WorkspaceLayerEnabled) {
                Add-Result "error" "config" "workspace_mode.multi_project_systems" "multi_project_systems mode requires workspace_layer.enabled = true." "workspace.config.json" "Enable workspace_layer for system-level routing."
            }
            if (!$AgentsRequired) {
                Add-Result "error" "config" "workspace_mode.multi_project_systems" "multi_project_systems mode requires agents_required = true." "workspace.config.json" "Require a workspace AGENTS.md entrypoint."
            }
            if (!$ProjectMapRequired) {
                Add-Result "error" "config" "workspace_mode.multi_project_systems" "multi_project_systems mode requires project_map_required = true." "workspace.config.json" "Require docs/WORKSPACE_PROJECT_MAP.md for system routing."
            }
            if (!$SystemsDirRequired) {
                Add-Result "error" "config" "workspace_mode.multi_project_systems" "multi_project_systems mode requires systems_dir_required = true." "workspace.config.json" "Require docs/systems/ when repos declare shared systems."
            }
        }
    }
}

$WorkspaceAgentsPath = Join-Path $WorkspaceRoot "AGENTS.md"
$ProjectMapPath = Join-Path $WorkspaceRoot "docs\WORKSPACE_PROJECT_MAP.md"
$SystemsDirPath = Join-Path $WorkspaceRoot "docs\systems"

if ($AgentsRequired) {
    if (Test-Path -LiteralPath $WorkspaceAgentsPath) {
        Add-Result "pass" "workspace" "AGENTS.md" "Required workspace AGENTS.md exists." "AGENTS.md"
    } else {
        Add-Result "error" "workspace" "AGENTS.md" "Required workspace AGENTS.md is missing." "AGENTS.md" "Create it from templates/WORKSPACE_AGENTS.md or rerun init-agent-workspace."
    }
} elseif (Test-Path -LiteralPath $WorkspaceAgentsPath) {
    Add-Result "pass" "workspace" "AGENTS.md" "Workspace AGENTS.md exists." "AGENTS.md"
}

if ($ProjectMapRequired) {
    if (Test-Path -LiteralPath $ProjectMapPath) {
        Add-Result "pass" "workspace" "WORKSPACE_PROJECT_MAP.md" "Required workspace project map exists." "docs/WORKSPACE_PROJECT_MAP.md"
    } else {
        Add-Result "error" "workspace" "WORKSPACE_PROJECT_MAP.md" "Required workspace project map is missing." "docs/WORKSPACE_PROJECT_MAP.md" "Create it from templates/workspace/docs/WORKSPACE_PROJECT_MAP.md or rerun init-agent-workspace."
    }
} elseif (Test-Path -LiteralPath $ProjectMapPath) {
    Add-Result "pass" "workspace" "WORKSPACE_PROJECT_MAP.md" "Workspace project map exists." "docs/WORKSPACE_PROJECT_MAP.md"
}

if ($SystemsDirRequired) {
    if (Test-Path -LiteralPath $SystemsDirPath) {
        Add-Result "pass" "workspace" "docs/systems" "Required docs/systems directory exists." "docs/systems"
    } else {
        Add-Result "error" "workspace" "docs/systems" "Required docs/systems directory is missing." "docs/systems" "Create docs/systems or rerun init-agent-workspace with systems enabled."
    }
} elseif (Test-Path -LiteralPath $SystemsDirPath) {
    Add-Result "pass" "workspace" "docs/systems" "docs/systems directory exists." "docs/systems"
}

if ($WorkspaceGitRequired) {
    if (Test-GitRepository $WorkspaceRoot) {
        Add-Result "pass" "workspace" "git" "Workspace root is a Git repository as required." ".git"
    } else {
        Add-Result "error" "workspace" "git" "Workspace root is expected to be a Git repository but is not." ".git" "Run init-agent-workspace -InitGit or initialize Git manually."
    }
} elseif (Test-GitRepository $WorkspaceRoot) {
    Add-Result "warning" "workspace" "git" "Workspace root is a Git repository even though git_repo is false." ".git" "Keep this only if you intentionally track workspace-level routing docs."
}

$ProjectLikeDocs = @(
    "00_AI_WORKBOOK.md",
    "01_PRODUCT_SPEC.md",
    "02_REQUIREMENTS.md",
    "03_TECH_DESIGN.md",
    "04_API_SPEC.md",
    "05_DATA_MODEL.md",
    "06_PROGRESS.md",
    "07_CHANGELOG.md",
    "08_TECH_NOTES.md",
    "09_DEPLOY_GUIDE.md",
    "10_GIT_WORKFLOW.md"
) | Where-Object {
    Test-Path -LiteralPath (Join-Path $WorkspaceRoot "docs\$_")
}

if ($WorkspaceMode -ne "single_project" -and $ProjectLikeDocs.Count -gt 0) {
    Add-Result "warning" "workspace" "project-docs-at-root" "Project-level docs/00-10 files exist at the workspace root." ("docs\" + ($ProjectLikeDocs -join ", docs\")) "Move project-level docs into the correct repo if this root is only a workspace."
} else {
    Add-Result "pass" "workspace" "project-docs-at-root" "No unexpected project-level docs were found at the workspace root for this mode." "docs"
}

$GitProfiles = $null
$GitProfileNames = @()
if ((Has-Property $Config "git_profiles") -and $null -ne $Config.git_profiles) {
    $GitProfiles = $Config.git_profiles
    $GitProfileNames = @($GitProfiles.PSObject.Properties.Name)
    if ($GitProfileNames.Count -gt 0) {
        Add-Result "pass" "config" "git_profiles" "git_profiles contains $($GitProfileNames.Count) profile(s)." "workspace.config.json"
    } else {
        Add-Result "warning" "config" "git_profiles" "git_profiles is empty." "workspace.config.json" "Add reusable repo-local Git identities before onboarding multiple repos."
    }
} else {
    Add-Result "warning" "config" "git_profiles" "git_profiles section is missing or empty." "workspace.config.json" "Add reusable repo-local Git identities before onboarding multiple repos."
}

foreach ($ProfileName in $GitProfileNames) {
    $Profile = $GitProfiles.$ProfileName
    $ProfileNameValue = ""
    $ProfileEmailValue = ""
    if (Has-Property $Profile "name") { $ProfileNameValue = Get-TrimmedValue $Profile.name }
    if (Has-Property $Profile "email") { $ProfileEmailValue = Get-TrimmedValue $Profile.email }

    if ($ProfileNameValue -and $ProfileEmailValue) {
        Add-Result "pass" "git_profiles" $ProfileName "Git profile '$ProfileName' has name and email." "workspace.config.json"
    } else {
        Add-Result "warning" "git_profiles" $ProfileName "Git profile '$ProfileName' is missing name or email." "workspace.config.json" "Fill both name and email for each reusable Git profile."
    }
}

$Repos = @()
if (Has-Property $Config "repos") {
    if ($null -eq $Config.repos) {
        $Repos = @()
    } else {
        $Repos = @($Config.repos)
    }
    Add-Result "pass" "config" "repos" "repos array is present." "workspace.config.json"
} else {
    Add-Result "error" "config" "repos" "repos array is missing." "workspace.config.json" "Add repos, even if the array is empty for now."
}

if ($WorkspaceMode -like "multi_project_*" -and $Repos.Count -eq 0) {
    Add-Result "warning" "repos" "count" "No repos are configured for a multi-project workspace." "workspace.config.json" "Add repo entries before relying on workspace-level routing."
} elseif ($WorkspaceMode -eq "single_project" -and $Repos.Count -eq 0) {
    Add-Result "warning" "repos" "count" "No repo entries are configured." "workspace.config.json" "Add the single target repo if you want config-driven readiness and future takeover packs."
} else {
    Add-Result "pass" "repos" "count" "workspace.config.json contains $($Repos.Count) repo entry(s)." "workspace.config.json"
}

$ReferencedSystems = New-Object 'System.Collections.Generic.HashSet[string]'
$GitCommandAvailable = $null -ne (Get-Command git -ErrorAction SilentlyContinue)

for ($Index = 0; $Index -lt $Repos.Count; $Index++) {
    $Repo = $Repos[$Index]
    $RepoName = ""
    $RepoPath = ""
    $RepoSystem = ""
    $RepoGitRepo = $false
    $RepoHasGitRepoField = $false
    $RepoGitProfile = ""
    $RepoTakeoverEnabled = $false
    $RepoHasTakeoverField = $false

    if (Has-Property $Repo "name") { $RepoName = Get-TrimmedValue $Repo.name }
    if (Has-Property $Repo "path") { $RepoPath = Get-TrimmedValue $Repo.path }
    if (Has-Property $Repo "system") { $RepoSystem = Get-TrimmedValue $Repo.system }
    if (Has-Property $Repo "git_repo") { $RepoGitRepo = [bool]$Repo.git_repo; $RepoHasGitRepoField = $true }
    if (Has-Property $Repo "git_profile") { $RepoGitProfile = Get-TrimmedValue $Repo.git_profile }
    if (Has-Property $Repo "takeover_enabled") { $RepoTakeoverEnabled = [bool]$Repo.takeover_enabled; $RepoHasTakeoverField = $true }

    $RepoLabel = if ($RepoName) { $RepoName } else { "repo[$Index]" }

    if ($RepoName) {
        Add-Result "pass" "repos" "$RepoLabel.name" "Repo entry has a name." "workspace.config.json"
    } else {
        Add-Result "error" "repos" "$RepoLabel.name" "Repo entry is missing name." "workspace.config.json" "Fill repos[$Index].name."
    }

    if ($RepoPath) {
        Add-Result "pass" "repos" "$RepoLabel.path" "Repo entry has a path." "workspace.config.json"
    } else {
        Add-Result "error" "repos" "$RepoLabel.path" "Repo entry is missing path." "workspace.config.json" "Fill repos[$Index].path."
        continue
    }

    $ResolvedRepoPath = Resolve-ConfiguredPath $WorkspaceRoot $RepoPath
    if (Test-Path -LiteralPath $ResolvedRepoPath) {
        Add-Result "pass" "repos" "$RepoLabel.exists" "Repo path exists." $ResolvedRepoPath
    } else {
        Add-Result "error" "repos" "$RepoLabel.exists" "Repo path does not exist." $ResolvedRepoPath "Fix repos[$Index].path or create the missing repo directory."
        continue
    }

    if (!$ResolvedRepoPath.StartsWith($WorkspaceRoot, [System.StringComparison]::OrdinalIgnoreCase)) {
        Add-Result "warning" "repos" "$RepoLabel.scope" "Repo path points outside the workspace root." $ResolvedRepoPath "Keep this only if the workspace intentionally routes to an external repo."
    }

    if (!$RepoHasGitRepoField) {
        Add-Result "warning" "repos" "$RepoLabel.git_repo" "git_repo is missing." "workspace.config.json" "Set git_repo to true or false for each repo."
    }

    if ($RepoGitRepo) {
        if (Test-GitRepository $ResolvedRepoPath) {
            Add-Result "pass" "repos" "$RepoLabel.git" "Repo is a Git repository." $ResolvedRepoPath
        } else {
            Add-Result "error" "repos" "$RepoLabel.git" "Repo is expected to be a Git repository but is not." $ResolvedRepoPath "Initialize Git or set git_repo to false."
        }

        if ($RepoGitProfile) {
            if ($GitProfileNames -contains $RepoGitProfile) {
                Add-Result "pass" "repos" "$RepoLabel.git_profile" "Repo references known Git profile '$RepoGitProfile'." "workspace.config.json"
            } else {
                Add-Result "error" "repos" "$RepoLabel.git_profile" "Repo references unknown Git profile '$RepoGitProfile'." "workspace.config.json" "Add the missing profile to git_profiles or change repos[$Index].git_profile."
            }
        } else {
            Add-Result "warning" "repos" "$RepoLabel.git_profile" "Repo does not declare a git_profile." "workspace.config.json" "Assign a Git profile so repo-local identity can be checked before commit."
        }

        if ($RepoGitProfile -and ($GitProfileNames -contains $RepoGitProfile) -and $GitCommandAvailable -and (Test-GitRepository $ResolvedRepoPath)) {
            $ExpectedProfile = $GitProfiles.$RepoGitProfile
            $ExpectedName = Get-TrimmedValue $ExpectedProfile.name
            $ExpectedEmail = Get-TrimmedValue $ExpectedProfile.email
            $LocalName = Get-GitConfigValue $ResolvedRepoPath @("config", "--local", "user.name")
            $LocalEmail = Get-GitConfigValue $ResolvedRepoPath @("config", "--local", "user.email")

            if (!$LocalName -and !$LocalEmail) {
                Add-Result "warning" "repos" "$RepoLabel.git_identity" "Repo-local Git identity is not configured." $ResolvedRepoPath "Run git config user.name/user.email in the repo to match workspace.config.json."
            } elseif (($ExpectedName -and $LocalName -ne $ExpectedName) -or ($ExpectedEmail -and $LocalEmail -ne $ExpectedEmail)) {
                Add-Result "warning" "repos" "$RepoLabel.git_identity" "Repo-local Git identity does not match the configured profile." $ResolvedRepoPath "Align repo-local git config with workspace.config.json before commit."
            } else {
                Add-Result "pass" "repos" "$RepoLabel.git_identity" "Repo-local Git identity matches the configured profile." $ResolvedRepoPath
            }
        } elseif ($RepoGitProfile -and ($GitProfileNames -contains $RepoGitProfile) -and !$GitCommandAvailable) {
            Add-Result "warning" "repos" "$RepoLabel.git_identity" "git command is unavailable; skipped repo-local identity check." $ResolvedRepoPath "Run this check in an environment with git installed."
        }
    } elseif ($RepoGitProfile) {
        Add-Result "warning" "repos" "$RepoLabel.git_profile" "Repo declares git_profile '$RepoGitProfile' while git_repo is false." "workspace.config.json" "Either turn git_repo on or remove the unused git_profile."
    }

    if (!$RepoHasTakeoverField) {
        Add-Result "warning" "repos" "$RepoLabel.takeover_enabled" "takeover_enabled is missing." "workspace.config.json" "Set takeover_enabled so future agents know whether this repo is already onboarded."
    } elseif ($RepoTakeoverEnabled) {
        $RepoAgentsPath = Join-Path $ResolvedRepoPath "AGENTS.md"
        $RepoWorkbookPath = Join-Path $ResolvedRepoPath "docs\00_AI_WORKBOOK.md"

        if (Test-Path -LiteralPath $RepoAgentsPath) {
            Add-Result "pass" "repos" "$RepoLabel.takeover_agents" "Takeover-enabled repo has AGENTS.md." $RepoAgentsPath
        } else {
            Add-Result "warning" "repos" "$RepoLabel.takeover_agents" "Takeover-enabled repo is missing AGENTS.md." $RepoAgentsPath "Initialize takeover files inside this repo before delegating project work."
        }

        if (Test-Path -LiteralPath $RepoWorkbookPath) {
            Add-Result "pass" "repos" "$RepoLabel.takeover_workbook" "Takeover-enabled repo has docs/00_AI_WORKBOOK.md." $RepoWorkbookPath
        } else {
            Add-Result "warning" "repos" "$RepoLabel.takeover_workbook" "Takeover-enabled repo is missing docs/00_AI_WORKBOOK.md." $RepoWorkbookPath "Initialize project docs or copy the workbook template into this repo."
        }
    }

    if ($RepoSystem) {
        $null = $ReferencedSystems.Add($RepoSystem)
        Add-Result "pass" "repos" "$RepoLabel.system" "Repo is linked to system '$RepoSystem'." "workspace.config.json"
    }
}

if ($WorkspaceMode -eq "multi_project_systems" -and $Repos.Count -lt 2) {
    Add-Result "warning" "repos" "count" "multi_project_systems mode usually expects at least two repos." "workspace.config.json" "Confirm that this workspace really needs system-level routing."
}

$SystemNames = @($ReferencedSystems)
if ($SystemNames.Count -gt 0) {
    if (!$SystemsDirRequired) {
        Add-Result "error" "systems" "config" "Repos reference system names but workspace_layer.systems_dir_required is false." "workspace.config.json" "Turn on systems_dir_required when any repo belongs to a shared system."
    }

    foreach ($SystemName in $SystemNames) {
        $SystemDocPath = Join-Path $WorkspaceRoot "docs\systems\$SystemName.md"
        if (Test-Path -LiteralPath $SystemDocPath) {
            Add-Result "pass" "systems" $SystemName "System relation doc exists." $SystemDocPath
        } else {
            Add-Result "error" "systems" $SystemName "System relation doc is missing." $SystemDocPath "Create docs/systems/$SystemName.md from SYSTEM_RELATION_TEMPLATE.md."
        }
    }
} else {
    Add-Result "pass" "systems" "references" "No cross-repo systems are declared in workspace.config.json." "workspace.config.json"
}

Finalize-And-Exit $WorkspaceRoot
