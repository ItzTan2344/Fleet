# Agent Desk

A light native Windows app for talking to coding agents, written entirely in
[Blood](https://github.com/anomalyco/blood). Early: one window, one Claude conversation.

Inspired by [T3 Code](https://github.com/pingdotgg/t3code). Unofficial, and it shares no code or branding with it.

## Build

Needs Blood 0.0.26, LLVM/Clang 16+, Visual Studio C++ Build Tools, and the `claude` command signed in.

```powershell
blood test
blood build agentdesk.app.main -o build\agentdesk.exe
.\build\agentdesk.exe
```

See [docs/design.md](docs/design.md) for the plan.
