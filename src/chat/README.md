# src/chat: conversation state and line layout

One file, `chat.blood`, with no I/O and no drawing. A `Chat` holds `messages` (what is saved) and `lines` (what is drawn,
already wrapped). Every change to a message lays out its lines again. Print one function with `blood show fleet.chat.NAME`.

| To change | Look at |
|---|---|
| What is saved for a message | `Message`. New fields need a default, or older chats stop loading. |
| Kinds of lines and text styles | `Look`, `Ink`, and how they look in `pieces_of` in `src/app/draw.blood` |
| Which lines a message becomes | `Chat.lay_message`; `Chat.lay_reply` for headings, lists and code |
| Bold, italics, code and links | `inline`, with `link_at` and `bare_url_at` |
| Pictures | `is_local_image`, `image_at`, `Chat.put_reply` and `.Image` lines |
| Tables | `Chat.lay_table`, `Chat.put_table_row` |
| Wrapping and wide characters | `Chat.flow` for replies, `wrap` for plain text, `char_width` |
| Adding text, tools and notices | `Chat.ask`, `Chat.say`, `Chat.tool`, `Chat.helper_tool`, `Chat.tool_done`, `Chat.notice` |
| Copying a selection | `Chat.excerpt` |
| Opening a tool's details | `Chat.toggle` |
