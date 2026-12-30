# Everything that must pass before work is done, without a window, a login or the network: scripts\check.ps1
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
. "$PSScriptRoot\blood.ps1"
$ps = (Get-Process -Id $PID).Path
$script = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File')
$turn = Enter-Turn
try {
    $jobs = @(Start-Blood 'check' @('check')) + @(Start-Blood 'lint' @('lint')) + @(Start-Blood 'test' @('test'))
    if (-not (Wait-Blood $jobs)) { exit 1 }
    # Not over fleet.exe, which cannot be replaced while Fleet is open.
    & "$PSScriptRoot\build.ps1" -AppOut 'build\fleet.exe'
    if ($LASTEXITCODE) { exit 1 }
    $runs = foreach ($f in Get-ChildItem "$root\tests\headless\*.txt") {
        Start-Quiet "drive $($f.Name)" $ps ($script + "$PSScriptRoot\drive.ps1" + $f.FullName + '-NoBuild')
    }
    if (-not (Wait-Blood $runs)) { exit 1 }
    Write-Host 'All good'
} finally { $turn.ReleaseMutex() }
