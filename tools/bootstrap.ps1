$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$version = '4.5.1-stable'
$baseUrl = "https://github.com/godotengine/godot-builds/releases/download/$version"
$engineZip = Join-Path $PSScriptRoot 'godot-win64.zip'
$templateZip = Join-Path $PSScriptRoot 'export-templates.tpz'
$engineHash = 'DEFCCC78669E644861B4247626B01AE362CD9F23975EDF19C8BFD2EB1F6A1783'
$templateHash = '1998AF37F1387684E2C211CDB483DAF492FC64DC6B12096BDDCDCA25B6910C86'
function Get-VerifiedFile([string]$Uri, [string]$Destination, [string]$Hash) {
    if (-not (Test-Path -LiteralPath $Destination)) { Invoke-WebRequest -Uri $Uri -OutFile $Destination }
    if ((Get-FileHash -Algorithm SHA256 -LiteralPath $Destination).Hash -ne $Hash) { throw "SHA-256 mismatch: $Destination" }
}
Get-VerifiedFile "$baseUrl/Godot_v${version}_win64.exe.zip" $engineZip $engineHash
Expand-Archive -LiteralPath $engineZip -DestinationPath (Join-Path $PSScriptRoot 'godot') -Force
Get-VerifiedFile "$baseUrl/Godot_v${version}_export_templates.tpz" $templateZip $templateHash
Add-Type -AssemblyName System.IO.Compression.FileSystem
$archive = [IO.Compression.ZipFile]::OpenRead($templateZip)
try {
    foreach ($name in @('windows_release_x86_64.exe','windows_debug_x86_64.exe','version.txt')) {
        $entry = $archive.Entries | Where-Object { $_.Name -eq $name } | Select-Object -First 1
        if (-not $entry) { throw "Missing template: $name" }
        [IO.Compression.ZipFileExtensions]::ExtractToFile($entry, (Join-Path $PSScriptRoot $name), $true)
    }
} finally { $archive.Dispose() }
Write-Output "Godot $version ready in $projectRoot"
