# src/app: window, drawing, input

Find the row, then print just that function with `blood show fleet.app.NAME`. `main.blood` and `draw.blood` are about
10,000 tokens each, so do not read them whole. Window library: [docs/blood-ui.md](../../docs/blood-ui.md).

**How it runs:** input or a timer makes a `Msg`, `update` changes `State`, and `draw` shows `State`. Nothing else draws.

| To change | Look at |
|---|---|
| What a click or key does | `Msg`, then its arm in `update` (`main.blood`) |
| What the app remembers while running | `State`, `OpenChat` |
| Sending, stopping, and starting agents | `send`, `post`, `deliver`, `stop_reply`, `stop` |
| An agent's questions and their answers | `choose` and `answer`; `question_card` in `draw.blood` draws them |
| An agent's to-do list | `plan` on `ChatInfo`, `TogglePlan`, `plan_card` in `draw.blood` |
| Pictures inside the chat | `images.blood` (visible-only texture cache and eviction), `.Image` arm in `conversation` |
| Pictures attached to the message, and one shown whole | `thumbnail` and `viewer` in `draw.blood`, `view_picture` in `images.blood`, `linked_picture` in `jobs.blood` |
| What an agent's output does to a chat | `pump` reads it, `apply` handles each event, `finish` ends the reply |
| How a tool is named in the chat | `describe`, `State.step` |
| Timers, startup, command-line options | `main` |
| Saving | `save_library`, `save_chat`, `save_replies`, `save_drafts`; `save_all` when Fleet ends |
| Closing the window | `AskClose` in `update`, `close_question` in `draw.blood` |
| Sidebar, usage panel | `sidebar`, `projects`, `usage_footer` (`draw.blood`), `refresh_usage` (`jobs.blood`) |
| Search saved chats | `search.blood` here and in `src/store` |
| Any button or label that can be moved, hidden or restyled | `piece` and `bar` in `look.blood`; its options are in `src/store/look.blood` |
| Icons, agent colors, a tool's icon | `icons.blood` |
| What a button looks like inside, its hint | `clickable`, `lone_icon`, `unmarked` in `draw.blood` |
| Height of a chat line, cards in the chat | `row_height`, `card_of`, `card_ends` in `images.blood` |
| Title bar color | `paint_title` in `window.blood` |
| Applying a changed look | `refresh_look` in `look.blood` |
| The conversation | `conversation`, `pieces_of` (fonts and colors), `text_line` (one line, selection, caret) |
| Title, rename, delete | `piece` in `look.blood`; `header_asks` in `draw.blood` asks before deleting |
| Message box and its buttons | `composer`, `draft_box`, `draft_key`, `context_meter` |
| Agent, model and effort pop-up | `picker`, `effort_bar` |
| The backgrounds of the window and the main column | `draw` and `main_column` in `draw.blood`; while the conversation glides, `backdrop.blood` |
| Where the big parts sit | `draw`, and `chat_view_height` in `look.blood` when the height around the chat changes |
| Text editing in the message box | `draft.blood` |
| Files and Changes sidebar | `panel.blood` for navigation and drawing, `main.blood` for input |
| Mentioning project files with `@` | `mention.blood` (`sync_mention`, `pick_mention`, `mention_picker` in `draw.blood`) |
| File and folder pickers, pasted files, links, git copies | `jobs.blood`. Slow programs run as a `Job`, and `poll_jobs` collects them. |
| Window placement and Windows notifications | `window.blood`, native messages in `drop.blood` |
| Files dropped on the window | `drop.blood` |
| Copy buttons in the chat | `copy_label` and `conversation` in `draw.blood`, `copy_block` |
| Trying a failed reply again | `try_again`, `last_said`, `failed` on `ChatInfo` |
| Opening the chat's folder, editor or terminal | `opener` in `draw.blood`, `open_folder` in `window.blood` |
| Settled chats | `settle`, `restore`, `delete_settled` in `settled.blood`; `settled_list` in `draw.blood` draws them, `src/store/settled.blood` keeps them |
| Which worktree and branch a chat is on | `branches.blood` |
| The view of all changes | `changes.blood`; `changes_button` in `draw.blood` opens it, and `conversation` draws it |
| Script commands for headless runs | `follow` in `headless.blood`, listed at the top of `scripts/drive.ps1` |

**A new button or key takes:** a `Msg` case, its arm in `update`, a part in `src/store/look.blood` drawn by `piece`, and lines in `tests/headless`.
If it opens something outside the app, also refuse it in `feed` in `headless.blood`.
