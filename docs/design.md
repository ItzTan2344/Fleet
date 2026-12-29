# Design

**Name and character:** Fleet, inspired by warships: fast, sturdy, nothing on board without a job.

**Why:** T3 Code is heavy, and most of its features go unused here. This is also a project to enjoy building.

**Approach:** one native Blood app holds the window, the chat history and the agent connections.
Agents run as their own command-line programs and talk to it over pipes.

What is done and what comes next is in [MAP.md](../MAP.md).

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

## Everyday comfort

- **Only the formatting replies really use:** bold, inline code, headings, lists and code blocks. Anything else, such
  as tables and italics, shows as Claude wrote it. Your own messages are never reformatted. Copying gives the text as shown, without the marks.
- **Own message box.** Blood's one-line field drops line breaks and its larger editor does not take keys on Windows,
  so Fleet draws the box itself. Enter sends, Shift+Enter starts a new line, and it scrolls after 8 lines.
- **Removing a project only hides it.** Its folder and chats stay, and adding the folder again brings the chats back.
  A project with a reply in progress cannot be removed.
- **Deleting a chat is final** and also stops its Claude. The list is saved before the file goes, so a crash in
  between leaves an unused file, never a chat that cannot open.
- **Replies are saved every 2 seconds** while they arrive, so a crash loses at most the last moments. The chat then
  continues in the same Claude session.
