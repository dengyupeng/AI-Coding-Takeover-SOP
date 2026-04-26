param(
    [Parameter(Mandatory=$true)]
    [string]$TargetPath,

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
  test-integration.ps1 -TargetPath PATH [-Json] [-FailOnWarning]
                       [-SkipReadiness] [-SkipBilingual] [-SkipLinks]

Aliases:
  -TargetPath PATH
  -Json
  -FailOnWarning
  -SkipReadiness
  -SkipBilingual
  -SkipLinks

Description:
  Runs all Quality Assurance scripts sequentially and generates a unified
  integration test report. This is the one-command full validation suite.
"@ | Write-Host
    exit 0
}

$TargetPath = Resolve-Path $TargetPath
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

$SuiteResults = [ordered]@{
    generated_at = (Get-Date).ToString("o")
    target = "$TargetPath"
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

    Write-Host "[integration] Running $Name ..." -NoNewline

    $out = ""
    $err = ""
    $exitCode = 0

    $tmpOut = Join-Path $env:TEMP "sop_int_stdout_$([Guid]::NewGuid().ToString()).txt"
    $tmpErr = Join-Path $env:TEMP "sop_int_stderr_$([Guid]::NewGuid().ToString()).txt"

    try {
        $argList = @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", "$scriptPath") + $ScriptArgs + @("-Json")
        $proc = Start-Process -FilePath "powershell.exe" -ArgumentList $argList -NoNewWindow -Wait -PassThru -RedirectStandardOutput $tmpOut -RedirectStandardError $tmpErr

        $exitCode = $proc.ExitCode
        $out = Get-Content -Path $tmpOut -Raw -Encoding UTF8 -ErrorAction SilentlyContinue
        $err = Get-Content -Path $tmpErr -Raw -Encoding UTF8 -ErrorAction SilentlyContinue
    } catch {
        $exitCode = 2
        $err = $_.Exception.Message
    } finally {
        Remove-Item -Path $tmpOut, $tmpErr -ErrorAction SilentlyContinue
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

    if ($exitCode -eq 0) {
        Write-Host " OK (pass=$($summary.pass), warn=$($summary.warning), err=$($summary.error))"
    } else {
        Write-Host " FAILED (exit=$exitCode)"
    }

    return [ordered]@{
        name = $Name
        status = $status
        summary = $summary
        exit_code = $exitCode
        raw_results = $jsonObj
    }
}

# ── Run all suites ──
$allSuites = @()
$totalPass = 0; $totalWarn = 0; $totalError = 0; $totalInfo = 0
$globalFailed = $false

# 1. Package Integrity (uses -PackagePath, not -PackageRoot)
$pkg = Run-Suite -Name "package-integrity" -ScriptName "test-package-integrity.ps1" -ScriptArgs @("-PackagePath", "$TargetPath")
$allSuites += $pkg
$totalPass += $pkg.summary.pass; $totalWarn += $pkg.summary.warning; $totalError += $pkg.summary.error; $totalInfo += $pkg.summary.info
if ($pkg.exit_code -ne 0) { $globalFailed = $true }

# 2. Bilingual Sync
if (-not $SkipBilingual) {
    $bl = Run-Suite -Name "bilingual-sync" -ScriptName "test-bilingual-sync.ps1" -ScriptArgs @("-PackageRoot", "$TargetPath")
    $allSuites += $bl
    $totalPass += $bl.summary.pass; $totalWarn += $bl.summary.warning; $totalError += $bl.summary.error; $totalInfo += $bl.summary.info
    if ($bl.exit_code -ne 0) { $globalFailed = $true }
}

# 3. Link Validity
if (-not $SkipLinks) {
    $lv = Run-Suite -Name "link-validity" -ScriptName "test-link-validity.ps1" -ScriptArgs @("-PackageRoot", "$TargetPath")
    $allSuites += $lv
    $totalPass += $lv.summary.pass; $totalWarn += $lv.summary.warning; $totalError += $lv.summary.error; $totalInfo += $lv.summary.info
    if ($lv.exit_code -ne 0) { $globalFailed = $true }
}

# 4. Takeover Readiness (requires --target-path, not --package-root)
if (-not $SkipReadiness) {
    $tr = Run-Suite -Name "takeover-readiness" -ScriptName "test-takeover-readiness.ps1" -ScriptArgs @("-TargetPath", "$TargetPath")
    $allSuites += $tr
    $totalPass += $tr.summary.pass; $totalWarn += $tr.summary.warning; $totalError += $tr.summary.error; $totalInfo += $tr.summary.info
    if ($tr.exit_code -ne 0) { $globalFailed = $true }
}

# ── Overall status ──
if ($totalError -gt 0) { $overallStatus = "fail" }
elseif ($totalWarn -gt 0) { $overallStatus = "warning" }
else { $overallStatus = "pass" }

$Overall = [ordered]@{
    status = $overallStatus
    summary = [ordered]@{ pass = $totalPass; warning = $totalWarn; error = $totalError; info = $totalInfo }
}

$Report = [ordered]@{
    generated_at = (Get-Date).ToString("o")
    target = "$TargetPath"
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
    Write-Host "  Target: $TargetPath"
    Write-Host "  Overall: $overallStatus"
    Write-Host "  Total: $totalPass pass | $totalWarn warning | $totalError error | $totalInfo info"
    Write-Host "=================================================="
    Write-Host ""

    foreach ($s in $allSuites) {
        $icon = switch ($s.status) {
            "pass" { "[PASS]" }
            "warning" { "[WARN]" }
            "fail" { "[FAIL]" }
            "unknown" { "[????]" }
            default { "[SKIP]" }
        }
        Write-Host "  $icon $($s.name): pass=$($s.summary.pass) warn=$($s.summary.warning) err=$($s.summary.error)"
    }
    Write-Host ""
}

if ($globalFailed) { exit 1 }
if ($FailOnWarning -and $totalWarn -gt 0) { exit 1 }
exit 0
