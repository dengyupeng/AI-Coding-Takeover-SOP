param(
    [Alias("P")]
    [string]$Preset = "",
    [Alias("T")]
    [string]$TargetPath = "",
    [string]$ConfigPath = ".\takeover.config.json",
    [Alias("D")]
    [string]$SourceDocsPath = "",
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"

function Resolve-PresetAlias {
    param(
        [string]$Value
    )

    if ([string]::IsNullOrWhiteSpace($Value)) {
        return ""
    }

    switch ($Value.Trim().ToLowerInvariant()) {
        "new" { return "new_project" }
        "new_project" { return "new_project" }
        "existing" { return "existing_project" }
        "existing_project" { return "existing_project" }
        "docs" { return "source_docs_project" }
        "source_docs" { return "source_docs_project" }
        "source_docs_project" { return "source_docs_project" }
        default {
            throw "Unsupported preset: $Value. Use existing, new, docs, existing_project, new_project, or source_docs_project."
        }
    }
}

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$Generator = Join-Path $ScriptDir "new-takeover-config.ps1"
$Bootstrap = Join-Path $ScriptDir "..\takeover.ps1"
$ResolvedPreset = Resolve-PresetAlias -Value $Preset

$GeneratorArgs = @{
    OutputPath = $ConfigPath
    DryRun = $DryRun
}

if (![string]::IsNullOrWhiteSpace($ResolvedPreset)) {
    $GeneratorArgs.Preset = $ResolvedPreset
}
if (![string]::IsNullOrWhiteSpace($TargetPath)) {
    $GeneratorArgs.TargetPath = $TargetPath
}
if (![string]::IsNullOrWhiteSpace($SourceDocsPath)) {
    $GeneratorArgs.SourceDocsPath = $SourceDocsPath
}

& $Generator @GeneratorArgs
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

if ($DryRun) { exit 0 }

& $Bootstrap $ConfigPath
exit $LASTEXITCODE
