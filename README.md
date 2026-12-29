# Fleet

A light native Windows app for talking to coding agents, written entirely in
[Blood](https://github.com/anomalyco/blood). Early: projects with saved Claude chats, several at once, and a
model choice per chat. It shows each tool Claude uses and the lines it changes, and can stop it.

Enter sends, Shift+Enter starts a new line. Drag over a chat and press Ctrl+C to copy.

Inspired by [T3 Code](https://github.com/pingdotgg/t3code). Unofficial, and it shares no code or branding with it.

## Build

Needs Blood 0.0.26, LLVM/Clang 16+, Visual Studio C++ Build Tools, and the `claude` command signed in.

```powershell
blood test
blood build fleet.app.main -o build\fleet.exe
.\build\fleet.exe
```

**Claude runs with full access.** It edits files and runs commands on your computer without asking first.
Only add projects you trust it with. Stop a reply with the Stop button or Escape.

## Make it yours

Fleet writes `%LOCALAPPDATA%\Fleet\settings.json` on first start. Edit it to change colors, font sizes, spacing,
the model list and how long Claude stays ready, then restart Fleet. Delete a line to get its default back.
Chats are saved next to it as plain JSON.

See [MAP.md](MAP.md) for what is done and what comes next, and [docs/design.md](docs/design.md) for the reasons. [MIT license](LICENSE).
