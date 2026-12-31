# Fleet

A light native Windows app for talking to coding agents (Claude, Codex, Antigravity), written entirely in Blood.
Being light is the point: under 200 MB, nearly idle when nothing happens, smooth in a long chat.

- [MAP.md](MAP.md): the checklist. Work from it, and tick an item only once it works in the real app and is pushed.
- [docs/design.md](docs/design.md): why things are the way they are. Read it before changing behavior, and add new decisions there.
- [docs/measurements.md](docs/measurements.md): memory and CPU after each milestone.

## Blood

Blood is new and changes between versions, so look syntax up rather than guess. Load the `blood` skill
([.agents/skills/blood/SKILL.md](.agents/skills/blood/SKILL.md)) before writing or debugging `.blood` code.
`blood guide <topic>` covers the rest: `std` for typed signatures, `ui` for the window library, `traps` for common
mistakes, `list` for all topics.

If `blood` is not found, add `%LOCALAPPDATA%\Programs\Blood\bin` to `PATH`.

## Changing how Fleet looks

Sizes, colors, spacing, words on buttons, and where each part sits or whether it shows: **edit the look, not the source.**
It is one file that Fleet applies while it runs, `%LOCALAPPDATA%\Fleet\look\look.json`. Read `GUIDE.md` in the same folder
first: it lists every part and option. Agents working in other projects get the same guide from the `customize_fleet` tool.

Change the source only when the guide has no option for it. A new option or part goes in `src/store/look.blood`, which
also writes the guide, so the two cannot disagree.

## Finding things cheaply

Reading whole files and Blood's library source is what fills a thread here. Go down this list and stop when you have the answer:

1. **Where to change something:** the table in the README of [src/app](src/app/README.md), [src/agent](src/agent/README.md) or
   [src/chat](src/chat/README.md). Read only the one you need.
2. **What a file holds:** `blood map --outline src/app/draw.blood` lists every function with its purpose, at a tenth of the size.
3. **One function or type:** `blood show fleet.app.sidebar`. Who uses it: `blood show --callers fleet.app.item`.
4. **The window library:** [docs/blood-ui.md](docs/blood-ui.md), before writing any drawing or input code.
5. **Anything else in Blood:** `blood show --docs NAME` for one name you know, `blood map --sig "*clipboard*"` to search.
   **Never list a whole package:** `blood map --sig "ui.*"` prints about 250 KB. Pipe searches through `Select-Object -First 40`.
6. **Library source** only when all of that fails, and then only the lines you need. Add what you learned to `docs/blood-ui.md`.

Print only the part of long output you need, and do not open a picture again unless it changed.

## Commands

Everything runs without a window, a login or the network, so never ask the user to look at or click something you can
check yourself.

```powershell
scripts\test.ps1 -k WORD                    # after each edit, the tests with WORD in their name; all of them without -k
scripts\check.ps1                           # before finishing: check, lint, tests, builds and every headless script
scripts\drive.ps1 tests\headless\window.txt # one headless script; also supports -Command "..." and -Interactive (--repl)
scripts\fleet-ctl.ps1 read state            # agent CLI for persistent headless read, write, capture, exec, and repl
scripts\build.ps1                           # fleet.exe here, headless.exe and the stand-in agents into build\
```

If PowerShell refuses to run scripts, use `powershell -ExecutionPolicy Bypass -File scripts\check.ps1`.

`test.ps1`, `build.ps1` and `check.ps1` take turns across chats and checkouts, because one build can take 2 GB. Use
them, not plain `blood test` or `blood build`: they also start a new worktree from what the main checkout has compiled.
Pick a WORD that matches few tests: up to 6 take about 400 MB, while 8 or more are compiled together and can take 1.7
GB. `check.ps1` takes one to two minutes, plus any wait, so give it time and do not start it twice. It leaves
`fleet.exe` alone, which cannot be replaced while Fleet is open. `build.ps1` makes that one.

- **To see a change, drive it.** Use `scripts\fleet-ctl.ps1` (for persistent `read`, `write`, `capture`, `exec`, or `repl` sessions), `scripts\drive.ps1 -Command "..."`, or a script file with `project src`, `say tools`, `wait`, `shot out.png`. `show`/`show-json`/`state`/`transcript` inspect the live screen and state, and `shot-region`/`shot-element` capture cropped PNGs.
- **New behavior the user can see gets lines in `tests/headless`.** `check.ps1` picks up every `.txt` file there.
- Agents in these runs are stand-ins from `src/fake`, which lists the words that make them use tools, fail, hang or
  crash. `drive.ps1 -Real` uses the signed-in agents, with full access and at real cost, so keep it to a short message
  in an empty project folder. Use it after changing how Fleet talks to an agent.
- Headless runs support queued folder/file pickers (`next-folder`, `next-files`), headless clipboard text and files (`clipboard`, `clipboard-files`), dropped files (`drop`, `drop-in-data`), IME composition (`compose`, `commit`), window resizing (`resize`), DPI backing scale (`scale 1x|2x`), animation ticking (`motion full|reduced|instant`, `tick MS`), hover/mouse movement (`hover`, `move`), and recorded link/folder opens (`expect-opened`). Only true idle CPU and OS-level shell launches require the real window. Start it with
  `.\fleet.exe --data build\try`, detached, or it holds the output pipe open and the script hangs. **Without
  `--data` it opens the user's real chats.** `scripts\measure.ps1 -Name fleet` measures it for `docs/measurements.md`.

## Where code goes

| Folder | Holds |
|---|---|
| `src/app` | Window, drawing, input. The only place that uses `ui`. |
| `src/store` | Settings, projects and chats on disk. |
| `src/chat` | Conversation state and line wrapping. No I/O. |
| `src/agent` | Starting agents and reading their output. No UI. |
| `src/headless` | Entry point of the build without a window. The work is in `src/app/headless.blood`. |
| `src/fake` | The stand-in for all three agents. Not part of Fleet itself. |

Tests sit beside the code in `*_tests.blood`. They use `std.sys.MemFs` for files, `ui.Scene` for the window and
sample output lines for agents, never a real agent or the real disk.

## Rules

- **Every message goes through `update` in `src/app/main.blood`.** The window and the headless build share it, so a
  headless run tests the real app.
- **Redraw only when something changed.** Timers run only while an agent replies or a folder is being picked, apart
  from the slow 30-second one and one a second while an agent is kept ready.
- **Colors, sizes and positions come from the look** (`src/store/look.blood`, over `settings.json`), not from drawing code. A
  new button is a part in `parts()` and `places()`, drawn by `piece` in `src/app/look.blood`, so the user can move and restyle it.
- **Saved chats are the user's data.** Replace files whole, keep damaged ones under another name, and keep older
  saved files loading when a format changes.
- **Agents are their makers' own programs.** Fleet never reads, stores or passes on a login.
- **Answer every request an agent makes,** with a refusal if Fleet does not support it. An unanswered one hangs the reply.
- **Agent formats come from real output.** Record what the installed program sends before writing or changing a reader.

## Updating the Blood skill

`.agents/skills/blood` is an unedited copy from the Blood install, currently 0.0.28. After a Blood update, copy
`SKILL.md`, `references` and `examples` again from `%LOCALAPPDATA%\Programs\Blood\share\blood\skill`, and update the
version here, in the README and in `docs/blood-ui.md`, checking that file's signatures with `blood show`. `.claude/skills/blood` only points Claude Code to that copy.
