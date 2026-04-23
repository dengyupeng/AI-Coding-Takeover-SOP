param(
    [string]$PackagePath
)

$ErrorActionPreference = "Stop"

if (!$PackagePath) {
    $PackagePath = Resolve-Path (Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) "..")
}

$PackageRoot = (Resolve-Path -LiteralPath $PackagePath).Path
$ManifestPath = Join-Path $PackageRoot "PACKAGE_MANIFEST.json"
$HashesPath = Join-Path $PackageRoot "PACKAGE_HASHES.json"

if (!(Test-Path -LiteralPath $ManifestPath)) {
    throw "PACKAGE_MANIFEST.json not found at $ManifestPath"
}

$Manifest = Get-Content -LiteralPath $ManifestPath -Raw | ConvertFrom-Json
$ExcludedFiles = @("PACKAGE_HASHES.json")
$Files = [ordered]@{}

foreach ($File in @($Manifest.required_files)) {
    if ($ExcludedFiles -contains $File) {
        continue
    }

    $Path = Join-Path $PackageRoot $File
    if (Test-Path -LiteralPath $Path) {
        $Files[$File] = (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant()
    }
}

$Payload = [ordered]@{
    schema_version = 1
    package = $Manifest.name
    version = $Manifest.version
    algorithm = "SHA256"
    generated_at_utc = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
    hash_source = "PACKAGE_MANIFEST.json required_files excluding PACKAGE_HASHES.json"
    excluded_files = $ExcludedFiles
    files = $Files
}

$JsonText = $Payload | ConvertTo-Json -Depth 8
Set-Content -LiteralPath $HashesPath -Value $JsonText -Encoding UTF8
Write-Host "Updated $HashesPath"
Write-Host "Hashed $($Files.Count) file(s)."
