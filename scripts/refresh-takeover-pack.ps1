param(
    [Parameter(Mandatory=$true)]
    [string]$TargetPath,

    [ValidateSet("manual", "task_closeout", "model_switch", "workspace_check")]
    [string]$Trigger = "manual",

    [string]$OutputDir = "takeover-pack",
    [string]$FocusRepo = "",
    [string]$FocusSystem = "",
    [switch]$SkipReadinessCheck,
    [switch]$FailOnReadinessWarning,
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"

if ($FocusRepo -and $FocusSystem) {
    throw "Use either -FocusRepo or -FocusSystem, not both."
}

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$GenerateScript = Join-Path $ScriptDir "generate-takeover-pack.ps1"
$FreshnessScript = Join-Path $ScriptDir "test-takeover-pack-freshness.ps1"
$ProjectReadinessScript = Join-Path $ScriptDir "test-takeover-readiness.ps1"
$WorkspaceReadinessScript = Join-Path $ScriptDir "test-workspace-readiness.ps1"
$PowerShellExe = (Get-Command powershell -ErrorAction SilentlyContinue).Source
if (!$PowerShellExe) {
    $PowerShellExe = (Get-Command pwsh -ErrorAction SilentlyContinue).Source
}
if (!$PowerShellExe) {
    throw "PowerShell executable not found. Install Windows PowerShell or pwsh before using refresh-takeover-pack.ps1."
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

function Invoke-PackageScript {
    param(
        [Parameter(Mandatory=$true)][string]$ScriptPath,
        [Parameter(Mandatory=$true)][string[]]$Arguments
    )

    $Output = & $PowerShellExe -NoProfile -ExecutionPolicy Bypass -File $ScriptPath @Arguments
    $ExitCode = $LASTEXITCODE

    return [pscustomobject]@{
        exit_code = $ExitCode
        output = ($Output -join [Environment]::NewLine)
    }
}

if (!(Test-Path -LiteralPath $TargetPath)) {
    throw "Target path does not exist: $TargetPath"
}

$TargetRoot = (Resolve-Path -LiteralPath $TargetPath).Path
$Scope = if (Test-Path -LiteralPath (Join-Path $TargetRoot "workspace.config.json")) { "workspace" } else { "project" }

if ($Scope -eq "project" -and ($FocusRepo -or $FocusSystem)) {
    throw "FocusRepo and FocusSystem are only valid when the target path is a workspace root."
}

$ReadinessPayload = $null
if (!$SkipReadinessCheck) {
    $ReadinessResult = if ($Scope -eq "workspace") {
        Invoke-PackageScript -ScriptPath $WorkspaceReadinessScript -Arguments @("-WorkspacePath", $TargetRoot, "-Json")
    } else {
        Invoke-PackageScript -ScriptPath $ProjectReadinessScript -Arguments @("-TargetPath", $TargetRoot, "-Json")
    }

    if (!$ReadinessResult.output) {
        throw "Readiness check did not return JSON output."
    }

    try {
        $ReadinessPayload = $ReadinessResult.output | ConvertFrom-Json
    } catch {
        throw "Readiness check returned invalid JSON: $($_.Exception.Message)"
    }

    $PassCount = [int]$ReadinessPayload.summary.pass
    $WarningCount = [int]$ReadinessPayload.summary.warning
    $ErrorCount = [int]$ReadinessPayload.summary.error
    $ReadinessStatus = "$($ReadinessPayload.status)"

    Write-Host ("Readiness status: {0} ({1} pass, {2} warning, {3} error)" -f $ReadinessStatus, $PassCount, $WarningCount, $ErrorCount)

    if ($ReadinessStatus -eq "not_ready") {
        Write-Host "Refresh stopped because the target is not ready for takeover." -ForegroundColor Red
        exit 1
    }

    if ($FailOnReadinessWarning -and $WarningCount -gt 0) {
        Write-Host "Refresh stopped because readiness warnings were found and -FailOnReadinessWarning was set." -ForegroundColor Yellow
        exit 1
    }
} else {
    Write-Host "Skipped readiness check."
}

$GenerateArgs = @("-TargetPath", $TargetRoot, "-OutputDir", $OutputDir)
if ($FocusRepo) {
    $GenerateArgs += @("-FocusRepo", $FocusRepo)
}
if ($FocusSystem) {
    $GenerateArgs += @("-FocusSystem", $FocusSystem)
}
if ($DryRun) {
    $GenerateArgs += "-DryRun"
}

$GenerateResult = Invoke-PackageScript -ScriptPath $GenerateScript -Arguments $GenerateArgs
if ($GenerateResult.output) {
    Write-Host $GenerateResult.output.TrimEnd()
}

if ($GenerateResult.exit_code -ne 0) {
    exit $GenerateResult.exit_code
}

$OutputRoot = Resolve-AbsolutePath -BasePath $TargetRoot -Candidate $OutputDir
$BriefPath = Join-Path $OutputRoot "TAKEOVER_BRIEF.md"
$ManifestPath = Join-Path $OutputRoot "TAKEOVER_MANIFEST.json"

Write-Host ""
Write-Host ("Refresh trigger: {0}" -f $Trigger)
Write-Host ("Scope: {0}" -f $Scope)
if (!$DryRun) {
    Write-Host ("Refreshed takeover pack at {0}" -f $OutputRoot)
    Write-Host ("- {0}" -f $BriefPath)
    Write-Host ("- {0}" -f $ManifestPath)

    $FreshnessResult = Invoke-PackageScript -ScriptPath $FreshnessScript -Arguments @("-TargetPath", $TargetRoot, "-PackDir", $OutputDir, "-Json")
    if ($FreshnessResult.output) {
        try {
            $FreshnessPayload = $FreshnessResult.output | ConvertFrom-Json
            Write-Host ("Freshness status: {0} ({1} pass, {2} warning, {3} error)" -f $FreshnessPayload.status, $FreshnessPayload.summary.pass, $FreshnessPayload.summary.warning, $FreshnessPayload.summary.error)
        } catch {
            Write-Host "Freshness status: unable to parse checker output." -ForegroundColor Yellow
        }
    }
}

switch ($Trigger) {
    "task_closeout" {
        Write-Host "Next: include the refreshed takeover pack in task closeout notes so the next agent can resume from TAKEOVER_BRIEF.md."
        Write-Host "Next: before trusting an older pack later, run test-takeover-pack-freshness against it."
    }
    "model_switch" {
        Write-Host "Next: tell the next model or editor to read TAKEOVER_BRIEF.md first, then follow TAKEOVER_MANIFEST.json."
        Write-Host "Next: if the pack sits around after more edits or commits, rerun test-takeover-pack-freshness before reuse."
    }
    "workspace_check" {
        Write-Host "Next: route the next agent through the refreshed pack instead of re-scanning the whole workspace."
        Write-Host "Next: if repo state changes later, rerun test-takeover-pack-freshness before reusing this pack."
    }
    default {
        Write-Host "Next: reuse the refreshed pack for the next handoff when needed."
        Write-Host "Next: before trusting an existing pack after local changes, run test-takeover-pack-freshness."
    }
}
