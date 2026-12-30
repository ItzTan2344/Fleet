# Helpers for the other scripts: finds Blood and runs several commands, only a few at a time so a laptop stays usable.
$bloodRoot = Split-Path $PSScriptRoot
$bloodExe = (Get-Command blood -ErrorAction SilentlyContinue).Source
if (-not $bloodExe) { $bloodExe = "$env:LOCALAPPDATA\Programs\Blood\bin\blood.exe" }
if (-not (Test-Path $bloodExe)) { throw 'Blood is not installed. See the README.' }
# As fast as using every core, with less heat. It does not change memory.
if (-not $env:BLOOD_JOBS) { $env:BLOOD_JOBS = 4 }

$running = New-Object Collections.ArrayList

# Agents in several chats and checkouts build at once, and each build can take 2 GB. Only one goes at a time.
# The same process can enter again. Call ReleaseMutex on what this returns.
function Enter-Turn {
    $turn = New-Object Threading.Mutex $false, 'fleet-check'
    try {
        if (-not $turn.WaitOne(0)) {
            Write-Host 'Waiting for another Fleet build or check to finish'
            [void]$turn.WaitOne()
        }
    } catch [Threading.AbandonedMutexException] {}
    $turn
}

# Waits until fewer than $AtOnce of the commands started here are still running, then starts this one.
function Start-Quiet([string]$Name, [string]$Exe, [string[]]$Arguments, [int]$AtOnce = 6) {
    while (@($running | Where-Object { -not $_.HasExited }).Count -ge $AtOnce) { Start-Sleep -Milliseconds 50 }
    $i = New-Object Diagnostics.ProcessStartInfo $Exe, (($Arguments | ForEach-Object { "`"$_`"" }) -join ' ')
    $i.WorkingDirectory = $bloodRoot
    $i.UseShellExecute = $false
    $i.CreateNoWindow = $true
    $i.RedirectStandardOutput = $true
    $i.RedirectStandardError = $true
    $p = [Diagnostics.Process]::Start($i)
    [void]$running.Add($p)
    # Read while it runs, so a full pipe cannot block it.
    [pscustomobject]@{ Name = $Name; Process = $p; Out = $p.StandardOutput.ReadToEndAsync(); Err = $p.StandardError.ReadToEndAsync(); Clock = [Diagnostics.Stopwatch]::StartNew() }
}

# One at a time: a single build can take 2 GB.
function Start-Blood([string]$Name, [string[]]$Arguments) { Start-Quiet $Name $bloodExe $Arguments 1 }

# One line for each that worked, the whole output of each that did not. Returns whether all worked.
function Wait-Blood($Jobs) {
    $good = $true
    foreach ($j in $Jobs) {
        $j.Process.WaitForExit()
        $took = [math]::Round(($j.Process.ExitTime - $j.Process.StartTime).TotalSeconds, 1)
        if ($j.Process.ExitCode -eq 0) {
            $said = if ($j.Name -like 'drive*') { ' ' + $j.Out.Result.Trim() } else { '' }
            Write-Host "ok: $($j.Name) (${took}s)$said"
        }
        else { $good = $false; Write-Host "FAILED: $($j.Name) (${took}s)`n$($j.Out.Result)$($j.Err.Result)" }
    }
    $good
}
