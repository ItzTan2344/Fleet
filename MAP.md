# Map

What Fleet has, and what comes next, in order. Tick an item only once it works in the real app and is pushed.
The reasons behind choices are in [docs/design.md](docs/design.md).
What T3 Code still does that Fleet does not is in [CHECKLIST.md](CHECKLIST.md).

**Every stop keeps to this:** under 200 MB, nearly idle when nothing happens, smooth in a long chat.
Measure again after each one and add the result to [docs/measurements.md](docs/measurements.md).

## 1. Speed test

- [x] One window, one Claude chat, live replies
- [x] Under 200 MB and nearly idle with 1,000 messages

## 2. Projects and chats

- [x] Sidebar with projects and their chats
- [x] Saved chats that Claude still remembers after a restart
- [x] Several chats replying at once
- [x] Model choice per chat
- [x] Colors, sizes and models editable in `settings.json`

## 3. See and stop the work

- [x] One line per step Claude takes, details on click
- [x] Changed lines for each edit
- [x] Stop button and Escape
- [x] Full access

## 4. Everyday comfort

- [x] Formatted replies: bold, headings, lists, code blocks
- [x] Rename a chat
- [x] Delete a chat, asking first
- [x] Remove a project from the list, leaving its folder alone
- [x] Copy text out of a chat
- [x] Write messages of more than one line
- [x] Save during a long reply, so a crash loses nothing

## 5. More agents

- [x] Codex chats
- [x] Antigravity chats
- [x] Choose the agent when starting a chat

## 6. Bigger tools

- [x] Attach images and files
- [x] Git worktrees: a chat works on its own copy of the project
- [x] Each chat shows its own branch, and the changes of the worktree its agent works in
- [x] Agents starting other chats
- [x] Find the active agent's installed skills by typing `/` in the composer

## Small fixes, any time

- [x] Chinese and Japanese text stays inside the edge
- [x] Steps taken by a helper agent, except Antigravity's, which does not report them
- [x] Work left running after a reply shows as working, and what follows arrives at once
- [x] Links in replies
- [x] Small previews of attached pictures, and a click shows a picture whole
- [x] Own app icon
- [x] Drop files on the window
- [x] Sent and Read receipts for messages, including follow-ups
- [ ] Modern folder and file pickers, waiting for [a fix in Blood](https://github.com/anomalyco/blood/issues/214)

## Not planned

Phone app, built-in browser, approval modes other than full access.
