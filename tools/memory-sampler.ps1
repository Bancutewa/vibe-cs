param([int]$ProcessId, [string]$OutputPath)
$ErrorActionPreference = 'Stop'
$lastCpu = 0.0
$lastTime = [DateTime]::UtcNow
$cores = [Environment]::ProcessorCount
while ($true) {
    Start-Sleep -Milliseconds 1000
    try {
        $process = Get-Process -Id $ProcessId -ErrorAction Stop
        $now = [DateTime]::UtcNow
        $cpu = $process.TotalProcessorTime.TotalSeconds
        $elapsed = ($now - $lastTime).TotalSeconds
        $percent = if ($lastCpu -gt 0 -and $elapsed -gt 0) { [Math]::Min(100.0, [Math]::Max(0.0, ($cpu-$lastCpu)/$elapsed/$cores*100.0)) } else { $null }
        $record = @{ pid=$ProcessId; working_set_mb=$process.WorkingSet64/1MB; private_mb=$process.PrivateMemorySize64/1MB; cpu_percent=$percent; timestamp_utc=$now.ToString('o') }
        $tempPath = $OutputPath + '.tmp'
        [IO.File]::WriteAllText($tempPath, ($record | ConvertTo-Json -Compress))
        Move-Item -LiteralPath $tempPath -Destination $OutputPath -Force
        $lastCpu = $cpu
        $lastTime = $now
    } catch [Microsoft.PowerShell.Commands.ProcessCommandException] { break }
      catch { if (-not (Get-Process -Id $ProcessId -ErrorAction SilentlyContinue)) { break } }
}
