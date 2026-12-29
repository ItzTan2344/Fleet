# Design

**Name and character:** Fleet, inspired by warships: fast, sturdy, nothing on board without a job.

**Why:** T3 Code is heavy, and most of its features go unused here. This is also a project to enjoy building.

**Approach:** one native Blood app holds the window, the chat history and the agent connections.
Agents run as their own command-line programs and talk to it over pipes.

## Milestones

1. Speed test: one window, one Claude chat, live replies. Continue only if it stays under 200 MB,
   is nearly idle when nothing happens, and scrolls smoothly in a long conversation.
2. Projects and saved chats, tool activity, file changes, Codex and Antigravity.
3. Agents starting other chats, git worktrees, attachments.

**Not planned:** phone app, built-in browser, approval modes other than full access.
