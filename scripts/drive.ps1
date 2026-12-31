<#
Runs Fleet without a window and follows a script: scripts\drive.ps1 tests\headless\window.txt
Uses stand-in agents unless -Real is given. -Real talks to the signed-in agents, with full access and at real cost.
Data goes to build\runs\<script name>, started empty each time, or to -Data, which is kept. Pictures land in that
folder too. Ends with 0 when every line worked and memory stayed under 200 MB. Compare the memory and CPU it prints
only with other runs of the same script: scripts\measure.ps1 on the real window is what docs\measurements.md records.

One command per line, # starts a comment:
  project FOLDER          add a project and open a chat in it
  repo NAME               make a small git project in the data folder, with a folder called inner
  project-in-data NAME    like project, for a folder in the data folder
  say TEXT                write a message and send it
  attach FILE             add a file to the message, as the Attach button would
  drop FILE               drop a file on the window
  type TEXT | key KEY     into whatever has the focus. Keys: Enter, Shift+Enter, Ctrl+c, Escape, Up, ...
  click TEXT              the thing on screen with this text
  click-at X Y | drag X Y X2 Y2 | wheel X Y DISTANCE     a negative distance scrolls up
  wait [SECONDS]          until no agent is replying, 60 at most unless given
  sleep SECONDS
  close                   close the window. If that ends Fleet, it starts again with the same data
  expect TEXT | expect-not TEXT | expect-clipboard TEXT | expect-images N | expect-agents N     \n in the clipboard text is a line break
  expect-notice TEXT      consume the next notification before the foreground check
  expect-file FOLDER | expect-missing FOLDER     whether a folder in the data folder holds anything
  make-png PATH W H | attach-in-data PATH        create a test PNG in the data folder, or attach a file from it
  fill COUNT              put sample messages in the open chat
  look JSON               change the look, as an agent editing look\look.json would
  expect-order A | B | C  each of these is right of or below the one before it
  timing NAME             print how long each input, drawing each frame and the graphics card took since the last timing
  show                    print everything on screen with its place
  shot FILE.png           a picture of the window
Window size, colors and models come from settings.json in the data folder.
#>
param([Parameter(Mandatory)][string]$Script, [string]$Data, [switch]$Real, [switch]$NoBuild, [int]$TimeoutSeconds = 120)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$file = (Resolve-Path $Script).Path
$run = Join-Path $root "build\runs\$([IO.Path]::GetFileNameWithoutExtension($file))"
if (-not $NoBuild) { & "$PSScriptRoot\build.ps1" headless, fake; if ($LASTEXITCODE) { exit $LASTEXITCODE } }
if ($Data) { New-Item -ItemType Directory -Force $Data | Out-Null; $run = (Resolve-Path $Data).Path }
else {
    if (Test-Path $run) { Remove-Item -Recurse -Force $run }
    New-Item -ItemType Directory $run | Out-Null
}
$start = New-Object Diagnostics.ProcessStartInfo "$root\build\headless.exe", "`"$root`" `"$run`" `"$file`""
$start.WorkingDirectory = $root
$start.UseShellExecute = $false
if (-not $Real) { $start.EnvironmentVariables['PATH'] = "$root\build\agents;$env:PATH" }
$p = [Diagnostics.Process]::Start($start)
$peak = 0; $cpu = 0; $clock = [Diagnostics.Stopwatch]::StartNew()
while (-not $p.WaitForExit(100)) {
    $p.Refresh()
    # It can end between the two lines.
    try { $peak = [math]::Max($peak, $p.PrivateMemorySize64 / 1MB); $cpu = $p.TotalProcessorTime.TotalSeconds } catch {}
    if ($clock.Elapsed.TotalSeconds -gt $TimeoutSeconds) {
        taskkill /T /F /PID $p.Id | Out-Null
        Write-Host "Stopped after $TimeoutSeconds seconds"
        exit 1
    }
}
$use = "peak $([math]::Round($peak)) MB, $([math]::Round($cpu, 1)) s of CPU in $([math]::Round($clock.Elapsed.TotalSeconds, 1)) s"
if ($peak -gt 200) { Write-Host "Over the 200 MB limit: $use"; exit 1 }
if ($p.ExitCode -eq 0) { Write-Host "ok: $([IO.Path]::GetFileName($file)), $use, files in $run" }
exit $p.ExitCode
