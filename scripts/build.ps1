# Builds fleet.exe into the project folder and the rest into build\, one after another: scripts\build.ps1 [app] [headless] [fake]. Without names, everything.
param([ValidateSet('app', 'headless', 'fake')][string[]]$What = @('app', 'headless', 'fake'), [string]$AppOut = 'fleet.exe')
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
. "$PSScriptRoot\blood.ps1"
New-Item -ItemType Directory -Force "$root\build\agents" | Out-Null
$targets = @{ app = 'fleet.app.main', $AppOut; headless = 'fleet.headless.main', 'build\headless.exe'; fake = 'fleet.fake.main', 'build\agents\claude.exe' }
$turn = Enter-Turn
try {
    $jobs = foreach ($w in $What) { Start-Blood "build $w" @('build', $targets[$w][0], '-o', $targets[$w][1]) }
    if (-not (Wait-Blood $jobs)) { exit 1 }
} finally { $turn.ReleaseMutex() }
if ($What -contains 'app' -and (Test-Path "$root\assets\fleet.ico")) { & "$PSScriptRoot\set-icon.ps1" -Exe "$root\$AppOut" -Icon "$root\assets\fleet.ico" }
if ($What -contains 'fake') { foreach ($n in 'codex', 'agy') { Copy-Item "$root\build\agents\claude.exe" "$root\build\agents\$n.exe" -Force } }
exit 0
