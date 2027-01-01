# Design

**Name and character:** Fleet, inspired by warships: fast, sturdy, nothing on board without a job.

**Why:** T3 Code is heavy, and most of its features go unused here. This is also a project to enjoy building.

**Approach:** one native Blood app holds the window, the chat history and the agent connections.
Agents run as their own command-line programs and talk to it over pipes.

What is done and what comes next is in [MAP.md](../MAP.md).

## Projects and saved chats

- **Files, not a database, for chats in use.** `library.json` lists projects and chats, and each chat has its own file, so opening
  Fleet reads one conversation. Writes replace the whole file at once. A damaged file is renamed, never overwritten.
- **One Claude per chat, kept ready for a while.** Starting Claude takes about 4 s, and a running one answers in
  about 1.5 s. It stays for 5 idle minutes (`keep_ready_minutes`) and then closes to free its memory. Fleet also caps
  kept-ready agents (`max_ready_agents`, default 2) by closing the oldest idle non-open agent first whenever starting
  or finishing a reply would exceed the cap; working agents are never closed. The next message resumes the same
  session. Changing the model also restarts it.
- **Replies continue in the background.** Switching chats does not stop them.
- **✓ marks a chat whose reply ended while another was open.** It is saved with the list, so it survives a restart, and opening
  the chat clears it.
- **Every color and size lives in `settings.json`, with the look over it.** Nothing in the drawing code picks its own colors, except the
  white on the Send and first Add project buttons. Settings files that still hold exactly the first version's defaults follow
  the new ones, because early versions wrote all of them out; a theme with any change in it stays whole.

## Tool activity and stopping

- **One line per tool, details on click.** Edits show the changed lines that Claude itself reports, so Fleet never
  has to compare files. Files changed by a shell command show only as that command.
- **Full access, always visible.** Claude runs with `--dangerously-skip-permissions`, and every tool it uses is
  listed.
- **A helper agent's steps sit below the tool that runs it,** even when they arrive after more text, so they never cut
  a reply in two. What the helper writes is left out, because the agent sums it up. Antigravity sends nothing about
  what its helpers do, so there only the helper itself is listed.
- **An agent can go on after its reply.** Antigravity can leave a command running, and Claude a helper. When that is done
  they continue without being asked, and Fleet shows it as a new reply. A tool that has not reported back stays marked
  as running, and the agent is not closed for being idle meanwhile.
- **Antigravity does not say when such a reply ends.** It does report its token use after each stretch of work, so Fleet
  takes that report, right after text, as the end. It does not confirm a stop then either, so Fleet does not wait for it.
- **Asking once a second is enough for late work.** That timer runs only while an agent is kept ready.
- **Stop interrupts, a second press kills.** Interrupting keeps Claude running and ready. If it does not react,
  the second press ends its process, and the next message resumes the session.
- **Long output is cut** at 300 lines or 20,000 bytes per tool, to keep saved chats small.

- **Files and Changes share a collapsible right sidebar.** The folder button opens Files. Ctrl+B toggles the last tab.
  The divider resizes the panel and rewraps chats on release. Narrow windows use a drawer. Width and tab stay in memory
  across chats, with expanded folders scoped to the project or worktree. Files uses the same listing as @ mentions and opens a selected file in a read-only viewer (with line numbers, copy, and inline images, capped at 512 KB and freed on close) instead of attaching it to the draft. Changes uses the same
  comparison as the header and opens one file in the existing diff view. Only the current page of up to 50 rows is drawn.
  Only the Changes tab asks Git for raw statuses alongside line counts. No watcher or new timer runs.
- **All changes in one view come from git,** so they include what shell commands did. The view compares the folder, with
  uncommitted and new files, to where the work left `origin`'s main branch, or a local `main` or `master`, or else to the last
  commit. New files are added to a copy of git's index, never the real one. Fleet asks git when a chat is opened, a reply ends
  or the view opens, not on a timer. It reads at most 2 MB of changes, and forgets them when the view closes.

## Everyday comfort

- **Search opens in the sidebar** from Search chats or Ctrl+F. Enter searches chat titles and saved user and agent
  messages in visible projects, including settled chats. A background Fleet process reads one conversation at a time
  and returns up to 100 matches. Clicking a settled result brings the chat back and opens it. Message matches scroll
  to the matching text, including phrases split by wrapping. A title match opens at the latest line.
  Find in chat or Ctrl+Shift+F searches the open conversation and lists one result per matching message in the same sidebar.
  The look can move, rename or hide the search buttons. The shortcuts work in a visible sidebar.

- **Windows notifications.** Fleet sends a banner when a reply completes, fails, or needs input, including while Fleet
  is in front. The banner shows the Fleet icon, thread title and status, and uses the Windows notification sound.
  Clicking brings Fleet forward. The tray icon stays available until Fleet closes.
- **Window placement.** The first launch uses the size in `settings.json`. On close, Fleet saves the normal
  rectangle and maximized state in `window.json` in the same data folder. Windows adjusts for disconnected
  displays. Closing while minimized never starts the next window minimized.

- **Only the formatting replies really use:** bold, italics, inline code, headings, lists, code blocks, tables and links.
  Tables are laid out in the monospace face with box-drawing dividers so columns line up inside Fleet's fixed-height lines.
  Your own messages are never reformatted. Copying gives the text as shown, without the marks.
- **Message receipts.** A submitted message shows “Sent” while it awaits confirmation. “Read” is saved when Claude
  echoes its message ID, Codex records the matching user message in the turn, or Antigravity completes the matching
  prompt successfully. Codex accepting a follow-up into its queue leaves it “Sent.” Antigravity can replace a running
  prompt with a follow-up, so Fleet waits for confirmation of the latest prompt.
- **Pictures inline, loaded only while on screen.** Attached image files and local markdown images (`![alt](path)`) are drawn
  inside the conversation, scaled to fit without enlarging. Uploaded textures are capped at 1280 px on the longest side,
  and released as soon as they scroll off screen while keeping their natural dimensions so scrolling does not jump. Remote
  URLs and network shares are never loaded.
- **Attached pictures show before they are sent,** small and above their names, so a wrong choice is seen in time.
- **A click on a picture, or on a link to one, shows it inside Fleet** instead of in its folder, which is a button there.
  Only the open picture is uploaded at up to 3840 px, so text in a screenshot is sharp, and it goes back to 1280 px on closing.
- **One place for the agent's to-do list.** Updates from Claude (`TodoWrite`), Codex (`turn/plan/updated`), and Antigravity
  (`plan` / `update_steps`) replace a single collapsible card above the message box and are saved with the chat list.
- **A link never runs anything.** An agent wrote it, so files are shown in their folder instead of opened: they could be
  programs. Web pages (`http`, `https`) and local HTML pages (`.html`, `.htm`) open in the default browser; agents can also
  save and open an HTML page or chart through the `open_page` tool. A file on another computer is refused,
  because asking for it alone can send that computer the user's Windows login. Bare `http://` and `https://` web
  addresses are clickable too, without eating trailing punctuation.
- **Own message box.** Blood's one-line field drops line breaks and its larger editor does not take keys on Windows,
  so Fleet draws the box itself. Enter sends, Shift+Enter starts a new line, and it scrolls after 8 lines. Typing `@`
  opens a pop-up of project files (from `git ls-files`, falling back to a bounded directory walk) so a file can be
  mentioned and attached without opening the file picker.
- **Cleaner chat titles.** New chats skip fenced code blocks, markdown prefixes, and conversational filler openings when
  deriving a title from the first message. Agents can also update a chat's title (via Codex's `thread/name/updated` event
  or the `rename_chat` tool); a title the user renamed by hand is never overwritten automatically.
- **Removing a project only hides it.** Its folder and chats stay, and adding the folder again brings the chats back.
  A project with a reply in progress cannot be removed.
- **Deleting a chat is final** and also stops its Claude. The list is saved before the file goes, so a crash in
  between leaves an unused file, never a chat that cannot open.
- **Settling puts a chat away without deleting it.** It leaves the list and its file for `settled.db`, so hundreds of old
  chats cost no memory and no time at startup. One click brings a chat back and opens it, and the agent resumes its session.
  Only chats at rest can be settled, and Fleet never does it by itself.
- **`settled.db` is an ordinary SQLite file,** written by Blood's own `bsqlite`, so agents and other programs can use SQL on
  it. The table `settled` has `id`, `project`, `title`, `agent`, `model`, `settled_at` (Unix seconds), `size`, `info` (the
  chat's entry in `library.json`) and `messages_gz` (its old file, gzipped). Fleet opens it only for a moment at a time.
- **Old chats shrink to about a quarter.** 1,000 chats of 123 KB took 30 MB. Gzip did as well as zstd here, and every language
  can read it. Deleting settled chats also shrinks the file. Pasted pictures stay as they are until then.
- **A crash can leave a chat twice, never nowhere.** The database is written before the list changes, and the old file goes last.
  Where both have a chat, the list counts.
- **Settling removes a chat's own copy of the project,** often the largest part, but keeps its branch. The next message makes the
  copy again. Git refuses to remove one with uncommitted work, so that stays. Files git ignores go with the copy.
- **Replies are saved every 2 seconds** while they arrive, so a crash loses at most the last moments. The chat then
  continues in the same Claude session.
- **Messages not sent yet are kept in `drafts.json`,** with their attachments. It is written when you switch chats, send or close, and
  every 30 seconds if something changed, so typing itself never touches the disk.
- **Closing asks only while an agent has not finished,** in any chat, also one that waits for an answer. The question goes away by itself
  once the work is done. A minimized window comes back to show it.
- **The copy button on a reply copies what the agent wrote,** marks included, so it pastes well into another chat or a Markdown file.
  Copying a selection gives the text as shown. A reply interrupted by tools has the button on its last stretch, usually the answer.
- **Try again sends the last message again** and leaves the failed attempt in the chat, because the agent may already have done part
  of the work. It is saved with the chat, so it is still offered after a restart. A reply you stopped yourself does not get it.
- **The time a reply has been running moves in steps of 10 seconds** and uses the timer that already runs while an agent works.
- **Windows starts the editor and the terminal, not Fleet's job runner,** which ends its programs when Fleet closes. Programs are looked up
  before they start, so a file in the project with the same name never runs in their place. The editor is `editor` in
  `settings.json`, VS Code unless changed. The terminal is Windows Terminal, or PowerShell where that is missing.

## The look

- **A hull and a deck.** A near-black frame carries the sidebar and the title bar, and the chat sits on one lighter, rounded panel.
  Color is kept for meaning: blue for what acts or runs, amber for what waits for you, and one color per agent.
- **Each agent has a color,** shown as a dot on its chats, its models and its usage, so the sidebar says who works where.
- **Icons are text in the icon font that comes with Windows,** so there is nothing to ship or load, and Windows 10 has them too.
  A button that is only an icon shows its words under the pointer and gives them to screen readers.
- **Marks stay in the labels.** `✓`, `?`, `•`, `▾` and the like are drawn as icons but stay in the accessible name, so a screen reader
  and a headless run still tell the states apart. `unmarked` in `draw.blood` splits them.
- **Cards in the chat are drawn line by line.** Your message, a code block, a table and a tool's output each share one background,
  rounded at its first and last line. User bubbles are right-aligned and sized to hug their widest line, with the Sent/Read
  receipt sitting compactly underneath outside the card. `row_height` in `images.blood` is the only place that knows how high a line is.
  `HeightCache` in `images.blood` caches `f64` prefix sums of `row_height` for the active conversation (updated incrementally from
  the earliest modified line while streaming), so total height is O(1) and `visible_window` uses O(log N) binary search instead of
  scanning every line on each frame. Hot-path readers pass `s.chats[at].chat`, `s.changes.view`, and `s.file_view.view` directly as
  borrowed arguments rather than through `if` expressions that clone the whole `Chat`.
- **Nothing moves by itself.** A running agent is a still dot, because an animation would redraw the window all the time.
- **The chat glides after the wheel.** One notch goes about as far as in a browser and takes a fifth of a second. Frames are
  drawn only until it lands. Opening a chat or a tool's details and new text in a reply do not glide. Windows' "animation effects" setting
  turns it off. Lists beside the chat use the glide of Blood's own scroll area.
  Each frame is drawn for the moment the screen shows it (`Pace` in `main.blood`), not for the clock: the wheel makes Blood draw between
  two frames, and by the clock the chat would stop and jump at every notch.
- **The panel is no box while the conversation glides.** Drawing takes Fleet under a millisecond, but on built-in graphics the
  boxes behind the window and the main column took so long that most frames missed a refresh. `backdrop.blood` then puts a stretched
  texture behind the conversation, and small boxes behind what stands still. The price is that Blood smooths gliding text in
  gray instead of with ClearType, so the usual backgrounds come back 8 points before the end, while the text still moves. At
  rest nothing is different. A look that moves the panel or lets something shine through keeps the usual ones. So: no new large backgrounds.
- **One picture is read per frame.** A large screenshot takes about 30 ms, and several at once would add up.

- **One file, applied while Fleet runs.** `look\look.json` in the data folder holds only what differs from normal, over the
  theme in `settings.json`. `{}` is Fleet as it comes. Agents edit it with the file tools they already have.
- **Parts, not only colors.** Every button, label and area is a named part with its own size, colors, spacing and words, and
  `layout` lists which parts sit in which place. A part left out of every place is hidden. A few cannot be hidden, because
  Fleet is unusable without them: the conversation, the message box, an agent's question and the note about a mistake.
- **A part looks up its own setting, then its group's, then the shared theme's.** So one button can be bigger, or all of them.
- **A mistake never breaks the window.** Sizes have limits, unknown names are refused, and the whole file is refused with a
  note that says what is wrong. The last good look stays.
- **The guide is written from the same table that checks the file,** at every start, so it cannot fall behind the program.
  `customize_fleet` returns it with the current look and its mistakes, because an agent in another project never sees
  this repository's `AGENTS.md`. Agents working here are pointed at the same file.
- **No timer of its own.** Fleet looks at the file at most once a second, when something already woke it. After an agent's
  edit that is about a second; a hand edit while Fleet sits idle waits for the next click or key, or up to 30 seconds.

## More agents

- **Each maker's own program, as T3 Code does it.** Fleet starts `claude`, `codex app-server` and `agy acp`, the
  interfaces the makers offer to other apps, and names itself to them as Fleet. The user signs in to those programs
  directly. Fleet never reads, stores or passes on a login.
- **One shared link.** Codex and Antigravity both speak JSON-RPC and agree on a session first, so `agent.blood` does
  that for both. Each has its own small reader that turns its messages into the same events as Claude's.
- **The agent is fixed once a chat has a message.** Agents cannot read each other's sessions, so switching would
  lose the conversation. The model can still change.
- **Claude's built-in choices name exact model generations.** Chats using a Claude alias still follow the agent's
  default for that family. Codex and Antigravity include the models reported by the installed clients. Fleet uses the
  expanded defaults when a settings list still matches the old generated list, and respects customized lists.
- **Effort defaults to medium.** Fleet offers levels for the selected model. Switching to a model that cannot use the saved
  effort falls back to medium. Haiku 4.5 and Antigravity orchestrators have no effort control. Unlisted models use the
  agent's standard range. Changing the effort restarts the agent, as with the model.
- **One button opens agent, model and effort together,** so the message box stays calm and narrow windows have room. Choosing a
  model closes it. Dragging the effort does not, and it cannot be opened while the agent replies.
- **Codex starts through a shell,** because npm installs it as a script. That shell runs in Codex's own folder, because in the
  project folder a file with the right name could take the place of Node.
- **Requests from an agent are answered or refused, never ignored.** An unanswered request would leave the reply hanging.
  Fleet passes on questions, and offers no approvals.
- **A question shows above the message box, not in the conversation,** so it stays in sight while reading back. One click
  answers it. Where several choices fit, they are marked first and sent together. Typed text counts as the user's own
  answer. A chat that waits for an answer has a `?` in the sidebar.
- **Each agent asks in its own way.** Claude has the question tool only when Fleet handles its permission requests
  (`--permission-prompt-tool stdio`), so Fleet also has to refuse the ones it does not know. Antigravity asks only if
  Fleet says it can show forms. Both wait. Codex goes on working and takes an ordinary message as the answer, so its
  question also stays after the reply has ended.
- **A message sent during a reply goes out at once.** Claude takes it as another message, Codex as `turn/steer`, and
  Antigravity ends the running request and goes on under the new one. It waits only while an agent starts, or until Codex
  has named the reply. If the reply ended just before, the message starts the next one. Stopping drops what still waits.
- **Such a message does not cut a paragraph in two.** What the agent was writing is finished above it. Antigravity sends
  no mark where a text begins, so there the reply goes on below.
- **Antigravity's edits are compared by Fleet,** since it sends the whole file before and after. Two far apart changes
  in one step also show the lines between them.
- **Shortened memory, fullness, and usage come from the agents themselves.** Claude sends `compact_boundary`,
  per-turn token usage, `modelUsage.*.contextWindow` and `rate_limit_event`; Codex sends `contextCompaction`,
  `thread/tokenUsage/updated`, `account/rateLimits/updated` and answers `account/rateLimits/read`; Antigravity sends
  `usage_update` (where a sharp drop in used tokens also marks a shortened chat) and reports account quota through
  `agy usage --json`. Fleet never reads a login. Fullness sits in the message box toolbar, shortened memory sits as a
  notice inside the conversation, and per-agent usage lives in a collapsible footer in the sidebar (also opened by
  `/usage`). Replies only report limits as they go, so Fleet also asks each agent when it opens and when the panel
  opens: a short-lived `claude` with `get_usage`, `codex app-server` with `account/rateLimits/read`, and `agy usage
  --json`. None of them costs a message. At start-up only agents with saved limits are asked, and one that has not
  answered after 30 seconds is ended.

## Bigger tools

- **A leading `/` in the message box opens the active agent's installed skills.** Fleet scans conventional local skill folders in
  the chat's working directory and the user's agent directories when the menu opens. Each row uses the folder name and shows
  the description from `SKILL.md` front matter when present, shortened to one line. The list refreshes on reopening.
  Plugin inventories and custom skill registries are outside this scan. Choosing a skill inserts its reference in the
  draft (`$name` for Codex, `/name` for Claude and Antigravity), so the user can add instructions before sending.

- **Files go to agents by path.** All three open files and pictures themselves, so Fleet adds the paths to the message
  and never loads the files. A picture pasted from the clipboard is first saved under `files\`, and goes when its chat
  is deleted.
- **Dropped files come from Windows directly.** Blood does not pass them on, so `drop.blood` listens in on the window's
  messages, takes only that one, and hands the paths to `update`. Remove it once Blood reports drops itself.
- **A chat follows its agent into a worktree the agent made itself.** Chats in one project folder would otherwise all show the
  same changes. The last worktree named by a command, by an edited path, or by the folder Codex reports for a command counts.
  Commands that only name the project do not lead back, since agents do that for many reasons; an edit there does, and so
  does removing the worktree. Reads never count. Only the changes and the branch follow: the agent still starts in the
  project folder, where its session is, and Files still lists that folder.
- **Branches are read from git's own files,** `HEAD` and `.git/worktrees`, without starting git: when Fleet asks for changes,
  when a tool ends, and on the 30-second timer. Without a branch the sidebar shows the short commit.
- **An own copy is a git worktree** on a new branch, `fleet/` and the end of the chat's ID, kept in Fleet's data folder.
  It starts from the last commit, so changes not committed yet, and ignored files such as `.env`, are not in it.
  Bring back in Changes asks the chat's agent to commit the task's changes and merge the copy's branch into the
  branch currently checked out in the original project. The request asks the agent to check the destination first,
  abort and report conflicts, and keep the copy and branch. The draft stays in the composer.
- **Deleting a chat never deletes work.** Git itself refuses to remove a copy with uncommitted changes or a branch with
  commits that are not merged, and Fleet then says what stays. Ignored files in the copy do go.
- **Agents work together over Fleet's MCP tool server.** Every agent runs `fleet.exe --tools --data DIR --chat ID`
  (about 1 MB), with `--no-delegate` for child chats. Read-only tools (`list_chats`, `read_chat`, `task_status`) read
  Fleet's saved JSON files directly without talking to the window. Delegation tools (`delegate_task`, `task_cancel`)
  exchange small JSON files in `tasks\` with the running Fleet process. In `async` mode, Fleet delivers the child's
  final reply back to the parent chat once the parent is idle; in `wait` mode, the tool waits up to 45 s and returns
  the result directly without double-delivering. `start_chat` still starts a top-level chat for the user whose reply
  does not return.
- **Agents tidy up through the running Fleet.** `settle_chats`, `restore_chats` and `delete_settled_chats` go the same way as
  delegation, so the window follows at once. `first: 100` means the 100 settled first, in the current project unless it says
  `all`. Deleting works only on settled chats, and child chats have none of the three. `list_chats` with `settled: true` and
  `read_chat` read the database directly.
- **A chat started or delegated by an agent cannot delegate or start more,** so one misunderstanding cannot multiply
  into many paid chats. It can still list and read other chats.
- **Users can attach another chat to a message** with the chat button in the composer. Fleet sends the chat's title and ID in
  the message so the agent reads it with `read_chat`.

## Running without a window

- **The same app, drawn offscreen.** Agents do most of the work on Fleet, and they cannot look at a window. The headless
  build uses the real `update` and `draw` with real fonts, follows a script, and saves pictures. It is a separate
  program, so the app itself carries none of it.
- **Stand-in agents are real programs.** They are found on the `PATH` and spoken to over pipes like the real ones, so
  starting, stopping and crashing are tested too. They only know what they were written to say: a change in a real
  agent's format shows up with `-Real`, not here.
- **It keeps its own clipboard,** so a check never replaces what the user copied.
- **Every run fails above 200 MB,** the limit in [MAP.md](../MAP.md).
