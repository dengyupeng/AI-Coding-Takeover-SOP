param(
    [Parameter(Mandatory=$true)]
    [string]$PackageRoot,

    [switch]$Json,
    [switch]$FailOnWarning,
    [switch]$ShowDetails,
    [switch]$Help
)

$ErrorActionPreference = "Stop"

if ($Help) {
    @"
Usage:
  test-link-validity.ps1 -PackageRoot PATH [-Json] [-FailOnWarning] [-ShowDetails]

Aliases:
  -PackageRoot PATH
  -Json
  -FailOnWarning
  -ShowDetails

Description:
  Scans all .md files for Markdown internal links, resolves relative paths,
  and verifies that linked target files exist.
  Skips external URLs (http/https/ftp/mailto) and pure anchor-only links (#).
"@ | Write-Host
    exit 0
}

$PackageRoot = Resolve-Path $PackageRoot

$Results = New-Object System.Collections.Generic.List[object]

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

# Regex patterns for Markdown links
$inlineLinkPattern = '\[([^\]]*)\]\(([^)]+)\)'
$refLinkPattern = '\[([^\]]*)\]\[([^\]]*)\]'
$refDefPattern = '^\s*\[([^\]]+)\]:\s*(.+?)(?:\s+"[^"]*")?\s*$'

$allMdFiles = Get-ChildItem -Path $PackageRoot -Filter "*.md" -Recurse
$totalFiles = $allMdFiles.Count
$totalLinks = 0
$brokenLinks = 0
$validLinks = 0
$skippedExternal = 0
$skippedAnchors = 0

Add-Result "info" "links" "scan-start" "Scanning $totalFiles .md files for internal links." "" ""

# Reference definitions are collected per file via $localRefs below

foreach ($file in $allMdFiles) {
    $content = Get-Content -LiteralPath $file.FullName -Raw -Encoding UTF8 -ErrorAction SilentlyContinue
    if (-not $content) { continue }

    $relativePath = $file.FullName.Replace("$PackageRoot\", "").Replace("\", "/")
    $fileDir = Split-Path -Parent $file.FullName

    # Extract reference definitions
    $refDefMatches = [regex]::Matches($content, $refDefPattern, [System.Text.RegularExpressions.RegexOptions]::Multiline)
    $localRefs = @{}
    foreach ($m in $refDefMatches) {
        $refId = $m.Groups[1].Value.Trim().ToLower()
        $refUrl = $m.Groups[2].Value.Trim()
        $localRefs[$refId] = $refUrl
    }

    # ── Check inline links: [text](url) ──
    $inlineMatches = [regex]::Matches($content, $inlineLinkPattern)
    foreach ($m in $inlineMatches) {
        $linkText = $m.Groups[1].Value
        $linkUrl = $m.Groups[2].Value.Trim()

        # Skip empty links
        if (-not $linkUrl) { continue }

        # Skip external URLs
        if ($linkUrl -match '^https?://' -or $linkUrl -match '^ftp://' -or $linkUrl -match '^mailto:') {
            $skippedExternal++
            if ($ShowDetails) { Add-Result "info" "links" "external" "External link skipped: $linkUrl" "$relativePath" "" }
            continue
        }

        # Skip anchor-only links
        if ($linkUrl -match '^#') {
            $skippedAnchors++
            continue
        }

        $totalLinks++

        # Handle links with anchors: path.md#section
        $cleanedUrl = $linkUrl -replace '#.*$', ''

        # Skip if cleaned URL is empty (pure anchor)
        if (-not $cleanedUrl) {
            $skippedAnchors++
            continue
        }

        # Resolve relative path
        try {
            $resolvedPath = [System.IO.Path]::GetFullPath([System.IO.Path]::Combine($fileDir, $cleanedUrl))
        } catch {
            $brokenLinks++
            Add-Result "error" "links" "broken" "Cannot resolve path: [$linkText]($linkUrl)" "$relativePath" "Fix or remove this link."
            continue
        }

        if (Test-Path -LiteralPath $resolvedPath -PathType Leaf) {
            $validLinks++
            if ($ShowDetails) { Add-Result "pass" "links" "valid" "Valid link: [$linkText]($linkUrl)" "$relativePath" "" }
        } else {
            $brokenLinks++
            $resolvedRel = $resolvedPath.Replace("$PackageRoot\", "").Replace("\", "/")
            Add-Result "error" "links" "broken" "Broken link: [$linkText]($linkUrl) -> $resolvedRel (not found)" "$relativePath" "Fix path or create the target file."
        }
    }

    # ── Check reference-style links: [text][ref] ──
    $refLinkMatches = [regex]::Matches($content, $refLinkPattern)
    foreach ($m in $refLinkMatches) {
        $linkText = $m.Groups[1].Value
        $refId = $m.Groups[2].Value.Trim().ToLower()

        if (-not $refId) { continue }

        # Try to find reference definition
        $targetUrl = $localRefs[$refId]
        if (-not $targetUrl) { continue }

        # Skip external URLs
        if ($targetUrl -match '^https?://' -or $targetUrl -match '^ftp://' -or $targetUrl -match '^mailto:') {
            $skippedExternal++
            continue
        }

        $totalLinks++
        $cleanedUrl = $targetUrl -replace '#.*$', ''

        if (-not $cleanedUrl) {
            $skippedAnchors++
            continue
        }

        try {
            $resolvedPath = [System.IO.Path]::GetFullPath([System.IO.Path]::Combine($fileDir, $cleanedUrl))
        } catch {
            $brokenLinks++
            Add-Result "error" "links" "broken-ref" "Cannot resolve reference link: [$linkText][$refId] -> $targetUrl" "$relativePath" "Fix or remove this reference."
            continue
        }

        if (Test-Path -LiteralPath $resolvedPath -PathType Leaf) {
            $validLinks++
        } else {
            $brokenLinks++
            $resolvedRel = $resolvedPath.Replace("$PackageRoot\", "").Replace("\", "/")
            Add-Result "error" "links" "broken-ref" "Broken reference link: [$linkText][$refId] -> $resolvedRel (not found)" "$relativePath" "Fix path or create the target file."
        }
    }
}

# ── Summary ──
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
        total_files_scanned = $totalFiles
        total_internal_links = $totalLinks
        valid_links = $validLinks
        broken_links = $brokenLinks
        skipped_external = $skippedExternal
        skipped_anchor_only = $skippedAnchors
    }
    results = $Results
}

if ($Json) {
    $Payload | ConvertTo-Json -Depth 8
} else {
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
    Write-Host "=================================================="
    Write-Host "  Internal Link Validity Check"
    Write-Host "--------------------------------------------------"
    Write-Host "  Target: $PackageRoot"
    Write-Host "  Status: $Status"
    Write-Host "  Summary: $passCount pass, $warningCount warning, $errorCount error, $infoCount info"
    Write-Host "  Files scanned: $totalFiles"
    Write-Host "  Internal links: $totalLinks | Valid: $validLinks | Broken: $brokenLinks"
    Write-Host "  Skipped: $skippedExternal external, $skippedAnchors anchor-only"
    Write-Host "=================================================="
    Write-Host ""

    if ($brokenLinks -gt 0) {
        Write-Host "--- Broken Links ---"
        foreach ($r in $Results) {
            if ($r.level -eq "error") {
                Write-Host "[$($r.level.ToUpper())] $($r.message)"
                Write-Host "  File: $($r.path)"
                if ($r.recommendation) { Write-Host "  Fix: $($r.recommendation)" }
            }
        }
    } elseif ($brokenLinks -eq 0 -and $totalLinks -gt 0) {
        Write-Host "All internal links are valid."
    } else {
        Write-Host "No internal links found."
    }
}

if ($errorCount -gt 0) { exit 1 }
if ($FailOnWarning -and $warningCount -gt 0) { exit 1 }
exit 0
