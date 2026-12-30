# Runs the tests when no other Fleet build or check is running: scripts\test.ps1 [-k NAME]. Takes what `blood test` takes.
. "$PSScriptRoot\blood.ps1"
$turn = Enter-Turn
Push-Location $bloodRoot
try { & $bloodExe test @args --db $bloodStore; exit $LASTEXITCODE } finally { Pop-Location; $turn.ReleaseMutex() }
