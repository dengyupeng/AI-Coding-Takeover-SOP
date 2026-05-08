param(
    [string]$TargetPath,
    [string]$PackagePath,

    [switch]$Json,
    [switch]$FailOnWarning,
    [switch]$SkipReadiness,
    [switch]$SkipBilingual,
    [switch]$SkipLinks,
    [switch]$Help
)

$ErrorActionPreference = "Stop"

if ($Help) {
    @"
Usage:
  test-integration.ps1 [-PackagePath PACKAGE] [-TargetPath PROJECT] [-Json] [-FailOnWarning]
                       [-SkipReadiness] [-SkipBilingual] [-SkipLinks]

Aliases:
  -PackagePath PACKAGE
  -TargetPath PATH
  -Json
  -FailOnWarning
  -SkipReadiness
  -SkipBilingual
  -SkipLinks

Description:
  Runs all Quality Assurance scripts sequentially and generates a unified
  integration test report. This is the one-command full validation suite.

  Package integrity, bilingual sync, and link checks run against PackagePath.
  Takeover readiness runs against TargetPath when TargetPath is provided.
"@ | Write-Host
    exit 0
}

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$DefaultPackagePath = Join-Path $ScriptDir ".."

if (!$PackagePath) {
    $PackagePath = $DefaultPackagePath
}

$PackageRoot = (Resolve-Path -LiteralPath $PackagePath).Path
$TargetRoot = $null
if ($TargetPath) {
    $TargetRoot = (Resolve-Path -LiteralPath $TargetPath).Path
}

$SuiteResults = [ordered]@{
    generated_at = (Get-Date).ToString("o")
    package = "$PackageRoot"
    target = if ($TargetRoot) { "$TargetRoot" } else { "" }
    suites = @()
    overall = @{}
}

function Run-Suite {
    param(
        [string]$Name,
        [string]$ScriptName,
        [string[]]$ScriptArgs
    )

    $scriptPath = Join-Path $ScriptDir $ScriptName

    if (-not (Test-Path -LiteralPath $scriptPath)) {
        return [ordered]@{
            name = $Name
            status = "skipped"
            reason = "Script not found: $ScriptName"
            summary = @{ pass = 0; warning = 0; error = 0; info = 0 }
            exit_code = -1
        }
    }

    if (-not $Json) {
        Write-Host "[integration] Running $Name ..." -NoNewline
    }

    $exitCode = 0

    try {
        $argList = @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", "$scriptPath") + $ScriptArgs + @("-Json")
        $Output = & powershell.exe @argList 2>&1
        $exitCode = $LASTEXITCODE
        $out = ($Output | Out-String)
    } catch {
        $exitCode = 2
        $out = $_.Exception.Message
    }

    # Parse JSON output
    $summary = @{ pass = 0; warning = 0; error = 0; info = 0 }
    $status = "unknown"
    $jsonObj = $null

    try {
        $jsonObj = $out | ConvertFrom-Json
        if ($jsonObj.summary) {
            $summary.pass = [int]$jsonObj.summary.pass
            $summary.warning = [int]$jsonObj.summary.warning
            $summary.error = [int]$jsonObj.summary.error
            if ($jsonObj.summary.info) { $summary.info = [int]$jsonObj.summary.info }
        }
        $status = $jsonObj.status
    } catch {}

    if (-not $Json) {
        if ($exitCode -eq 0) {
            Write-Host " OK (pass=$($summary.pass), warn=$($summary.warning), err=$($summary.error))"
        } else {
            Write-Host " FAILED (exit=$exitCode)"
        }
    }

    return [ordered]@{
        name = $Name
        status = $status
        normalized_status = (Normalize-SuiteStatus -Status $status)
        summary = $summary
        exit_code = $exitCode
        raw_results = $jsonObj
        raw_output = if ($jsonObj) { "" } else { $out }
    }
}

function Normalize-SuiteStatus {
    param([string]$Status)

    switch ($Status) {
        "pass" { return "pass" }
        "valid" { return "pass" }
        "ready" { return "pass" }
        "warning" { return "warn" }
        "valid_with_warnings" { return "warn" }
        "ready_with_warnings" { return "warn" }
        "fail" { return "fail" }
        "invalid" { return "fail" }
        "not_ready" { return "fail" }
        "unknown" { return "unknown" }
        default { return "skip" }
    }
}

function Get-SuiteIcon {
    param([string]$Status)

    switch (Normalize-SuiteStatus -Status $Status) {
        "pass" { return "[PASS]" }
        "warn" { return "[WARN]" }
        "fail" { return "[FAIL]" }
        "unknown" { return "[????]" }
        default { return "[SKIP]" }
    }
}

# ── Run all suites ──
$allSuites = @()
$totalPass = 0; $totalWarn = 0; $totalError = 0; $totalInfo = 0
$globalFailed = $false

# 1. Package Integrity (uses -PackagePath, not -PackageRoot)
$pkg = Run-Suite -Name "package-integrity" -ScriptName "test-package-integrity.ps1" -ScriptArgs @("-PackagePath", "$PackageRoot")
$allSuites += $pkg
$totalPass += $pkg.summary.pass; $totalWarn += $pkg.summary.warning; $totalError += $pkg.summary.error; $totalInfo += $pkg.summary.info
if ($pkg.exit_code -ne 0) { $globalFailed = $true }

# 2. Bilingual Sync
if (-not $SkipBilingual) {
    $bl = Run-Suite -Name "bilingual-sync" -ScriptName "test-bilingual-sync.ps1" -ScriptArgs @("-PackageRoot", "$PackageRoot")
    $allSuites += $bl
    $totalPass += $bl.summary.pass; $totalWarn += $bl.summary.warning; $totalError += $bl.summary.error; $totalInfo += $bl.summary.info
    if ($bl.exit_code -ne 0) { $globalFailed = $true }
}

# 3. Link Validity
if (-not $SkipLinks) {
    $lv = Run-Suite -Name "link-validity" -ScriptName "test-link-validity.ps1" -ScriptArgs @("-PackageRoot", "$PackageRoot")
    $allSuites += $lv
    $totalPass += $lv.summary.pass; $totalWarn += $lv.summary.warning; $totalError += $lv.summary.error; $totalInfo += $lv.summary.info
    if ($lv.exit_code -ne 0) { $globalFailed = $true }
}

# 4. Takeover Readiness (requires --target-path, not --package-root)
if ((-not $SkipReadiness) -and $TargetRoot) {
    $tr = Run-Suite -Name "takeover-readiness" -ScriptName "test-takeover-readiness.ps1" -ScriptArgs @("-TargetPath", "$TargetRoot")
    $allSuites += $tr
    $totalPass += $tr.summary.pass; $totalWarn += $tr.summary.warning; $totalError += $tr.summary.error; $totalInfo += $tr.summary.info
    if ($tr.exit_code -ne 0) { $globalFailed = $true }
} elseif ((-not $SkipReadiness) -and (-not $TargetRoot)) {
    $allSuites += [ordered]@{
        name = "takeover-readiness"
        status = "skipped"
        normalized_status = "skip"
        summary = @{ pass = 0; warning = 0; error = 0; info = 0 }
        exit_code = 0
        raw_results = $null
    }
}

# ── Overall status ──
if ($totalError -gt 0) { $overallStatus = "fail" }
elseif ($totalWarn -gt 0) { $overallStatus = "warning" }
else { $overallStatus = "pass" }

$Overall = [ordered]@{
    status = $overallStatus
    normalized_status = (Normalize-SuiteStatus -Status $overallStatus)
    summary = [ordered]@{ pass = $totalPass; warning = $totalWarn; error = $totalError; info = $totalInfo }
}

$Report = [ordered]@{
    generated_at = (Get-Date).ToString("o")
    package = "$PackageRoot"
    target = if ($TargetRoot) { "$TargetRoot" } else { "" }
    overall = $Overall
    suites = $allSuites
}

if ($Json) {
    $Report | ConvertTo-Json -Depth 8
} else {
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
    Write-Host ""
    Write-Host "=================================================="
    Write-Host "  Integration Test Suite Report"
    Write-Host "--------------------------------------------------"
    Write-Host "  Package: $PackageRoot"
    if ($TargetRoot) { Write-Host "  Target: $TargetRoot" }
    else { Write-Host "  Target: (not provided; takeover readiness skipped)" }
    Write-Host "  Overall: $overallStatus"
    Write-Host "  Total: $totalPass pass | $totalWarn warning | $totalError error | $totalInfo info"
    Write-Host "=================================================="
    Write-Host ""

    foreach ($s in $allSuites) {
        $icon = Get-SuiteIcon -Status $s.status
        Write-Host "  $icon $($s.name): pass=$($s.summary.pass) warn=$($s.summary.warning) err=$($s.summary.error)"
    }
    Write-Host ""
}

if ($globalFailed) { exit 1 }
if ($FailOnWarning -and $totalWarn -gt 0) { exit 1 }
exit 0
