This is a Blood package (`package.blood` + `.blood` files).
Run `blood guide` for syntax/laws, `blood guide std` for typed stdlib signatures, and `blood guide list` for all topics.
Run `blood check` and `blood test` after edits (both auto-sync disk).

| Folder | Holds |
|---|---|
| `src/app` | Window, drawing, input. The only place that uses `ui`. |
| `src/store` | Settings, projects and chats on disk. |
| `src/chat` | Conversation state and line wrapping. No I/O. |
| `src/agent` | Starting agents and reading their output. No UI. |
| `docs` | Design and measurements. |

Windows is the target platform. Redraw only when something changed.
`MAP.md` is the checklist: work from it, and tick items there when they are done.
