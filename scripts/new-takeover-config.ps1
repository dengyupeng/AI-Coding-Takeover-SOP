param(
    [ValidateSet("new_project", "existing_project", "source_docs_project")]
    [string]$Preset = "",

    [string]$TargetPath = "",

    [string]$OutputPath = ".\takeover.config.json",
    [string]$SourceDocsPath = "",
    [string]$ProjectDocsFormat = "markdown",
    [string]$GitUserName = "AI Assistant",
    [string]$GitUserEmail = "ai-assistant@example.local",

    [switch]$CopyPackage,
    [switch]$NoCopyPackage,
    [switch]$InitGit,
    [switch]$NoInitGit,
    [switch]$SetGitIdentityIfMissing,
    [switch]$NoSetGitIdentityIfMissing,
    [switch]$RunReadinessCheck,
    [switch]$SkipReadinessCheck,
    [switch]$RefreshTakeoverPack,
    [switch]$SkipRefreshTakeoverPack,
    [switch]$WriteTakeoverSetup,
    [switch]$SkipWriteTakeoverSetup,
    [switch]$SourceDocsMarkdownOptional,
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"

function Prompt-Choice {
    param(
        [string]$Message,
        [string[]]$Choices,
        [string]$Default
    )

    $ChoiceText = ($Choices -join "/")
    while ($true) {
        $Value = Read-Host "$Message [$ChoiceText] (default: $Default)"
        if ([string]::IsNullOrWhiteSpace($Value)) { return $Default }
        if ($Choices -contains $Value) { return $Value }
        Write-Host "Invalid choice: $Value"
    }
}

function Resolve-BooleanOption {
    param(
        [bool]$Enable,
        [bool]$Disable,
        [bool]$Default,
        [string]$Name
    )

    if ($Enable -and $Disable) {
        throw "Conflicting options for $Name."
    }

    if ($Enable) { return $true }
    if ($Disable) { return $false }
    return $Default
}

if ([string]::IsNullOrWhiteSpace($Preset)) {
    $Preset = Prompt-Choice -Message "Takeover preset" -Choices @("new_project", "existing_project", "source_docs_project") -Default "existing_project"
}

if ([string]::IsNullOrWhiteSpace($TargetPath)) {
    $TargetPath = Read-Host "Target project path"
}

if ([string]::IsNullOrWhiteSpace($TargetPath)) {
    throw "TargetPath is required."
}

if ($Preset -eq "source_docs_project" -and [string]::IsNullOrWhiteSpace($SourceDocsPath)) {
    $SourceDocsPath = Read-Host "Source docs path"
}

$Defaults = switch ($Preset) {
    "new_project" {
        @{
            Scenario = "new_project"
            CopyPackage = $true
            InitGit = $true
            SetGitIdentityIfMissing = $true
            WriteTakeoverSetup = $true
            RunReadinessCheck = $true
            RefreshTakeoverPack = $true
        }
    }
    "existing_project" {
        @{
            Scenario = "existing_project"
            CopyPackage = $false
            InitGit = $false
            SetGitIdentityIfMissing = $true
            WriteTakeoverSetup = $true
            RunReadinessCheck = $true
            RefreshTakeoverPack = $true
        }
    }
    "source_docs_project" {
        @{
            Scenario = "source_docs_project"
            CopyPackage = $true
            InitGit = $true
            SetGitIdentityIfMissing = $true
            WriteTakeoverSetup = $true
            RunReadinessCheck = $true
            RefreshTakeoverPack = $true
        }
    }
}

if ($Preset -eq "source_docs_project" -and [string]::IsNullOrWhiteSpace($SourceDocsPath)) {
    throw "source_docs_project requires -SourceDocsPath."
}

$Config = [ordered]@{
    target_path = $TargetPath
    scenario = $Defaults.Scenario
    copy_package = Resolve-BooleanOption -Enable:$CopyPackage -Disable:$NoCopyPackage -Default:$Defaults.CopyPackage -Name:"copy_package"
    init_git = Resolve-BooleanOption -Enable:$InitGit -Disable:$NoInitGit -Default:$Defaults.InitGit -Name:"init_git"
    source_docs_path = $SourceDocsPath
    source_docs_markdown_required = -not $SourceDocsMarkdownOptional
    project_docs_format = $ProjectDocsFormat
    git = [ordered]@{
        set_local_identity_if_missing = Resolve-BooleanOption -Enable:$SetGitIdentityIfMissing -Disable:$NoSetGitIdentityIfMissing -Default:$Defaults.SetGitIdentityIfMissing -Name:"set_local_identity_if_missing"
        user_name = $GitUserName
        user_email = $GitUserEmail
    }
    bootstrap = [ordered]@{
        write_takeover_setup = Resolve-BooleanOption -Enable:$WriteTakeoverSetup -Disable:$SkipWriteTakeoverSetup -Default:$Defaults.WriteTakeoverSetup -Name:"write_takeover_setup"
        run_readiness_check = Resolve-BooleanOption -Enable:$RunReadinessCheck -Disable:$SkipReadinessCheck -Default:$Defaults.RunReadinessCheck -Name:"run_readiness_check"
        refresh_takeover_pack = Resolve-BooleanOption -Enable:$RefreshTakeoverPack -Disable:$SkipRefreshTakeoverPack -Default:$Defaults.RefreshTakeoverPack -Name:"refresh_takeover_pack"
        takeover_trigger = "model_switch"
    }
}

$Json = $Config | ConvertTo-Json -Depth 6

if ($DryRun) {
    Write-Host ("[dry-run] Would write config to {0}" -f $OutputPath)
    Write-Host $Json
    exit 0
}

$ResolvedOutput = [System.IO.Path]::GetFullPath($OutputPath)
$OutputDir = Split-Path -Parent $ResolvedOutput
if (![string]::IsNullOrWhiteSpace($OutputDir) -and !(Test-Path -LiteralPath $OutputDir)) {
    New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
}

[System.IO.File]::WriteAllText($ResolvedOutput, $Json + [Environment]::NewLine, [System.Text.UTF8Encoding]::new($false))

Write-Host ("Generated takeover config: {0}" -f $ResolvedOutput)
Write-Host ("Preset: {0}" -f $Preset)
Write-Host ("Target: {0}" -f $TargetPath)
Write-Host ""
Write-Host "Next:"
Write-Host ("  .\AI-Coding-Takeover-SOP\takeover.ps1 `"{0}`"" -f $ResolvedOutput)
