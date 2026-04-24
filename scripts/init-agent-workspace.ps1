param(
    [Parameter(Mandatory=$true)]
    [string]$WorkspacePath,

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

if (!(Test-Path -LiteralPath $WorkspacePath)) {
    if ($DryRun) {
        $Workspace = [System.IO.Path]::GetFullPath($WorkspacePath)
        Write-Host "[dry-run] Would create workspace directory $Workspace"
    } else {
        New-Item -ItemType Directory -Path $WorkspacePath | Out-Null
        $Workspace = (Resolve-Path -LiteralPath $WorkspacePath).Path
    }
} else {
    $Workspace = (Resolve-Path -LiteralPath $WorkspacePath).Path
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

$DocsTarget = Join-Path $Workspace "docs"
Ensure-Directory $DocsTarget

Copy-IfMissing (Join-Path $WorkspaceTemplates "docs\WORKSPACE_PROJECT_MAP.md") (Join-Path $DocsTarget "WORKSPACE_PROJECT_MAP.md")

if ($CreateWorkspaceAgents) {
    Copy-IfMissing (Join-Path $Templates "WORKSPACE_AGENTS.md") (Join-Path $Workspace "AGENTS.md")
} elseif (Test-Path -LiteralPath (Join-Path $Workspace "AGENTS.md")) {
    Write-Host "Workspace AGENTS.md already exists"
} else {
    Write-Host "Skipped workspace AGENTS.md (use -CreateWorkspaceAgents to create it)"
}

if ($CreateSystemsDir) {
    Ensure-Directory (Join-Path $DocsTarget "systems")
} elseif (Test-Path -LiteralPath (Join-Path $DocsTarget "systems")) {
    Write-Host "Directory exists $(Join-Path $DocsTarget 'systems')"
} else {
    Write-Host "Skipped docs/systems (use -CreateSystemsDir to create it)"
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
                git config user.name "AI Assistant"
            }

            $userEmail = git config user.email
            if (!$userEmail) {
                git config user.email "ai-assistant@example.local"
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
    Write-Host "Next: rerun without -DryRun to initialize workspace routing files."
} else {
    Write-Host "Workspace takeover files initialized at $Workspace"
    Write-Host "Next: fill docs/WORKSPACE_PROJECT_MAP.md, add docs/systems/<system>.md when cross-repo systems exist, and run init-agent-project for each real project repo."
}
