# Blood window library, as Fleet uses it

Checked against Blood 0.0.30. Read this instead of the library's source. For anything missing, `blood show ui.NAME`
prints one definition with its fields, and `blood show --docs ui.View.NAME` explains one function.

## Layout

All on `mut v: ui.View<Msg>`. `key` must be unique among siblings. `_ix(i, ..)` and `_at("name", i, ..)` are for loops.

```
v.row(key, Box) { mut v => .. }     v.col(..)  v.stack(..)  v.scroll(..)     side by side, below, on top, scrolling
v.row_ix(i, Box) { mut v => .. }    v.row_at("name", i, Box) { mut v => .. }  the same for col and stack
v.rect(key, Box)                    v.text(key, text, style_id)
v.space()                           v.spacer(key, w, h)                       fills what is left, or a set size
v.list(key, Box, ListAt) { .. }     draws only rows first..end; see `conversation` in draw.blood
v.field(key, label, value, ui.FieldSpec { style, h }) { move text => .Naming(move text) }     one line only
v.image(key, ui.Size { w, h }, image_id)    v.image_styled(key, size, image_id, style_id)     uploaded RGBA8 image
v.vp() -> Size                      v.measure_text(text, font) -> f32         window size, text width
```

- `ui.Box { style, w = .Fill, h = .Hug, gap, min_w, max_w, min_h, max_h, align = .Start, justify, pad }`.
  **Width fills by default and height hugs.** Sizes are `.Fixed(12.0)`, `.Fill` or `.Hug`.
- `align` is across the row or column: `.Start`, `.Center`, `.End`, `.Baseline`.
- `ui.Insets { left, top, right, bottom }`, `ui.Insets.all(8.0)`, `ui.Insets.xy(x, y)`.
- `ui.ListAt { first, end, anchor, top, sticky: .None, count }`.

## Style

`let id = v.style(ui.Style { .. })`, then `Box { style: id }` or `v.text(key, text, id)`. The fields Fleet uses:

- `bg`, `hover_bg`, `border`, `color`: `Option<ui.Color>`, so `.Some(color(t.input))`. `border` also needs `border_w`.
- A `bg` on a text style is not drawn: put it on a box around the text. `radii` rounds single corners, `shadow_blur`, `shadow_dy` and
  `shadow_alpha` lift a box.
- **A box as large as the window is slow on built-in graphics**, and one with only a border costs as much as a filled one, since its
  shader runs over the whole area. `v.image` with a texture of one color is cheap. See `backdrop.blood`.
- Text gets ClearType only where an opaque box is behind all of it, not on an image or the bare window.
- A border on a box without a `radius` is rounded to whole pixels; with one it is blended. At 125% that shows.
- `v.image_styled` does not round its image when the style has only a `radius`.
- A `radius` is limited to half the height of its box.
- `radius`, `pad`, `font`, `clip_children`, `overlay`. An overlay blocks clicks and keys behind it.
- `ui.Font.sized(size, face)`, with `ui.FACE_REGULAR`, `FACE_MEDIUM`, `FACE_SEMIBOLD`, `FACE_BOLD` or `FACE_MONO`. Own fonts start at
  `ui.FACE_USER` and are registered twice: `r.font` in `main`, and `g.sh.font` in `headless`.

Use Fleet's helpers first: `color`, `ink` (text style), `mono` (code style) and `item` (clickable row), all in `draw.blood`.

## Input

```
v.on_click(msg)                 inside the open box before its children, or right after it closes
v.key(.Escape, ui.Mods {}, msg)                    shortcut for the whole window
v.on_key(.Enter, ui.Mods {}, msg)                  only while the node just declared has focus
v.on_input { move e => match e.kind { .. } }       returns .Send(msg), .Take (swallow it) or .Pass
```

- `e` has `kind`, `x`, `y` (from the node's corner), `rect` and `mods`. Kinds: `.Down { button, clicks }`, `.Move`, `.Up { button }`,
  `.Cancel`, `.Leave`, `.Wheel { dx, dy, precise }`, `.Key { key, repeat }`, `.Text { text }`, `.Composing { text, caret }`, `.Focus`, `.Blur`.
  End the match with `_ => .Pass`.
- `ui.Mods { cmd, shift, opt, ctrl }`. **Ctrl on Windows is `cmd`.** Letters are `.Char { ch: 'c' }`, F2 is `.F { n: 2u8 }`.
- **`on_input` on a box with `on_click` swallows the click.** Handle `.Down` in `on_input` instead, as the model button does.
- **Put `on_input` for a `v.list` after the list closes.** Inside it does nothing.
- Dragging: `.Down` sends a message that sets a `held` flag, `.Move` acts while it is set, `.Up` and `.Cancel` clear it.
  `effort_bar` in `draw.blood` is the shortest example.
- Move the focus from `update`: `cmds.focus(draft_id())`. An id is the path of keys: `ui.key("window").child("root")`.
- **`v.describe_label` names the last closed child, so call it before the children** to name the open box.
- Under the pointer: `v.is_hovered(v.scope_id())` inside the open box. A larger child of a fixed box hangs out evenly on both sides.
- For screen readers and headless `click`: `v.describe_label(text)`, `v.describe(0, value)`, `v.describe_range(now, min, max, false, true)`, `v.describe_image(label)`.
- Images: `sh.upload_image(rgba, w, h) -> ui.ImageId` and `sh.release_image(id)` on `ui.Window` (from `Runner.take_slot` / `restore_slot` in `main`, or `g.sh` in `headless`).

## Window, timers and clipboard

These are in `main` in `main.blood`. `r.next(mut s, shell, draw, update)` runs one turn.

- In `shell`: `sh.window(ui.app.MAIN, title, w, h)`, `sh.on_change({ info => .Resized(info.w) })`,
  `sh.every("name", std.time.millis(33), .Tick)`. A timer lives only while each turn declares it.
- `v.spring("name", target, token)` in `draw` is a number on its way to `target`. It draws each frame until it lands, then stops. Another name starts
  in place. `motion.Token` needs a `Dep` on `motion`. In a test, `.Tick { now_ns }` moves time on; `w.prefer(.Reduced)` skips the way there.
- A wheel notch is 100 points at Windows' default of three lines. `v.scroll` glides there by itself; `on_input` gets it whole, at once.
- `r.send(mut s, ui.app.MAIN, msg, update)` puts in a message from outside. `r.window_handle(ui.app.MAIN)` is the Windows handle.
- Clipboard, text only: go through `copy_out` and `paste_in`, so headless runs leave the real one alone.

## Tests

```
let w = ui.Scene.open<Msg>(64, 1100.0, 760.0)
let sh = ui.FakeShell {}
let _ = w.step_with(s, mut sh, ui.OutlineText {}, draw)
w.input_with(mut s, .Wheel { x: 600.0, y: 200.0, dy: 500.0 }, draw, on_test)
```

Inputs: `.Move { x, y }`, `.Down { x, y }`, `.Up { x, y }`, `.Wheel { x, y, dy }`, `.Key { key, mods }`, `.Commit { text }`.
`sample` and `on_test` are at the top of `main_tests.blood`. `on_test` handles only some messages, so add yours there.

## What the library cannot do on Windows

Already looked into, so do not search for these again:

- `v.field` drops line breaks, and up to 0.0.28 the larger editor took no keys (0.0.29 added them, not tried here yet). Fleet's own message box is `draft.blood` and `draft_box`.
- No dropped files (`drop.blood` does it), and its folder picker is broken (`jobs.blood` uses a PowerShell one, see
  [the Blood issue](https://github.com/anomalyco/blood/issues/214)).
- Text is measured while drawing, so a changed layout can need more than one pass offscreen. `paint` in `headless.blood` does three.
