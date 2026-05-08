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
  and verifies that linked target files exist. Also checks path-like file
  references wrapped in backticks such as `README.md` or `scripts/foo.ps1`.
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
$codeRefPattern = '`([^`\r\n]+)`'
$pathLikeExtensions = @("md", "json", "ps1", "sh", "yml", "yaml", "txt", "env", "xml", "csv")
$generatedCodeRefPatterns = @(
    '^takeover-pack/',
    '(^|/)(TAKEOVER_BRIEF|TAKEOVER_MANIFEST)\.(md|json)$',
    '(^|/)(PLAN|progress|tasks|workspace\.config)\.(md|json)$'
)

$allMdFiles = Get-ChildItem -Path $PackageRoot -Filter "*.md" -Recurse
$allFiles = Get-ChildItem -Path $PackageRoot -File -Recurse
$basenameIndex = @{}
foreach ($packageFile in $allFiles) {
    $leaf = $packageFile.Name.ToLowerInvariant()
    if (-not $basenameIndex.ContainsKey($leaf)) {
        $basenameIndex[$leaf] = New-Object System.Collections.Generic.List[string]
    }
    $basenameIndex[$leaf].Add($packageFile.FullName)
}
$totalFiles = $allMdFiles.Count
$totalMarkdownLinks = 0
$totalCodeRefs = 0
$brokenLinks = 0
$validLinks = 0
$skippedExternal = 0
$skippedAnchors = 0
$skippedCodeRefs = 0

function Test-PathLikeCodeRef {
    param([Parameter(Mandatory=$true)][string]$Token)

    $candidate = $Token.Trim()
    if (-not $candidate) { return $false }
    if ($candidate -match '[<>\*\{\}]') { return $false }
    if ($candidate -match '\s') { return $false }
    if ($candidate -match '^[-/]{1,2}[A-Za-z0-9]') { return $false }
    if ($candidate -match '^(http|https|ftp|mailto):') { return $false }
    if ($candidate -match '^\.[A-Za-z0-9.\-]+$') { return $false }
    if ($candidate -match '\.(md|json|ps1|sh|yml|yaml|txt|env|xml|csv)/') { return $false }

    $leaf = ($candidate.Replace('\', '/') -split '/')[-1]
    if (-not $leaf) { return $false }
    if ($leaf.ToLowerInvariant().EndsWith(".schema.json")) { return $true }
    if ($leaf.ToLowerInvariant().EndsWith(".env.example")) { return $true }

    $parts = $leaf.Split('.')
    if ($parts.Count -lt 2) { return $false }
    return $pathLikeExtensions -contains $parts[-1].ToLowerInvariant()
}

function Test-SkippedCodeRef {
    param([Parameter(Mandatory=$true)][string]$Token)

    $candidate = $Token.Trim().Replace('\', '/')
    foreach ($pattern in $generatedCodeRefPatterns) {
        if ($candidate -match $pattern) {
            return $true
        }
    }

    return $false
}

function Resolve-CodeRefPath {
    param(
        [Parameter(Mandatory=$true)][string]$Token,
        [Parameter(Mandatory=$true)][string]$FileDir,
        [Parameter(Mandatory=$true)][string]$SourceFile
    )

    $candidate = $Token.Trim() -replace '#.*$', ''
    $candidate = $candidate -replace '^[.][\\/]', ''
    $candidate = $candidate.Replace('\', '/')
    if ($candidate.StartsWith("AI-Coding-Takeover-SOP/")) {
        $candidate = $candidate.Substring("AI-Coding-Takeover-SOP/".Length)
    }

    $pathOptions = New-Object System.Collections.Generic.List[string]
    $candidateLeaf = [System.IO.Path]::GetFileName($candidate).ToLowerInvariant()
    $templateRoot = Join-Path $PackageRoot "templates"
    $workspaceTemplateRoot = Join-Path $templateRoot "workspace"
    $hasSlash = $candidate -match '[\\/]'
    $isSkillShortRef = $candidate -match '^[^/]+/SKILL\.md$'
    $isExplicitPackageRef = $candidate -match '^(scripts|skills|specification|templates|takeover-pack)/'
    $isTemplateScopedDocRef = $candidate -match '^docs/' -and (
        $SourceFile.StartsWith($templateRoot, [System.StringComparison]::OrdinalIgnoreCase) -or
        $SourceFile.StartsWith($workspaceTemplateRoot, [System.StringComparison]::OrdinalIgnoreCase)
    )
    $isUniqueBareRef = ($candidate -notmatch '[\\/]') -and $basenameIndex.ContainsKey($candidateLeaf) -and $basenameIndex[$candidateLeaf].Count -eq 1

    if (Test-SkippedCodeRef -Token $candidate) {
        return [pscustomobject]@{ found = $false; skipped = $true; path = "" }
    }
    if ($hasSlash -and -not ($isExplicitPackageRef -or $isTemplateScopedDocRef -or $isSkillShortRef)) {
        return [pscustomobject]@{ found = $false; skipped = $true; path = "" }
    }
    if ((-not $hasSlash) -and -not $isUniqueBareRef) {
        return [pscustomobject]@{ found = $false; skipped = $true; path = "" }
    }

    if ([System.IO.Path]::IsPathRooted($candidate)) {
        $pathOptions.Add($candidate)
    } else {
        $pathOptions.Add([System.IO.Path]::GetFullPath([System.IO.Path]::Combine($FileDir, $candidate)))
        $pathOptions.Add([System.IO.Path]::GetFullPath([System.IO.Path]::Combine($PackageRoot, $candidate)))
        if ($isSkillShortRef) {
            $pathOptions.Add([System.IO.Path]::GetFullPath([System.IO.Path]::Combine((Join-Path $PackageRoot "skills"), $candidate)))
        }

        if ($SourceFile.StartsWith($templateRoot, [System.StringComparison]::OrdinalIgnoreCase)) {
            $pathOptions.Add([System.IO.Path]::GetFullPath([System.IO.Path]::Combine($templateRoot, $candidate)))
        }
        if ($SourceFile.StartsWith($workspaceTemplateRoot, [System.StringComparison]::OrdinalIgnoreCase)) {
            $pathOptions.Add([System.IO.Path]::GetFullPath([System.IO.Path]::Combine($workspaceTemplateRoot, $candidate)))
        }
        if ($isTemplateScopedDocRef) {
            $pathOptions.Add([System.IO.Path]::GetFullPath([System.IO.Path]::Combine($templateRoot, $candidate)))
            $pathOptions.Add([System.IO.Path]::GetFullPath([System.IO.Path]::Combine($workspaceTemplateRoot, $candidate)))
        }
        if (($candidate -notmatch '[\\/]') -and $basenameIndex.ContainsKey($candidateLeaf) -and $basenameIndex[$candidateLeaf].Count -eq 1) {
            $pathOptions.Add($basenameIndex[$candidateLeaf][0])
        }
    }

    foreach ($pathOption in $pathOptions | Select-Object -Unique) {
        if (Test-Path -LiteralPath $pathOption -PathType Leaf) {
            return [pscustomobject]@{ found = $true; skipped = $false; path = $pathOption }
        }
    }

    return [pscustomobject]@{ found = $false; skipped = $false; path = $pathOptions[0] }
}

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

        $totalMarkdownLinks++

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

        $totalMarkdownLinks++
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

    $codeRefMatches = [regex]::Matches($content, $codeRefPattern)
    foreach ($m in $codeRefMatches) {
        $codeRef = $m.Groups[1].Value.Trim()
        if (-not (Test-PathLikeCodeRef $codeRef)) {
            $skippedCodeRefs++
            continue
        }

        try {
            $resolvedCodeRef = Resolve-CodeRefPath -Token $codeRef -FileDir $fileDir -SourceFile $file.FullName
        } catch {
            $brokenLinks++
            $message = "Cannot resolve code-formatted file reference: ``{0}``" -f $codeRef
            Add-Result "error" "links" "broken-code-ref" $message "$relativePath" "Fix the file reference or remove it."
            continue
        }

        if ($resolvedCodeRef.skipped) {
            $skippedCodeRefs++
            continue
        }

        $totalCodeRefs++

        if ($resolvedCodeRef.found) {
            $validLinks++
            if ($ShowDetails) {
                $message = "Valid code-formatted file reference: ``{0}``" -f $codeRef
                Add-Result "pass" "links" "valid-code-ref" $message "$relativePath" ""
            }
        } else {
            $brokenLinks++
            $resolvedRel = $resolvedCodeRef.path.Replace("$PackageRoot\", "").Replace("\", "/")
            $message = "Broken code-formatted file reference: ``{0}`` -> {1} (not found)" -f $codeRef, $resolvedRel
            Add-Result "error" "links" "broken-code-ref" $message "$relativePath" "Fix path or create the target file."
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
        total_internal_links = $totalMarkdownLinks
        total_markdown_links = $totalMarkdownLinks
        total_code_refs = $totalCodeRefs
        valid_links = $validLinks
        broken_links = $brokenLinks
        skipped_external = $skippedExternal
        skipped_anchor_only = $skippedAnchors
        skipped_code_refs = $skippedCodeRefs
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
    Write-Host "  Markdown links: $totalMarkdownLinks | Code refs: $totalCodeRefs | Valid: $validLinks | Broken: $brokenLinks"
    Write-Host "  Skipped: $skippedExternal external, $skippedAnchors anchor-only, $skippedCodeRefs non-path code refs"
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
    } elseif ($brokenLinks -eq 0 -and ($totalMarkdownLinks -gt 0 -or $totalCodeRefs -gt 0)) {
        Write-Host "All internal links and code-formatted file references are valid."
    } else {
        Write-Host "No internal links or code-formatted file references found."
    }
}

if ($errorCount -gt 0) { exit 1 }
if ($FailOnWarning -and $warningCount -gt 0) { exit 1 }
exit 0
