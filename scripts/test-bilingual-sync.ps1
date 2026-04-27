param(
    [Parameter(Mandatory=$true)]
    [string]$PackageRoot,

    [switch]$Json,
    [switch]$FailOnWarning,
    [switch]$StrictStructure,
    [switch]$Help
)

$ErrorActionPreference = "Stop"

if ($Help) {
    @"
Usage:
  test-bilingual-sync.ps1 -PackageRoot PATH [-Json] [-FailOnWarning] [-StrictStructure]

Aliases:
  -PackageRoot PATH
  -Json
  -FailOnWarning
  -StrictStructure

Description:
  Checks all .zh-CN.md files against their EN .md counterparts.
  Reports missing pairs, timestamp drift (>1h), and section structure mismatches.
  Also detects orphan EN files that lack zh-CN translations.
  Timestamp drift and non-strict structure drift are advisory info by default.
"@ | Write-Host
    exit 0
}

$PackageRoot = Resolve-Path $PackageRoot

$Results = New-Object System.Collections.Generic.List[object]
$StrictStructureExceptions = @{}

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
    })
}

function Load-StrictStructureExceptions {
    param([Parameter(Mandatory=$true)][string]$RootPath)

    $manifestPath = Join-Path $RootPath "PACKAGE_MANIFEST.json"
    if (-not (Test-Path -LiteralPath $manifestPath)) {
        return @{}
    }

    try {
        $manifest = Get-Content -LiteralPath $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
        $entries = $manifest.qa.bilingual_sync.strict_structure_exceptions
        if ($null -eq $entries) {
            return @{}
        }

        $map = @{}
        foreach ($prop in $entries.PSObject.Properties) {
            $map[$prop.Name] = [string]$prop.Value
        }
        return $map
    } catch {
        Add-Result "info" "bilingual" "exception-config" "Could not parse strict structure exceptions from PACKAGE_MANIFEST.json: $($_.Exception.Message)" "PACKAGE_MANIFEST.json" ""
        return @{}
    }
}

$StrictStructureExceptions = Load-StrictStructureExceptions -RootPath $PackageRoot

# ── Step 1: Find all .zh-CN.md files ──
$zhCnFiles = Get-ChildItem -Path $PackageRoot -Filter "*.zh-CN.md" -Recurse | ForEach-Object {
    [pscustomobject]@{
        FullPath = $_.FullName
        RelativePath = $_.FullName.Replace("$PackageRoot\", "").Replace("\", "/")
        Name = $_.Name
        Directory = $_.DirectoryName
        BaseName = $_.Name -replace '\.zh-CN\.md$', ''
        LastWriteTime = $_.LastWriteTime
    }
}

$zhCnFileMap = @{}
foreach ($f in $zhCnFiles) {
    $zhCnFileMap[$f.RelativePath] = $f
}

# Track which pairs we have


Add-Result "info" "bilingual" "zh-cn-files" "Found $($zhCnFiles.Count) .zh-CN.md file(s)." "" ""

# ── Step 2: Check each .zh-CN.md for corresponding EN .md ──
$orphanZhCn = @()
$pairCount = 0

foreach ($z in $zhCnFiles) {
    $enPath = $z.FullPath -replace '\.zh-CN\.md$', '.md'
    $enRelativePath = $z.RelativePath -replace '\.zh-CN\.md$', '.md'

    if (Test-Path -LiteralPath $enPath) {
        $pairCount++
        $enFile = Get-Item -LiteralPath $enPath


        # Compare modification timestamps
        $timeDiff = $z.LastWriteTime - $enFile.LastWriteTime
        $absDiffSeconds = [Math]::Abs($timeDiff.TotalSeconds)

        if ($absDiffSeconds -gt 3600) {
            $newer = if ($timeDiff.TotalSeconds -gt 0) { "zh-CN" } else { "EN" }
            Add-Result "info" "bilingual" "timestamp-drift" "File pair has timestamp drift >1h ($($z.BaseName)): $newer is ${absDiffSeconds}s more recent." "$enRelativePath" "Timestamp drift is advisory only because checkout/copy tools rewrite file times."
        } else {
            Add-Result "pass" "bilingual" "timestamp-ok" "File pair ($($z.BaseName)) timestamps are within 1h." "$enRelativePath" ""
        }
    } else {
        $orphanZhCn += $z
        Add-Result "warning" "bilingual" "missing-en" "zh-CN file has no EN counterpart: $($z.RelativePath)" "$($z.RelativePath)" "Create $enRelativePath or mark as zh-CN-only."
    }
}

# Check root-level pairs that should exist based on FILES.zh-CN.md
Add-Result "info" "bilingual" "pairs-ok" "$pairCount file pair(s) with both EN and zh-CN versions." "" ""

# ── Step 3: Check orphan EN files (EN exists but no zh-CN) ──
$allMdFiles = Get-ChildItem -Path $PackageRoot -Filter "*.md" -Recurse | Where-Object { $_.Name -notmatch '\.zh-CN\.md$' }
$orphanEn = @()

foreach ($f in $allMdFiles) {
    $zhCnCandidate = $f.FullName -replace '\.md$', '.zh-CN.md'
    if (-not (Test-Path -LiteralPath $zhCnCandidate)) {
        $relativePath = $f.FullName.Replace("$PackageRoot\", "").Replace("\", "/")
        # Only report root-level .md files as orphans; sub-directory files are expected to be EN-only
        if ($relativePath -notmatch '/') {
            $orphanEn += $relativePath
            Add-Result "warning" "bilingual" "missing-zh-cn" "EN file has no zh-CN counterpart: $relativePath" "$relativePath" "Create $relativePath.zh-CN.md or mark as EN-only in FILES.zh-CN.md."
        }
    }
}

# ── Step 4: Section structure comparison for paired files ──
foreach ($z in $zhCnFiles) {
    $enPath = $z.FullPath -replace '\.zh-CN\.md$', '.md'
    if (-not (Test-Path -LiteralPath $enPath)) { continue }

    $enRelativePath = $z.RelativePath -replace '\.zh-CN\.md$', '.md'
    $enContent = Get-Content -LiteralPath $enPath -Raw -Encoding UTF8
    $zhContent = Get-Content -LiteralPath $z.FullPath -Raw -Encoding UTF8

    # Count and compare section headings
    $enHeadings = [regex]::Matches($enContent, '^(#{1,6})\s+(.+)$', [System.Text.RegularExpressions.RegexOptions]::Multiline)
    $zhHeadings = [regex]::Matches($zhContent, '^(#{1,6})\s+(.+)$', [System.Text.RegularExpressions.RegexOptions]::Multiline)

    $enH1 = ($enHeadings | Where-Object { $_.Groups[1].Value -eq "#" }).Count
    $zhH1 = ($zhHeadings | Where-Object { $_.Groups[1].Value -eq "#" }).Count
    $enH2 = ($enHeadings | Where-Object { $_.Groups[1].Value -eq "##" }).Count
    $zhH2 = ($zhHeadings | Where-Object { $_.Groups[1].Value -eq "##" }).Count
    $enH3 = ($enHeadings | Where-Object { $_.Groups[1].Value -eq "###" }).Count
    $zhH3 = ($zhHeadings | Where-Object { $_.Groups[1].Value -eq "###" }).Count

    $issues = @()
    if ($enH1 -ne $zhH1) { $issues += "H1: EN=$enH1 vs ZH=$zhH1" }
    if ($enH2 -ne $zhH2) { $issues += "H2: EN=$enH2 vs ZH=$zhH2" }
    if ($enH3 -ne $zhH3) { $issues += "H3: EN=$enH3 vs ZH=$zhH3" }

    if ($issues.Count -gt 0) {
        $exceptionReason = $null
        if ($StrictStructureExceptions.ContainsKey($enRelativePath)) {
            $exceptionReason = $StrictStructureExceptions[$enRelativePath]
        }

        if ($exceptionReason) {
            Add-Result "info" "bilingual" "structure-exception" "Section count mismatch in $($z.BaseName) is allowlisted: $($issues -join '; ')" "$enRelativePath" $exceptionReason
        } else {
            $Level = if ($StrictStructure) { "warning" } else { "info" }
            Add-Result $Level "bilingual" "structure-drift" "Section count mismatch in $($z.BaseName): $($issues -join '; ')" "$enRelativePath" "Align section structure between EN and zh-CN versions, or run without -StrictStructure when the divergence is intentional."
        }
    } else {
        Add-Result "pass" "bilingual" "structure-ok" "Section structure matches for $($z.BaseName) (H1=$enH1, H2=$enH2, H3=$enH3)." "$enRelativePath" ""
    }
}

# ── Step 5: Count and report ──
$passCount = 0; $warningCount = 0; $errorCount = 0; $infoCount = 0

foreach ($r in $Results) {
    switch ($r.level) {
        "pass" { $passCount++ }
        "warning" { $warningCount++ }
        "error" { $errorCount++ }
        "info" { $infoCount++ }
    }
}

if ($errorCount -gt 0) { $Status = "fail" }
elseif ($warningCount -gt 0) { $Status = "warning" }
else { $Status = "pass" }

$Payload = [ordered]@{
    target = "$PackageRoot"
    status = $Status
    summary = [ordered]@{
        pass = $passCount
        warning = $warningCount
        error = $errorCount
        info = $infoCount
    }
    details = [ordered]@{
        total_zh_cn_files = $zhCnFiles.Count
        paired_files = $pairCount
        orphan_zh_cn = $orphanZhCn.Count
        orphan_en = $orphanEn.Count
    }
    results = $Results
}

if ($Json) {
    $Payload | ConvertTo-Json -Depth 8
} else {
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
    Write-Host "=================================================="
    Write-Host "  Bilingual Sync Check"
    Write-Host "--------------------------------------------------"
    Write-Host "  Target: $PackageRoot"
    Write-Host "  Status: $Status"
    Write-Host "  Summary: $passCount pass, $warningCount warning, $errorCount error, $infoCount info"
    Write-Host "  zh-CN files: $($zhCnFiles.Count) | Paired: $pairCount | Orphan zh-CN: $($orphanZhCn.Count) | Orphan EN: $($orphanEn.Count)"
    Write-Host "=================================================="
    Write-Host ""

    if ($warningCount -gt 0 -or $errorCount -gt 0) {
        Write-Host "--- Issues ---"
        foreach ($r in $Results) {
            if ($r.level -eq "pass" -or $r.level -eq "info") { continue }
            Write-Host "[$($r.level.ToUpper())] $($r.area) - $($r.item): $($r.message)"
            if ($r.path) { Write-Host "  Path: $($r.path)" }
            if ($r.recommendation) { Write-Host "  Recommendation: $($r.recommendation)" }
        }
    }

    if ($orphanZhCn.Count -gt 0) {
        Write-Host ""
        Write-Host "--- Orphan zh-CN files (missing EN counterpart) ---"
        foreach ($o in $orphanZhCn) {
            Write-Host "  $($o.RelativePath)"
        }
    }

    if ($orphanEn.Count -gt 0) {
        Write-Host ""
        Write-Host "--- Orphan EN files (missing zh-CN counterpart) ---"
        foreach ($o in $orphanEn) {
            Write-Host "  $o"
        }
    }
}

if ($errorCount -gt 0) { exit 1 }
if ($FailOnWarning -and $warningCount -gt 0) { exit 1 }
exit 0
