$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$engine = Join-Path $PSScriptRoot 'godot\Godot_v4.5.1-stable_win64_console.exe'
if (-not (Test-Path -LiteralPath $engine)) { throw 'Run tools/bootstrap.ps1 first.' }
$buildDir = Join-Path $projectRoot 'build'
New-Item -ItemType Directory -Path $buildDir -Force | Out-Null
[IO.File]::WriteAllText((Join-Path $buildDir '.gdignore'), '')
& $engine --headless --path $projectRoot --editor --import --quit
if ($LASTEXITCODE -ne 0) { throw 'Godot import failed.' }
$testStarted = [DateTime]::UtcNow
& $engine --headless --fixed-fps 60 --path $projectRoot --quit-after 3000 -- --self-test
if ($LASTEXITCODE -ne 0) { throw 'Integration tests failed.' }
$testReport = Join-Path $projectRoot 'reports\self-test.json'
if (-not (Test-Path -LiteralPath $testReport)) { throw 'Self-test did not produce a report.' }
if ((Get-Item -LiteralPath $testReport).LastWriteTimeUtc -lt $testStarted) { throw 'Self-test report is stale; inspect compile/runtime errors.' }
if ((Get-Content -Raw -LiteralPath $testReport | ConvertFrom-Json).failed -ne 0) { throw 'Self-test report contains failures.' }
& $engine --headless --path $projectRoot --export-release 'Windows Desktop' (Join-Path $buildDir 'TacticalStrike.exe')
if ($LASTEXITCODE -ne 0) { throw 'Export failed.' }
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'memory-sampler.ps1') -Destination $buildDir -Force
Copy-Item -LiteralPath (Join-Path $projectRoot 'docs\GODOT_LICENSE.txt') -Destination $buildDir -Force
Copy-Item -LiteralPath (Join-Path $projectRoot 'docs\GODOT_COPYRIGHT.txt') -Destination $buildDir -Force
Copy-Item -LiteralPath (Join-Path $projectRoot 'docs\PLAY_WINDOWS.txt') -Destination (Join-Path $buildDir 'READ_FIRST.txt') -Force
Write-Output ('Build ready: ' + (Join-Path $buildDir 'TacticalStrike.exe'))
