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
    [switch]$SkipSensitiveScan,
    [switch]$FailOnSensitiveContent,
    [int]$TokenWarningThreshold = 80000,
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

# Sensitive pattern definitions (inspired by Secretlint)
$SensitivePatterns = @(
    @{ Name = "AWS Access Key"; Pattern = "AKIA[0-9A-Z]{16}" }
    @{ Name = "AWS Secret Key"; Pattern = "(?i)aws_secret[_]?access[_]?key[^=]*=\s*['\""]?([a-zA-Z0-9/+=]{40})" }
    @{ Name = "Generic API Key"; Pattern = "(?i)(api[_-]?key|apikey)\s*[:=]\s*['\""]?[a-zA-Z0-9_\-\.]{16,}" }
    @{ Name = "Bearer Token"; Pattern = "(?i)bearer\s+[a-zA-Z0-9_\-\.=]{16,}" }
    @{ Name = "JWT Token"; Pattern = "eyJ[a-zA-Z0-9_\-]{20,}\.[a-zA-Z0-9_\-]{20,}\.[a-zA-Z0-9_\-]{20,}" }
    @{ Name = "Private Key"; Pattern = "-----BEGIN [A-Z]+ PRIVATE KEY-----" }
    @{ Name = "Password in Config"; Pattern = "(?i)(password|passwd|pwd)\s*[:=]\s*['\""]?[^\s''\""]{4,}" }
    @{ Name = "Slack Token"; Pattern = "xox[baprs]-[0-9a-zA-Z]{10,}" }
    @{ Name = "GitHub Token"; Pattern = "(?i)ghp_[a-zA-Z0-9]{36}" }
    @{ Name = "OpenAI API Key"; Pattern = "(?i)sk-[a-zA-Z0-9]{20,}" }
)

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

function Test-SensitiveContent {
    param(
        [Parameter(Mandatory=$true)][string]$Path,
        [string[]]$ExcludePatterns = @("*.hash", "*.lock", "PACKAGE_HASHES.json"),
        [string[]]$ExcludeDirectories = @(".git", "node_modules", "vendor", "dist", "build", ".next", ".nuxt", ".venv", "venv", "coverage", "takeover-pack"),
        [int]$MaxFileBytes = 1048576
    )

    $Hits = @()
    $RootPath = (Resolve-Path -LiteralPath $Path).Path.TrimEnd("\", "/")
    $RootPrefix = $RootPath + [System.IO.Path]::DirectorySeparatorChar
    $TextExtensions = @(
        ".txt", ".md", ".json", ".jsonc", ".yml", ".yaml", ".toml", ".xml",
        ".env", ".example", ".ini", ".conf", ".config",
        ".ps1", ".psm1", ".sh", ".bash", ".zsh",
        ".js", ".jsx", ".ts", ".tsx", ".mjs", ".cjs",
        ".php", ".py", ".rb", ".go", ".rs", ".java", ".cs",
        ".css", ".scss", ".html", ".vue", ".svelte"
    )

    $FilesToScan = Get-ChildItem -LiteralPath $RootPath -Recurse -File -Force -ErrorAction SilentlyContinue |
        Where-Object {
            $File = $_
            if ($File.Length -gt $MaxFileBytes) { return $false }

            $Relative = if ($File.FullName.StartsWith($RootPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
                $File.FullName.Substring($RootPrefix.Length).Replace("\", "/")
            } else {
                $File.FullName.Replace("\", "/")
            }

            $Segments = $Relative -split "/"
            foreach ($Segment in $Segments) {
                if ($ExcludeDirectories -contains $Segment) { return $false }
            }

            $ShouldExclude = $false
            foreach ($Exclude in $ExcludePatterns) {
                if ($File.Name -like $Exclude) { $ShouldExclude = $true; break }
            }
            if ($ShouldExclude) { return $false }

            $Extension = [System.IO.Path]::GetExtension($File.Name).ToLowerInvariant()
            return (($TextExtensions -contains $Extension) -or ($File.Name -like ".env*") -or ($File.Name -eq ".gitignore"))
        }

    foreach ($File in $FilesToScan) {
        try {
            $Content = Get-Content -LiteralPath $File.FullName -Raw -ErrorAction SilentlyContinue
            if (-not $Content) { continue }
            foreach ($Pattern in $SensitivePatterns) {
                $Matches = [regex]::Matches($Content, $Pattern.Pattern)
                if ($Matches.Count -gt 0) {
                    $Relative = if ($File.FullName.StartsWith($RootPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
                        $File.FullName.Substring($RootPrefix.Length).Replace("\", "/")
                    } else {
                        $File.FullName.Replace("\", "/")
                    }
                    $Hits += [pscustomobject]@{
                        File = $Relative
                        PatternName = $Pattern.Name
                        MatchCount = $Matches.Count
                    }
                }
            }
        } catch {
            # Skip files that can't be read
        }
    }

    return $Hits
}

function Get-TokenEstimate {
    param(
        [Parameter(Mandatory=$true)][string]$Path
    )

    $AllText = ""
    $Files = Get-ChildItem -Path $Path -Recurse -File -Filter "*.md" -ErrorAction SilentlyContinue
    foreach ($File in $Files) {
        try {
            $AllText += (Get-Content -LiteralPath $File.FullName -Raw -ErrorAction SilentlyContinue) + " "
        } catch {}
    }

    if (-not $AllText) { return 0 }

    # Simple estimation: ~1.3 tokens per word for English, ~1.5 for mixed Chinese-English
    $WordCount = ($AllText -split '\s+').Count
    $CharCount = $AllText.Length
    # Use character-based estimation for mixed content
    $EstimatedTokens = [math]::Round($CharCount / 2.5)

    return $EstimatedTokens
}

if (!(Test-Path -LiteralPath $TargetPath)) {
    throw "Target path does not exist: $TargetPath"
}

$TargetRoot = (Resolve-Path -LiteralPath $TargetPath).Path
$Scope = if (Test-Path -LiteralPath (Join-Path $TargetRoot "workspace.config.json")) { "workspace" } else { "project" }

if ($Scope -eq "project" -and ($FocusRepo -or $FocusSystem)) {
    throw "FocusRepo and FocusSystem are only valid when the target path is a workspace root."
}

# --- Sensitive Content Scan ---
if (!$SkipSensitiveScan) {
    Write-Host "Scanning for sensitive content..." -ForegroundColor Cyan
    $SensitiveHits = Test-SensitiveContent -Path $TargetRoot -ExcludePatterns @("*.hash", "*.lock", "PACKAGE_HASHES.json", "TAKEOVER_MANIFEST.json")
    if ($SensitiveHits.Count -gt 0) {
        Write-Host "Sensitive-looking content detected:" -ForegroundColor Yellow
        foreach ($Hit in $SensitiveHits) {
            Write-Host "  - [$($Hit.PatternName)] in $($Hit.File) ($($Hit.MatchCount) match(es))" -ForegroundColor Yellow
        }
        if ($FailOnSensitiveContent) {
            Write-Host "Refresh stopped because -FailOnSensitiveContent was set." -ForegroundColor Red
            exit 1
        }
        Write-Host "Refresh will continue. Review these files before sharing the generated takeover pack." -ForegroundColor Yellow
    } else {
        Write-Host "No sensitive content detected." -ForegroundColor Green
    }
} else {
    Write-Host "Skipped sensitive content scan."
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

    # --- Token Count (new) ---
    if (Test-Path -LiteralPath $OutputRoot) {
        $TokenEstimate = Get-TokenEstimate -Path $OutputRoot
        Write-Host ("Estimated tokens: {0:N0} (~{1:N0} chars)" -f $TokenEstimate, ($TokenEstimate * 2.5)) -ForegroundColor Cyan
        if ($TokenEstimate -gt $TokenWarningThreshold) {
            Write-Host "Token estimate exceeds $TokenWarningThreshold — consider using -FocusRepo or -FocusSystem to reduce pack size." -ForegroundColor Yellow
        }
    }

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
