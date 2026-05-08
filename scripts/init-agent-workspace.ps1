param(
    [Parameter(Mandatory=$true)]
    [string]$WorkspacePath,

    [ValidateSet("single_project", "multi_project_independent", "multi_project_systems")]
    [string]$WorkspaceMode = "multi_project_independent",

    [switch]$CreateWorkspaceAgents,
    [switch]$CreateSystemsDir,
    [switch]$InitGit,
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$PackageRoot = Resolve-Path (Join-Path $ScriptDir "..")
$Templates = Join-Path $PackageRoot "templates"
$WorkspaceTemplates = Join-Path $Templates "workspace"

function Get-ResolvedWorkspacePath($Path) {
    if (Test-Path -LiteralPath $Path) {
        return (Resolve-Path -LiteralPath $Path).Path
    }
    return [System.IO.Path]::GetFullPath($Path)
}

function Get-PreferredGitValue([string[]]$Arguments, [string]$Fallback) {
    try {
        $Value = (& git @Arguments 2>$null | Select-Object -First 1)
        if ($LASTEXITCODE -eq 0 -and $Value) {
            return "$Value".Trim()
        }
    } catch {}
    return $Fallback
}

$Workspace = Get-ResolvedWorkspacePath $WorkspacePath
$WorkspaceName = Split-Path $Workspace -Leaf

$ShouldCreateWorkspaceAgents = $CreateWorkspaceAgents -or ($WorkspaceMode -eq "multi_project_systems")
$ShouldCreateSystemsDir = $CreateSystemsDir -or ($WorkspaceMode -eq "multi_project_systems")
$ShouldCreateProjectMap = ($WorkspaceMode -ne "single_project") -or $ShouldCreateWorkspaceAgents -or $ShouldCreateSystemsDir
$WorkspaceLayerEnabled = $ShouldCreateProjectMap -or $ShouldCreateWorkspaceAgents -or $ShouldCreateSystemsDir

if ($WorkspaceMode -eq "single_project" -and ($CreateWorkspaceAgents -or $CreateSystemsDir)) {
    Write-Host "single_project mode usually does not need workspace-layer files; creating explicitly requested files anyway."
}

if (!(Test-Path -LiteralPath $WorkspacePath)) {
    if ($DryRun) {
        Write-Host "[dry-run] Would create workspace directory $Workspace"
    } else {
        New-Item -ItemType Directory -Path $WorkspacePath | Out-Null
    }
}

if ($DryRun) {
    Write-Host "[dry-run] Preview mode. No files, directories, or Git config will be changed."
}

function Ensure-Directory($Path) {
    if (!(Test-Path -LiteralPath $Path)) {
        if ($DryRun) {
            Write-Host "[dry-run] Would create directory $Path"
        } else {
            New-Item -ItemType Directory -Path $Path | Out-Null
            Write-Host "Created directory $Path"
        }
    } else {
        Write-Host "Directory exists $Path"
    }
}

function Copy-IfMissing($Source, $Destination) {
    if (!(Test-Path -LiteralPath $Destination)) {
        if ($DryRun) {
            Write-Host "[dry-run] Would create $Destination from $Source"
        } else {
            Copy-Item -Path $Source -Destination $Destination -Recurse
            Write-Host "Created $Destination"
        }
    } else {
        Write-Host "Skipped existing $Destination"
    }
}

function ConvertTo-CanonicalJson {
    param(
        [Parameter(Mandatory=$true)]
        [object]$Value,

        [int]$Indent = 0
    )

    $IndentUnit = "  "
    $CurrentIndent = $IndentUnit * $Indent
    $NextIndent = $IndentUnit * ($Indent + 1)

    if ($null -eq $Value) {
        return "null"
    }

    if ($Value -is [string] -or
        $Value -is [char] -or
        $Value -is [bool] -or
        $Value -is [byte] -or
        $Value -is [sbyte] -or
        $Value -is [int16] -or
        $Value -is [uint16] -or
        $Value -is [int32] -or
        $Value -is [uint32] -or
        $Value -is [int64] -or
        $Value -is [uint64] -or
        $Value -is [single] -or
        $Value -is [double] -or
        $Value -is [decimal]) {
        return ($Value | ConvertTo-Json -Compress)
    }

    if ($Value -is [System.Collections.IDictionary]) {
        $Lines = New-Object System.Collections.Generic.List[string]
        $Lines.Add("{") | Out-Null

        foreach ($Key in $Value.Keys) {
            $RenderedValue = ConvertTo-CanonicalJson -Value $Value[$Key] -Indent ($Indent + 1)
            $RenderedKey = ($Key | ConvertTo-Json -Compress)
            $Lines.Add("$NextIndent$RenderedKey`: $RenderedValue,") | Out-Null
        }

        if ($Value.Count -gt 0) {
            $Lines[$Lines.Count - 1] = $Lines[$Lines.Count - 1].TrimEnd(',')
        }

        $Lines.Add("$CurrentIndent}") | Out-Null
        return ($Lines -join [Environment]::NewLine)
    }

    if ($Value -is [System.Collections.IEnumerable] -and !($Value -is [string])) {
        $Items = @($Value)
        $Lines = New-Object System.Collections.Generic.List[string]
        $Lines.Add("[") | Out-Null

        foreach ($Item in $Items) {
            $RenderedItem = ConvertTo-CanonicalJson -Value $Item -Indent ($Indent + 1)
            $Lines.Add("$NextIndent$RenderedItem,") | Out-Null
        }

        if ($Items.Count -gt 0) {
            $Lines[$Lines.Count - 1] = $Lines[$Lines.Count - 1].TrimEnd(',')
        }

        $Lines.Add("$CurrentIndent]") | Out-Null
        return ($Lines -join [Environment]::NewLine)
    }

    $Properties = [ordered]@{}
    foreach ($Property in $Value.PSObject.Properties) {
        $Properties[$Property.Name] = $Property.Value
    }

    return ConvertTo-CanonicalJson -Value $Properties -Indent $Indent
}

function Write-JsonIfMissing($Destination, $Payload) {
    if (!(Test-Path -LiteralPath $Destination)) {
        if ($DryRun) {
            Write-Host "[dry-run] Would create $Destination"
        } else {
            $Json = ConvertTo-CanonicalJson -Value $Payload
            [System.IO.File]::WriteAllText($Destination, ($Json + [Environment]::NewLine), [System.Text.Encoding]::UTF8)
            Write-Host "Created $Destination"
        }
    } else {
        Write-Host "Skipped existing $Destination"
    }
}

$DefaultGitName = Get-PreferredGitValue @("config", "--global", "user.name") "AI Assistant"
$DefaultGitEmail = Get-PreferredGitValue @("config", "--global", "user.email") "ai-assistant@example.local"

$WorkspaceConfig = [ordered]@{
    schema_version = 1
    workspace_name = $WorkspaceName
    root_path = $Workspace
    workspace_mode = $WorkspaceMode
    workspace_layer = [ordered]@{
        enabled = $WorkspaceLayerEnabled
        agents_required = $ShouldCreateWorkspaceAgents
        project_map_required = $ShouldCreateProjectMap
        systems_dir_required = $ShouldCreateSystemsDir
        git_repo = $InitGit.IsPresent
    }
    git_profiles = [ordered]@{
        default = [ordered]@{
            name = $DefaultGitName
            email = $DefaultGitEmail
        }
    }
    repos = @()
}

Write-JsonIfMissing (Join-Path $Workspace "workspace.config.json") $WorkspaceConfig

if ($ShouldCreateProjectMap -or $ShouldCreateSystemsDir) {
    $DocsTarget = Join-Path $Workspace "docs"
    Ensure-Directory $DocsTarget

    if ($ShouldCreateProjectMap) {
        Copy-IfMissing (Join-Path $WorkspaceTemplates "docs\WORKSPACE_PROJECT_MAP.md") (Join-Path $DocsTarget "WORKSPACE_PROJECT_MAP.md")
    }

    if ($ShouldCreateSystemsDir) {
        Ensure-Directory (Join-Path $DocsTarget "systems")
    } elseif (Test-Path -LiteralPath (Join-Path $DocsTarget "systems")) {
        Write-Host "Directory exists $(Join-Path $DocsTarget 'systems')"
    } else {
        Write-Host "Skipped docs/systems (use -CreateSystemsDir or multi_project_systems mode to create it)"
    }
} else {
    Write-Host "Skipped workspace docs (single_project mode does not require workspace-layer files by default)"
}

if ($ShouldCreateWorkspaceAgents) {
    Copy-IfMissing (Join-Path $Templates "WORKSPACE_AGENTS.md") (Join-Path $Workspace "AGENTS.md")
} elseif (Test-Path -LiteralPath (Join-Path $Workspace "AGENTS.md")) {
    Write-Host "Workspace AGENTS.md already exists"
} else {
    Write-Host "Skipped workspace AGENTS.md (use -CreateWorkspaceAgents or multi_project_systems mode to create it)"
}

if ($InitGit) {
    if ($DryRun) {
        $GitDir = Join-Path $Workspace ".git"
        if (!(Test-Path -LiteralPath $GitDir)) {
            Write-Host "[dry-run] Would run git init in $Workspace"
        } else {
            Write-Host "[dry-run] Git repository already exists at $GitDir"
        }

        Write-Host "[dry-run] Would ensure workspace-level git user.name and user.email are configured if missing"
        Write-Host "[dry-run] Would run git status in $Workspace"
    } else {
        Push-Location $Workspace
        try {
            if (!(Test-Path ".git")) {
                git init
            }

            $userName = git config user.name
            if (!$userName) {
                git config user.name $DefaultGitName
            }

            $userEmail = git config user.email
            if (!$userEmail) {
                git config user.email $DefaultGitEmail
            }

            git status
        } finally {
            Pop-Location
        }
    }
}

Write-Host ""
if ($DryRun) {
    Write-Host "[dry-run] Preview completed for workspace $Workspace"
    Write-Host "[dry-run] No files were changed."
    Write-Host "Next: rerun without -DryRun to initialize workspace routing files and workspace.config.json."
} else {
    Write-Host "Workspace takeover files initialized at $Workspace"
    Write-Host "Next: edit workspace.config.json, fill docs/WORKSPACE_PROJECT_MAP.md when created, add docs/systems/<system>.md when needed, then run test-workspace-readiness before entering project repos."
}
