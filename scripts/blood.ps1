# Helpers for the other scripts: finds Blood and runs several commands, only a few at a time so a laptop stays usable.
$bloodRoot = Split-Path $PSScriptRoot
$bloodExe = (Get-Command blood -ErrorAction SilentlyContinue).Source
if (-not $bloodExe) { $bloodExe = "$env:LOCALAPPDATA\Programs\Blood\bin\blood.exe" }
if (-not (Test-Path $bloodExe)) { throw 'Blood is not installed. See the README.' }
# As fast as using every core, with less heat. It does not change memory.
if (-not $env:BLOOD_JOBS) { $env:BLOOD_JOBS = 4 }
# What Blood has already compiled. Kept here so a new worktree can copy it: compiling from nothing takes 2 GB.
$bloodStore = "$bloodRoot\build\store"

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
    try { Copy-Store } catch { Write-Host "Could not copy the main checkout's build store, so this build starts from nothing: $_" }
    $turn
}

# Gives a new worktree the main checkout's store. Only call it during a turn, when nothing is writing to that store.
function Copy-Store {
    if (Test-Path $bloodStore) { return }
    $main = (git -C $bloodRoot worktree list --porcelain | Select-Object -First 1) -replace '^worktree '
    if (-not (Test-Path "$main\build\store")) { return }
    # Renamed when whole, so a copy that was cut off is never used.
    if (Test-Path "$bloodStore.part") { Remove-Item -Recurse -Force "$bloodStore.part" }
    New-Item -ItemType Directory -Force "$bloodRoot\build" | Out-Null
    Copy-Item -Recurse "$main\build\store" "$bloodStore.part"
    Rename-Item "$bloodStore.part" store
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
function Start-Blood([string]$Name, [string[]]$Arguments) { Start-Quiet $Name $bloodExe ($Arguments + '--db' + $bloodStore) 1 }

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
