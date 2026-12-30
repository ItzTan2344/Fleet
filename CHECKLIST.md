# From T3 Code to Fleet

What is still missing for Fleet to replace T3 Code for its first user, most useful first. Not a copy of all of T3 Code:
an item is here because it was used. [MAP.md](MAP.md) keeps the history and the rules, which hold here too: tick an item
only once it works in the real app and is pushed, and stay under 200 MB and nearly idle.

**Where the numbers come from:** T3 Code's own local database, read on 2026-12-29. It covers 9 October to 29 December
2026: 428 chats started by hand and 1,264 typed messages. It records what happened in chats, not clicks, so it cannot
say how often a panel was opened. For those the user was asked.

Size is a guess: **S** is one small change, **M** touches several parts, **L** is a stop of its own.

## 1. Gaps met every day

- [x] **Answer an agent's question** (M). Agents asked 40 times, in 29 chats. The question now shows above the message box,
      with its choices to click. An answer can also be typed.
- [x] **Send while the agent is still replying** (M). Done 56 times, in 43 chats. The message reaches the agent at once, as
      T3 was set to do. All three agents take it, so it only waits while an agent starts.
- [x] **Effort per chat** (S). 82 chats ran on low or high instead of medium. Claude takes `--effort`, Antigravity has it
      in the model name, and Codex takes it as a setting of its own.
- [x] **Mark chats that finished while you were elsewhere** (S). Chats were opened about 11,000 times, so there is a lot of
      switching. A ✓ now marks a chat with a reply you have not seen.
- [x] **Put finished chats away** (M). 407 of the 428 chats ended up settled, many of them by T3 itself. "Settle" moves a
      chat into a compressed database, below its project. Agents can settle, bring back and delete them when asked. Fleet
      never settles a chat by itself.
- [x] **See all changes in one view** (M). Asked for by the user. As T3's "Changes vs origin/main": the number of added and
      removed lines, and on click every changed file with its lines. It comes from git, so it also covers what shell
      commands changed, and in a chat with an own copy it shows that copy.
- [x] **Search old chats** (M). Search chats or Ctrl+F finds titles and saved messages in active and settled chats.
      A background process reads one conversation at a time.
- [x] **Notifications** (M). Windows alerts you when a reply ends or an agent asks something while Fleet is in the background.
- [x] **Remember the window's size and place** (S). Fleet reopens where you left it, including when maximized.

## 2. Reading replies

- [x] **Tables** (M). In 270 of 5,870 replies. Fleet shows the raw text.
- [x] **Italics** (S). In about 245 replies.
- [x] **Pictures inside the chat** (L). 102 messages had files attached, nearly all screenshots, and 74 replies had a picture.
      Fleet shows names only. Load only what is on screen, or memory will suffer.
- [x] **Clickable addresses without a label** (S). In about 43 replies.
- [x] **The agent's to-do list** (M). In 19 chats, mostly in December. Show the latest state in one place.

## 3. Long chats and limits

- [x] **Say when an agent shortened its memory of the chat** (S). 28 times in 21 chats, and 21 of those in December.
- [x] **How full that memory is** (M). Shown in T3's chat details. It explains the item above before it happens.
- [x] **Usage left per agent** (M). `/usage` was typed 5 times. First find out what each agent reports itself, because
      Fleet never reads a login.

## 4. Agents working together

- [x] **Hand a task to another agent and get the result back** (L). Used in 24 chats. Fleet's `start_chat` starts one, but its
      reply never returns to the agent that asked.
- [x] **Let an agent read another chat** (M). Used in 23 chats. You also attached a chat to a message 18 times.

## 5. Decide first

Used, but large or against what Fleet is for. Each needs a yes or no before any work.

- [ ] **Pages and charts made by agents.** Used in 26 chats. Fleet cannot draw web pages. Opening them in the normal browser is
      the small version (S).
- [ ] **Agents using a browser.** Used in 11 chats. MAP.md says no built-in browser. Agents can bring their own browser tool.
- [x] **Themes.** Agents changed the theme in 9 chats, and 9 are saved. Fleet has one, with every color in `settings.json`.
      Now agents change the look live: sizes, colors, words, positions and what shows. See "The look" in `docs/design.md`.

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

## Suggestions from a look around the app

Found on 2026-12-30 by reading the code and driving the app with stand-in agents. Most useful first in each group.

**Do these first**

- [ ] **Bring an own copy's work back** (M). Fleet only names the branch and leaves merging to the user or an agent, and 173 chats in
      T3 used an own copy. A "Bring back" button in the Changes view could ask the chat's agent to commit, merge and report
      conflicts, so Fleet needs no merge code.
- [x] **Keep unsent messages after closing** (S). They come back in their own chat, with what was attached.
- [x] **Warn before closing while agents work** (S). Fleet asks first, and closes at once when nothing is running.
- [ ] **Jump to the match from search** (M). A result opens its chat at the newest line. There is also no search within the open chat.

**Small comforts**

- [ ] **Copy button on code blocks and replies** (S). Now it takes dragging over the text and Ctrl+C.
- [ ] **Try again after a failure** (S). A failed or crashed reply leaves only a line that says so.
- [ ] **Show how long a reply has been running** (S). "Claude is working..." looks the same after 5 seconds and 20 minutes. Updating it
      every 10 seconds or so keeps Fleet nearly idle.
- [ ] **Open the chat's folder, editor or terminal** (S). Most useful for own copies, which sit deep in Fleet's data folder.

**Worth considering**

- [x] **Type `@` to mention a project file** (M). Typing `@` in the message box opens a filterable pop-up of project files
      (from `git ls-files` with a directory-walk fallback) and attaches the chosen file.
- [x] **Better chat titles** (M). First-message titles skip code fences, markdown marks, and filler openings; agents can
      also refine titles via `thread/name/updated` or `rename_chat` without overwriting a hand-renamed chat.
- [x] **Open pages made by agents in the browser** (S). Local `.html`/`.htm` links open in the default browser, and agents
      can save and open HTML pages or charts with the `open_page` tool.
