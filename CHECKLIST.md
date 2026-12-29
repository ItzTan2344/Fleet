# From T3 Code to Fleet

What is still missing for Fleet to replace T3 Code for its first user, most useful first. Not a copy of all of T3 Code:
an item is here because it was used. [MAP.md](MAP.md) keeps the history and the rules, which hold here too: tick an item
only once it works in the real app and is pushed, and stay under 200 MB and nearly idle.

**Where the numbers come from:** T3 Code's own local database, read on 2026-12-29. It covers 9 October to 29 December
2026: 428 chats started by hand and 1,264 typed messages. It records what happened in chats, not clicks, so it cannot
say how often a panel was opened. For those the user was asked.

Size is a guess: **S** is one small change, **M** touches several parts, **L** is a stop of its own.

## 1. Gaps met every day

- [ ] **Answer an agent's question** (M). Agents asked 40 times, in 29 chats. Fleet has no way to show a question or
      answer it. Record what each agent really sends first.
- [ ] **Send while the agent is still replying** (M). Done 56 times, in 43 chats. Now Send does nothing until the reply ends.
      T3 was set to pass the message on at once (steer), not to queue it. Queue it where an agent cannot take it.
- [ ] **Working, do not touch:** **Effort per chat** (S). 82 chats ran on low or high instead of medium. Claude takes `--effort`, Antigravity has it
      in the model name, and Codex takes it as a setting of its own.
- [ ] **Working, do not touch:** **Mark chats that finished while you were elsewhere** (S). Chats were opened about 11,000 times, so there is a lot of
      switching. Fleet marks a working chat, but not one with a reply you have not seen.
- [ ] **Put finished chats away** (M). 407 of the 428 chats ended up settled, many of them by T3 itself. In Fleet a chat
      stays in the list until it is deleted.
- [ ] **See all changes in one view** (M). Asked for by the user. As T3's "Changes vs origin/main": the number of added and
      removed lines, and on click every changed file with its lines. It comes from git, so it also covers what shell
      commands changed, and in a chat with an own copy it shows that copy. Now Fleet shows edits only step by step.
- [ ] **Search old chats** (M). Asked for by the user. Each chat is its own file, so search must not load them all into memory.
- [ ] **Notifications** (M). Asked for by the user. Tell when a reply ends or an agent asks something while Fleet is not in front.
- [ ] **Remember the window's size and place** (S). Nice to have. Now it always opens at the size in `settings.json`.

## 2. Reading replies

- [ ] **Tables** (M). In 270 of 5,870 replies. Fleet shows the raw text.
- [ ] **Italics** (S). In about 245 replies.
- [ ] **Pictures inside the chat** (L). 102 messages had files attached, nearly all screenshots, and 74 replies had a picture.
      Fleet shows names only. Load only what is on screen, or memory will suffer.
- [ ] **Clickable addresses without a label** (S). In about 43 replies.
- [ ] **The agent's to-do list** (M). In 19 chats, mostly in December. Show the latest state in one place.

## 3. Long chats and limits

- [ ] **Say when an agent shortened its memory of the chat** (S). 28 times in 21 chats, and 21 of those in December.
- [ ] **How full that memory is** (M). Shown in T3's chat details. It explains the item above before it happens.
- [ ] **Usage left per agent** (M). `/usage` was typed 5 times. First find out what each agent reports itself, because
      Fleet never reads a login.

## 4. Agents working together

- [ ] **Hand a task to another agent and get the result back** (L). Used in 24 chats. Fleet's `start_chat` starts one, but its
      reply never returns to the agent that asked.
- [ ] **Let an agent read another chat** (M). Used in 23 chats. You also attached a chat to a message 18 times.

## 5. Decide first

Used, but large or against what Fleet is for. Each needs a yes or no before any work.

- [ ] **Pages and charts made by agents.** Used in 26 chats. Fleet cannot draw web pages. Opening them in the normal browser is
      the small version (S).
- [ ] **Agents using a browser.** Used in 11 chats. MAP.md says no built-in browser. Agents can bring their own browser tool.
- [ ] **Themes.** Agents changed the theme in 9 chats, and 9 are saved. Fleet has one, with every color in `settings.json`.
      Reloading that file without a restart may be enough (S).

## Low priority

- [ ] Keyboard shortcuts to move between chats. The user does this with the mouse.

## Already in Fleet

Used in T3 and covered: Claude, Codex and Antigravity, own copies of a project (173 chats), attached files, messages of
several lines (292), stopping a reply (38), full access, and chats that agents start.

## Left out on purpose

- Phone: 43 messages in 21 chats, but T3 Code stays in use for that
- The built-in terminal: not used often

Almost or never used, so not worth the weight:

- Changing agent in the middle of a chat: 0 of 511 chats
- Approval modes that ask first: 2 chats
- Plan mode, project scripts and linked issues: 0
- Continuing a chat as a new one (fork): 7, pinning a chat: 1
- Linked pull requests: 5 chats
- Reading replies aloud: switched off
- Math: 32 replies, diagrams: 1
