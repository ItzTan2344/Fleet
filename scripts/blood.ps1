# Helpers for the other scripts: finds Blood and runs several commands side by side.
$bloodRoot = Split-Path $PSScriptRoot
$bloodExe = (Get-Command blood -ErrorAction SilentlyContinue).Source
if (-not $bloodExe) { $bloodExe = "$env:LOCALAPPDATA\Programs\Blood\bin\blood.exe" }
if (-not (Test-Path $bloodExe)) { throw 'Blood is not installed. See the README.' }

function Start-Quiet([string]$Name, [string]$Exe, [string[]]$Arguments) {
    $i = New-Object Diagnostics.ProcessStartInfo $Exe, (($Arguments | ForEach-Object { "`"$_`"" }) -join ' ')
    $i.WorkingDirectory = $bloodRoot
    $i.UseShellExecute = $false
    $i.CreateNoWindow = $true
    $i.RedirectStandardOutput = $true
    $i.RedirectStandardError = $true
    $p = [Diagnostics.Process]::Start($i)
    # Read while it runs, so a full pipe cannot block it.
    [pscustomobject]@{ Name = $Name; Process = $p; Out = $p.StandardOutput.ReadToEndAsync(); Err = $p.StandardError.ReadToEndAsync(); Clock = [Diagnostics.Stopwatch]::StartNew() }
}

function Start-Blood([string]$Name, [string[]]$Arguments) { Start-Quiet $Name $bloodExe $Arguments }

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
