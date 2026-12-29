# Design

**Name and character:** Fleet, inspired by warships: fast, sturdy, nothing on board without a job.

**Why:** T3 Code is heavy, and most of its features go unused here. This is also a project to enjoy building.

**Approach:** one native Blood app holds the window, the chat history and the agent connections.
Agents run as their own command-line programs and talk to it over pipes.

## Milestones

1. Speed test: one window, one Claude chat, live replies. Continue only if it stays under 200 MB,
   is nearly idle when nothing happens, and scrolls smoothly in a long conversation.
2. Projects and saved chats (done), tool activity and file changes (done), Codex and Antigravity.
3. Agents starting other chats, git worktrees, attachments.

**Not planned:** phone app, built-in browser, approval modes other than full access.

## Projects and saved chats

- **Files, not a database.** `library.json` lists projects and chats, and each chat has its own file, so opening
  Fleet reads one conversation. Writes replace the whole file at once. A damaged file is renamed, never overwritten.
- **One Claude per chat, kept ready for a while.** Starting Claude takes about 4 s, and a running one answers in
  about 1.5 s. It stays for 5 idle minutes and then closes to free its memory. The next message resumes the
  same session. Changing the model also restarts it.
- **Replies continue in the background.** Switching chats does not stop them.
- **Every color and size lives in `settings.json`.** Nothing in the drawing code picks its own colors, except the
  white text on the Send button. Defaults follow T3 Code's dark theme.

## Tool activity and stopping

- **One line per tool, details on click.** Edits show the changed lines that Claude itself reports, so Fleet never
  has to compare files. Files changed by a shell command show only as that command.
- **Full access, always visible.** Claude runs with `--dangerously-skip-permissions`, and every tool it uses is
  listed. What a subagent does is not listed, only that it ran.
- **Stop interrupts, a second press kills.** Interrupting keeps Claude running and ready. If it does not react,
  the second press ends its process, and the next message resumes the session.
- **Long output is cut** at 300 lines or 20,000 bytes per tool, to keep saved chats small.
