# Private memory and CPU use of an app and the processes of the same name, over a few seconds.
# Child agents have other names, so they are not counted.
param([Parameter(Mandatory)][string]$Name, [int]$Seconds = 10)
function Read-Usage {
    $p = @(Get-Process | Where-Object ProcessName -eq $Name)
    if (-not $p) { throw "No process named '$Name'" }
    $ids = $p.Id
    $private = Get-CimInstance Win32_PerfRawData_PerfProc_Process | Where-Object { $ids -contains $_.IDProcess }
    [pscustomobject]@{ Cpu = ($p | Measure-Object CPU -Sum).Sum; MB = ($private | Measure-Object WorkingSetPrivate -Sum).Sum / 1MB; Count = $p.Count }
}
$a = Read-Usage; $clock = [Diagnostics.Stopwatch]::StartNew()
Start-Sleep -Seconds $Seconds
$t = $clock.Elapsed.TotalSeconds; $b = Read-Usage
[pscustomobject]@{ App = $Name; Processes = $b.Count; PrivateMB = [math]::Round($b.MB); CpuPercentOfOneCore = [math]::Round(100 * ($b.Cpu - $a.Cpu) / $t, 1) }
