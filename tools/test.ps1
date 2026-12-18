$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$engine = Join-Path $PSScriptRoot 'godot\Godot_v4.5.1-stable_win64_console.exe'
if (-not (Test-Path -LiteralPath $engine)) { throw 'Run tools/bootstrap.ps1 first.' }
& $engine --headless --path $projectRoot --editor --import --quit
if ($LASTEXITCODE -ne 0) { throw 'Import failed.' }
$testStarted = [DateTime]::UtcNow
& $engine --headless --fixed-fps 60 --path $projectRoot --quit-after 3000 -- --self-test
if ($LASTEXITCODE -ne 0) { throw 'Integration tests failed.' }
$testReport = Join-Path $projectRoot 'reports\self-test.json'
if (-not (Test-Path -LiteralPath $testReport)) { throw 'Self-test report missing.' }
if ((Get-Item -LiteralPath $testReport).LastWriteTimeUtc -lt $testStarted) { throw 'Self-test report is stale.' }
if ((Get-Content -Raw -LiteralPath $testReport | ConvertFrom-Json).failed -ne 0) { throw 'Self-test report contains failures.' }
