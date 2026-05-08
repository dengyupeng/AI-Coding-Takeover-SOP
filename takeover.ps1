param(
    [string]$ConfigPath = ".\takeover.config.json",
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$BootstrapScript = Join-Path $ScriptDir "scripts\bootstrap-project-takeover.ps1"

& $BootstrapScript -ConfigPath $ConfigPath -DryRun:$DryRun
exit $LASTEXITCODE
