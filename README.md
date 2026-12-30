# Fleet

A light native Windows app for talking to coding agents, written entirely in
[Blood](https://github.com/anomalyco/blood). Early: projects with saved chats, several at once, with
Claude, Codex or Antigravity and a model choice per chat. It shows each tool the agent uses and the lines it
changes, and can stop it.

The button with the model's name picks the agent, the model and how hard it thinks (drag the bar; it starts at medium). The agent is fixed after the first message; model and effort can change between replies. A ✓ marks a chat with a reply you have not seen. Enter sends, Shift+Enter starts a new line. Drag over a chat and press Ctrl+C to copy.

Attach files with the button, Ctrl+V or by dropping them on the window, pictures from the clipboard too. "Own copy", offered before the first message,
gives a chat its own git worktree and branch, so chats can change the same project at once. Ask an agent to start
another chat and it appears in the sidebar.

Inspired by [T3 Code](https://github.com/pingdotgg/t3code). Unofficial, and it shares no code or branding with it.

## Build

Needs Blood 0.0.28, LLVM/Clang 16+, Visual Studio C++ Build Tools, and at least one of the `claude`, `codex` and `agy` commands
signed in. Fleet runs those programs as they are and never handles their logins.

```powershell
blood test
blood build fleet.app.main -o fleet.exe
.\fleet.exe
```

`scripts\check.ps1` runs every check, including the app itself without a window and with stand-in agents.

**Agents run with full access.** They edit files and run commands on your computer without asking first.
Only add projects you trust them with. Stop a reply with the Stop button or Escape.

## Make it yours

Fleet writes `%LOCALAPPDATA%\Fleet\settings.json` on first start. Edit it to change colors, font sizes, spacing,
the model lists, the editor that opens a chat's folder and how long an agent stays ready, then restart Fleet. Delete a line to get its default back.
Chats are saved next to it as plain JSON.

Or ask an agent in any chat: "make the Send button bigger", "move the sidebar to the right", "hide the usage line". It changes
`look\look.json` in the same folder and the window follows about a second later. `GUIDE.md` there lists everything that can change.

See [MAP.md](MAP.md) for what is done and what comes next, and [docs/design.md](docs/design.md) for the reasons. [MIT license](LICENSE).
