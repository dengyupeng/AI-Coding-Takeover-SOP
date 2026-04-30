param(
    [string]$ConfigPath = ".\takeover.config.json",

    [switch]$DryRun
)

$ErrorActionPreference = "Stop"

function Get-OptionalPropertyValue {
    param(
        [Parameter(Mandatory=$true)]$Object,
        [Parameter(Mandatory=$true)][string]$Name,
        $Default = $null
    )

    if ($null -eq $Object) {
        return $Default
    }

    $Property = $Object.PSObject.Properties[$Name]
    if ($null -eq $Property) {
        return $Default
    }

    return $Property.Value
}

function Convert-ToBoolean {
    param($Value, [bool]$Default = $false)

    if ($null -eq $Value) {
        return $Default
    }

    if ($Value -is [bool]) {
        return $Value
    }

    return [System.Convert]::ToBoolean($Value)
}

function Get-ScenarioDescription {
    param([Parameter(Mandatory=$true)][string]$Scenario)

    switch ($Scenario) {
        "new_project" { return "New project takeover" }
        "existing_project" { return "Existing project takeover" }
        "source_docs_project" { return "Source-document-driven takeover" }
        default { return "Project takeover" }
    }
}

if (!(Test-Path -LiteralPath $ConfigPath)) {
    throw "Config file does not exist: $ConfigPath"
}

$ResolvedConfigPath = (Resolve-Path -LiteralPath $ConfigPath).Path
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$PackageRoot = (Resolve-Path (Join-Path $ScriptDir "..")).Path

$Config = Get-Content -LiteralPath $ResolvedConfigPath -Raw | ConvertFrom-Json

$TargetPath = Get-OptionalPropertyValue $Config "target_path" ""
if ([string]::IsNullOrWhiteSpace($TargetPath)) {
    throw "Config missing required field: target_path"
}

$Scenario = Get-OptionalPropertyValue $Config "scenario" "new_project"
$AllowedScenarios = @("new_project", "existing_project", "source_docs_project")
if ($AllowedScenarios -notcontains $Scenario) {
    throw "Invalid scenario '$Scenario'. Allowed: $($AllowedScenarios -join ', ')"
}

$CopyPackage = Convert-ToBoolean (Get-OptionalPropertyValue $Config "copy_package" $true) $true
$InitGit = Convert-ToBoolean (Get-OptionalPropertyValue $Config "init_git" $true) $true
$SourceDocsPath = Get-OptionalPropertyValue $Config "source_docs_path" ""
$SourceDocsMarkdownRequired = Convert-ToBoolean (Get-OptionalPropertyValue $Config "source_docs_markdown_required" $true) $true
$ProjectDocsFormat = Get-OptionalPropertyValue $Config "project_docs_format" "markdown"

$GitConfig = Get-OptionalPropertyValue $Config "git" $null
$SetGitIdentityIfMissing = Convert-ToBoolean (Get-OptionalPropertyValue $GitConfig "set_local_identity_if_missing" $true) $true
$GitUserName = Get-OptionalPropertyValue $GitConfig "user_name" "AI Assistant"
$GitUserEmail = Get-OptionalPropertyValue $GitConfig "user_email" "ai-assistant@example.local"

$BootstrapConfig = Get-OptionalPropertyValue $Config "bootstrap" $null
$WriteTakeoverSetup = Convert-ToBoolean (Get-OptionalPropertyValue $BootstrapConfig "write_takeover_setup" $true) $true
$RunReadinessCheck = Convert-ToBoolean (Get-OptionalPropertyValue $BootstrapConfig "run_readiness_check" $true) $true
$RefreshTakeoverPack = Convert-ToBoolean (Get-OptionalPropertyValue $BootstrapConfig "refresh_takeover_pack" $true) $true
$TakeoverTrigger = Get-OptionalPropertyValue $BootstrapConfig "takeover_trigger" "model_switch"

if ($Scenario -eq "source_docs_project" -and [string]::IsNullOrWhiteSpace($SourceDocsPath)) {
    throw "source_docs_project requires source_docs_path in the config."
}

$InitScript = Join-Path $ScriptDir "init-agent-project.ps1"
$ReadinessScript = Join-Path $ScriptDir "test-takeover-readiness.ps1"
$RefreshScript = Join-Path $ScriptDir "refresh-takeover-pack.ps1"

Write-Host ("Bootstrap scenario: {0}" -f (Get-ScenarioDescription $Scenario))
Write-Host ("Config: {0}" -f $ResolvedConfigPath)
Write-Host ("Target: {0}" -f $TargetPath)
Write-Host ""

& $InitScript -TargetPath $TargetPath -SourceDocs $SourceDocsPath -CopyPackage:$CopyPackage -InitGit:$InitGit -DryRun:$DryRun

if ($DryRun) {
    Write-Host "[dry-run] Would generate TAKEOVER_SETUP.md in the target project root."
    if ($RunReadinessCheck) {
        Write-Host "[dry-run] Would run test-takeover-readiness.ps1."
    }
    if ($RefreshTakeoverPack) {
        Write-Host "[dry-run] Would run refresh-takeover-pack.ps1."
    }
    exit 0
}

$ResolvedTarget = (Resolve-Path -LiteralPath $TargetPath).Path

if ($SetGitIdentityIfMissing -and (Test-Path -LiteralPath (Join-Path $ResolvedTarget ".git"))) {
    $ExistingGitUserName = git -C $ResolvedTarget config user.name 2>$null
    if (!$ExistingGitUserName) {
        git -C $ResolvedTarget config user.name $GitUserName
    }

    $ExistingGitUserEmail = git -C $ResolvedTarget config user.email 2>$null
    if (!$ExistingGitUserEmail) {
        git -C $ResolvedTarget config user.email $GitUserEmail
    }
}

if ($WriteTakeoverSetup) {
    $TakeoverSetupPath = Join-Path $ResolvedTarget "TAKEOVER_SETUP.md"
    $ScenarioDescription = Get-ScenarioDescription $Scenario
    $SourceDocsMode = if ([string]::IsNullOrWhiteSpace($SourceDocsPath)) { "Not configured" } else { "Configured" }
    $SourceDocsInput = if ([string]::IsNullOrWhiteSpace($SourceDocsPath)) { "(none)" } else { $SourceDocsPath }
    $SourceDocsRule = if ($SourceDocsMarkdownRequired) {
        "Prefer Markdown source documents. Put PRD, feature design, API contracts, and user stories in `.md` or `.mdx` when possible. If the original file is not Markdown, add a Markdown summary before asking AI to plan from it."
    } else {
        "Source documents may be copied as-is, but Markdown is still the preferred durable format for analysis, review, and diffs."
    }
    $NextAction = if ($Scenario -eq "source_docs_project") {
        "AI must read `docs/source/` first and stay in source-document analysis mode until SPEC and PLAN are confirmed."
    } elseif ($Scenario -eq "existing_project") {
        "AI must produce a takeover summary first and must not edit application code before context recovery is complete."
    } else {
        "AI must produce a takeover summary first and then select the smallest safe next task."
    }

    $BootstrapCommand = ".\AI-Coding-Takeover-SOP\takeover.ps1 `"$ResolvedConfigPath`""
    $TakeoverSetup = @"
# TAKEOVER_SETUP

This file is the first scenario/config document for AI takeover in this project.

If you are an AI agent starting in this repository:

1. Read `AGENTS.md`.
2. Read this file.
3. Read `docs/00_AI_WORKBOOK.md`.
4. Read `HANDOFF.md`, `docs/06_PROGRESS.md`, and `docs/08_TECH_NOTES.md`.
5. Check `git status`.
6. Follow the scenario-specific next action below before editing code.

## Scenario

- Takeover type: $ScenarioDescription
- Canonical scenario key: `$Scenario`

## Bootstrap Source

- Config file: `$ResolvedConfigPath`
- Bootstrap command: `$BootstrapCommand`
- Target path: `$ResolvedTarget`

## Initialization Choices

- Copy full SOP package into project: `$CopyPackage`
- Initialize Git if missing: `$InitGit`
- Project docs format: `$ProjectDocsFormat`

## Git Configuration

- Set local Git identity if missing: `$SetGitIdentityIfMissing`
- Preferred `user.name`: `$GitUserName`
- Preferred `user.email`: `$GitUserEmail`

## Product / Requirement Documents

- Source-doc mode: $SourceDocsMode
- Human source-doc path before bootstrap: `$SourceDocsInput`
- Canonical copied location inside project: `docs/source/`
- Source-doc rule: $SourceDocsRule

## Scenario-Specific Next Action

$NextAction

## Operator Rule

When this file exists, the operator does not need to type an extra takeover prompt just to explain the scenario.
The agent must infer startup mode from `AGENTS.md`, this file, the workbook, the state files, and Git.
"@

    [System.IO.File]::WriteAllText($TakeoverSetupPath, $TakeoverSetup, [System.Text.UTF8Encoding]::new($false))
    Write-Host ("Generated {0}" -f $TakeoverSetupPath)
}

if ($RunReadinessCheck) {
    & $ReadinessScript -TargetPath $ResolvedTarget
    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }
}

if ($RefreshTakeoverPack) {
    & $RefreshScript -TargetPath $ResolvedTarget -Trigger $TakeoverTrigger -SkipReadinessCheck
    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }
}

Write-Host ""
Write-Host ("Bootstrap takeover completed for {0}" -f $ResolvedTarget)
Write-Host "Next: open the target project in your AI coding tool. No extra takeover prompt should be required when the tool respects AGENTS-style startup reading."
