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
  next-folder PATH        queue a folder for the next Add project button click (also next-folder-in-data)
  next-files P [| P2]     queue file(s) for the next Attach button click (also next-files-in-data)
  say TEXT                write a message and send it
  draft TEXT              replace the message box text (\n is a line break; empty clears it)
  open CHAT_ID            open a chat by its ID
  attach FILE [| F2]      add file(s) to the message, as the Attach button would (also attach-in-data)
  drop FILE [| F2]        drop file(s) on the window (also drop-in-data)
  clipboard TEXT          set the headless clipboard (\n is a line break)
  clipboard-files P [| P2]  set file(s)/image(s) on the headless clipboard for Ctrl+V (also clipboard-files-in-data)
  type TEXT | key KEY     into whatever has the focus. Keys: Enter, Shift+Enter, Ctrl+c, Escape, Up, ...
  compose TEXT | commit TEXT  IME composition preedit (empty clears) and composed text commit
  hover TEXT | move X Y   move the pointer without clicking (for hover buttons and tooltips)
  click TEXT | double-click TEXT  click or double-click the thing on screen with this text
  click-at X Y | double-click-at X Y | drag X Y X2 Y2 | wheel X Y DY [DX]   negative DY scrolls up
  resize W H              resize the offscreen window
  scale 1x | 2x           switch offscreen backing pixel scale (1x or 2x Retina)
  motion full|reduced|instant  set animation preference (default: reduced)
  tick [MS]               advance the UI animation clock by MS milliseconds (default: 16)
  wait [SECONDS]          until no agent is replying, 60 at most unless given
  sleep SECONDS
  close                   close the window. If that ends Fleet, it starts again with the same data
  expect TEXT | expect-not TEXT | expect-clipboard TEXT | expect-images N | expect-agents N     \n in the clipboard text is a line break
  expect-notice TEXT      consume the next notification before it is sent to Windows
  expect-opened TEXT      consume an intercepted link, folder or page open matching TEXT
  expect-file FOLDER | expect-missing FOLDER     whether a folder in the data folder holds anything
  make-png PATH W H       create a test PNG in the data folder
  fill COUNT              put sample messages in the open chat
  look JSON               change the look, as an agent editing look\look.json would
  settings JSON           write settings.json, reload settings/look, and resize if window dimensions changed
  expect-order A | B | C  each of these is right of or below the one before it
  timing NAME             print how long each input, drawing each frame and the graphics card took since the last timing
  show | show-json        print everything on screen with its place (plain text or JSON)
  state | transcript      print full app state or the open chat's messages as JSON
  read-clipboard | read-look | read-settings  print the headless clipboard, look.json, or settings.json
  shot FILE.png           a picture of the window
  shot-region X Y W H FILE.png   cropped picture of a rectangle
  shot-element FILE.png TEXT     cropped picture of the element with TEXT
Window size, colors and models come from settings.json in the data folder.
Pass -Command "line1`nline2" to run inline commands without a file, or -Interactive for a line-by-line REPL.
#>
param([string]$Script, [string]$Command, [switch]$Interactive, [string]$Data, [switch]$Real, [switch]$NoBuild, [int]$TimeoutSeconds = 120)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
if (-not $Script -and -not $Command -and -not $Interactive) { throw 'Pass a script path, -Command, or -Interactive.' }
if (-not $NoBuild) { & "$PSScriptRoot\build.ps1" headless, fake; if ($LASTEXITCODE) { exit $LASTEXITCODE } }
$name = if ($Script) { [IO.Path]::GetFileNameWithoutExtension($Script) } elseif ($Interactive) { 'repl' } else { 'inline' }
$run = Join-Path $root "build\runs\$name"
if ($Data) { New-Item -ItemType Directory -Force $Data | Out-Null; $run = (Resolve-Path $Data).Path }
else {
    if (Test-Path $run) { Remove-Item -Recurse -Force $run }
    New-Item -ItemType Directory $run | Out-Null
}
if ($Interactive) {
    $prevPath = $env:PATH
    if (-not $Real) { $env:PATH = "$root\build\agents;$env:PATH" }
    try { & "$root\build\headless.exe" $root $run '--repl'; exit $LASTEXITCODE }
    finally { $env:PATH = $prevPath }
}
$tempScript = $null
if ($Command) {
    $tempScript = Join-Path $run '_inline.txt'
    [IO.File]::WriteAllText($tempScript, $Command, (New-Object Text.UTF8Encoding $false))
    $file = $tempScript
} else {
    $file = (Resolve-Path $Script).Path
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
