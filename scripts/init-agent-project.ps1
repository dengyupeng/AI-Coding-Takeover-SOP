param(
    [Parameter(Mandatory=$true)]
    [string]$TargetPath,

    [string]$SourceDocs = "",
    [switch]$CopyPackage,
    [switch]$InitGit,
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$PackageRoot = Resolve-Path (Join-Path $ScriptDir "..")
$Templates = Join-Path $PackageRoot "templates"

if (!(Test-Path -LiteralPath $TargetPath)) {
    if ($DryRun) {
        $Target = [System.IO.Path]::GetFullPath($TargetPath)
        Write-Host "[dry-run] Would create target directory $Target"
    } else {
        New-Item -ItemType Directory -Path $TargetPath | Out-Null
        $Target = (Resolve-Path -LiteralPath $TargetPath).Path
    }
} else {
    $Target = (Resolve-Path -LiteralPath $TargetPath).Path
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

Copy-IfMissing (Join-Path $Templates "AGENTS.md") (Join-Path $Target "AGENTS.md")
Copy-IfMissing (Join-Path $Templates "HANDOFF.md") (Join-Path $Target "HANDOFF.md")
Copy-IfMissing (Join-Path $Templates "WORK_REPORT.md") (Join-Path $Target "WORK_REPORT.md")
Copy-IfMissing (Join-Path $Templates "tasks.json") (Join-Path $Target "tasks.json")
Copy-IfMissing (Join-Path $Templates "progress.md") (Join-Path $Target "progress.md")
Copy-IfMissing (Join-Path $Templates ".gitignore") (Join-Path $Target ".gitignore")
Copy-IfMissing (Join-Path $Templates ".env.example") (Join-Path $Target ".env.example")

$DocsTarget = Join-Path $Target "docs"
Ensure-Directory $DocsTarget

Get-ChildItem (Join-Path $Templates "docs") -File | ForEach-Object {
    Copy-IfMissing $_.FullName (Join-Path $DocsTarget $_.Name)
}

if ($SourceDocs) {
    if (!(Test-Path -LiteralPath $SourceDocs -PathType Container)) {
        throw "Source docs path does not exist or is not a directory: $SourceDocs"
    }
    $SourceDocsAbs = (Resolve-Path -LiteralPath $SourceDocs).Path
    $SourceTarget = Join-Path $DocsTarget "source"
    Ensure-Directory $SourceTarget
    Get-ChildItem $SourceDocsAbs -File | ForEach-Object {
        $DestFile = Join-Path $SourceTarget $_.Name
        if (!(Test-Path -LiteralPath $DestFile)) {
            if ($DryRun) {
                Write-Host "[dry-run] Would copy source doc $($_.FullName) to $DestFile"
            } else {
                Copy-Item -Path $_.FullName -Destination $DestFile
                Write-Host "Copied source doc $($_.Name)"
            }
        } else {
            Write-Host "Skipped existing source doc $($_.Name)"
        }
    }
}

if ($CopyPackage) {
    $PackageTarget = Join-Path $Target "AI-Coding-Takeover-SOP"
    if (!(Test-Path -LiteralPath $PackageTarget)) {
        if ($DryRun) {
            Write-Host "[dry-run] Would copy AI-Coding-Takeover-SOP package to $PackageTarget"
        } else {
            Copy-Item -Path $PackageRoot -Destination $PackageTarget -Recurse
            Write-Host "Copied AI-Coding-Takeover-SOP package into project"
        }
    } else {
        Write-Host "Skipped existing AI-Coding-Takeover-SOP package"
    }
}

if ($InitGit) {
    if ($DryRun) {
        $GitDir = Join-Path $Target ".git"
        if (!(Test-Path -LiteralPath $GitDir)) {
            Write-Host "[dry-run] Would run git init in $Target"
        } else {
            Write-Host "[dry-run] Git repository already exists at $GitDir"
        }

        Write-Host "[dry-run] Would ensure project-level git user.name and user.email are configured if missing"
        Write-Host "[dry-run] Would run git status in $Target"
    } else {
        Push-Location $Target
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
    Write-Host "[dry-run] Preview completed for $Target"
    Write-Host "[dry-run] No files were changed."
    Write-Host "Next: rerun without -DryRun to initialize takeover files."
} else {
    Write-Host "AI takeover files initialized at $Target"
    Write-Host "Optional readiness check: run this package's scripts/test-takeover-readiness.ps1 with -TargetPath $Target before first takeover."
    if ($SourceDocs) {
        Write-Host "Source documents copied to $Target\docs\source\"
        Write-Host "Next: start an AI session and use the Source Document Analysis prompt to analyze docs/source/ and generate SPEC, PLAN, and tasks."
    } else {
        Write-Host "Next: start an AI session in the target project and ask it to read AGENTS.md and docs/00_AI_WORKBOOK.md."
    }
}

