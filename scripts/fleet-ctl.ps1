<#
Agent helper CLI for performing any read, write, capture, or interactive action on Fleet headlessly.
Keeps persistent app state in -Data (default: build\runs\ctl) across calls so agents can inspect,
edit, drive, and capture the app step-by-step without needing a real window.

Usage:
  scripts\fleet-ctl.ps1 read <state|screen|screen-json|transcript|clipboard|look|settings> [options]
  scripts\fleet-ctl.ps1 write <look|settings|clipboard|clipboard-files|draft|open|project|say|resize> <value> [options]
  scripts\fleet-ctl.ps1 capture <out.png> [-Element TEXT | -Region X,Y,W,H] [options]
  scripts\fleet-ctl.ps1 exec <cmd1> [cmd2 ...] [options]
  scripts\fleet-ctl.ps1 repl [options]

Options:
  -Data DIR       Persistent data directory (default: build\runs\ctl)
  -Reset          Clear the data directory before running
  -Real           Use real signed-in agents instead of stand-in agents
  -NoBuild        Skip building headless.exe and fake agents (auto-skipped if already built when -Fast)
  -TimeoutSeconds Timeout for non-REPL runs (default: 120)

Examples:
  scripts\fleet-ctl.ps1 exec "project src" "say tools" "wait 10" "state" -Reset
  scripts\fleet-ctl.ps1 read state
  scripts\fleet-ctl.ps1 write look '{"primary":"#e6a3c9"}'
  scripts\fleet-ctl.ps1 capture button.png -Element "Send"
  scripts\fleet-ctl.ps1 repl
#>
param(
    [Parameter(Mandatory, Position = 0)]
    [ValidateSet('read', 'write', 'capture', 'exec', 'repl')]
    [string]$Action,

    [Parameter(Position = 1, ValueFromRemainingArguments)]
    [string[]]$Rest = @(),

    [string]$Element,
    [string]$Region,
    [string]$Data,
    [switch]$Reset,
    [switch]$Real,
    [switch]$NoBuild,
    [int]$TimeoutSeconds = 120
)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$run = if ($Data) { $Data } else { Join-Path $root 'build\runs\ctl' }
if ($Reset -and (Test-Path $run)) { Remove-Item -Recurse -Force $run }
New-Item -ItemType Directory -Force $run | Out-Null
$run = (Resolve-Path $run).Path

if ($Action -eq 'repl') {
    & "$PSScriptRoot\drive.ps1" -Interactive -Data $run -Real:$Real -NoBuild:$NoBuild
    exit $LASTEXITCODE
}

$lines = New-Object Collections.Generic.List[string]
switch ($Action) {
    'read' {
        if ($Rest.Count -lt 1) { throw 'read requires one of: state, screen, screen-json, transcript, clipboard, look, settings' }
        $map = @{
            state         = 'state'
            screen        = 'show'
            'screen-json' = 'show-json'
            transcript    = 'transcript'
            clipboard     = 'read-clipboard'
            look          = 'read-look'
            settings      = 'read-settings'
        }
        $target = $Rest[0]
        if (-not $map.ContainsKey($target)) { throw "Unknown read target: $target" }
        $lines.Add($map[$target])
    }
    'write' {
        if ($Rest.Count -lt 2) { throw 'write requires <target> <value> (or @file to read value from a file)' }
        $target = $Rest[0]
        $val = ($Rest[1..($Rest.Count - 1)] -join ' ')
        if ($val.StartsWith('@') -and $val.Length -gt 1) {
            $val = ([IO.File]::ReadAllText((Resolve-Path $val.Substring(1)).Path) -replace "[\r\n]+", ' ').Trim()
        }
        $allowed = @('look', 'settings', 'clipboard', 'clipboard-files', 'clipboard-files-in-data', 'draft', 'open', 'project', 'project-in-data', 'say', 'resize', 'scale', 'motion', 'next-folder', 'next-files')
        if ($allowed -notcontains $target) { throw "Unknown write target: $target" }
        $lines.Add("$target $val")
    }
    'capture' {
        if ($Rest.Count -lt 1) { throw 'capture requires <out.png>' }
        $out = $Rest[0]
        if ($Element) {
            $lines.Add("shot-element $out $Element")
        } elseif ($Region) {
            $parts = $Region -split '[,\s]+' | Where-Object { $_ -ne '' }
            if ($parts.Count -ne 4) { throw '-Region requires 4 numbers: X,Y,W,H' }
            $lines.Add("shot-region $($parts -join ' ') $out")
        } else {
            $lines.Add("shot $out")
        }
    }
    'exec' {
        if ($Rest.Count -lt 1) { throw 'exec requires one or more headless commands' }
        foreach ($cmd in $Rest) { $lines.Add($cmd) }
    }
}

$scriptText = $lines -join "`n"
& "$PSScriptRoot\drive.ps1" -Command $scriptText -Data $run -Real:$Real -NoBuild:$NoBuild -TimeoutSeconds $TimeoutSeconds
exit $LASTEXITCODE
