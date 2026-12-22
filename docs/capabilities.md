# What the product does today

The maintained inventory of what a user can do with the product now. It is
derived from the implementation and its tests and decides nothing:
[SPEC.md](../SPEC.md) does. An item that changes a capability edits the
entry it changes rather than appending one, so that this page never
becomes a history.

## Building

- The package `dev701/gui` builds as a Landin library with Landin 0.2.15:
  `refine build`.
- Its tests run with `refine test`. They have run on Linux x86-64 only.
- `refine fmt --check .` holds every source to Landin's one layout.
- The gate runs all three beside the process's own checks, with the
  compiler `flake.nix` pins where the host has none. GitHub Actions
  runs the same commands on every push, on Linux x86-64.

## Widget identity

- `ident.root`, `ident.child` and `ident.indexed` give a widget an id
  that is the same in every frame and on every target, and `ident.absent`
  gives the id that means no widget (`SPEC.md` [0010] to [0050]). Shown
  by `refine test`, module `ident`, six cases.

## The frame

- A session over storage the caller supplies runs one frame at a time,
  driven from the caller's code with no loop of the library's: `start`
  with the events and the time, `appear`, `draw`, `describe` and the
  requests, then `finish` (`SPEC.md` [0100] to [0140]).
- A persistent store keyed by id admits a widget's record when first
  asked, refuses when full without evicting, keeps each focusable
  widget's parent and position, and retires records after a chosen
  number of absent frames ([0150] to [0180]).
- Each frame gives its drawing commands (fills, outlines and lines with
  a width in a theme colour's number, and runs of text whose bytes are
  copied into caller storage, each with its direction), each shown
  inside its own clip, cut by clips that nest eight deep and are refused
  past that, a wake time, a composition and a focus request,
  and a report counting every refusal ([0140], [0190] to [0210],
  [0240], [0800], [0810]).
- An accessibility snapshot of roles, states, rectangles, names and a
  text field's value is shown from one frame's finish to the next's,
  apart from the frame's storage ([0220] to [0250]).
- Shown by `refine test`, module `frame`, seventeen cases in
  `frame_test.ldn`.

## Focus

- A widget is declared as a stop, a composite with items, an item or
  none, enabled or not; one widget holds focus, and each composite
  keeps its active child, so it is one stop that comes back to the item
  that was active (`SPEC.md` [0300], [0330]).
- The caller binds its keys to abstract actions on their press or
  release, and a rotary encoder's turn is an event: a desktop's Tab and
  arrows and a panel's three to five keys or encoder reach every stop
  and item, and activations, moves a widget takes as values, Space, the
  text field's edits and Escape are delivered as deeds into caller
  storage, each with the event that gave it; while an input method
  composes, keys take no action ([0310] to [0340], [0700]).
- Focus is repaired when its widget disappears or is disabled, to the
  next sibling of the last frame, else the previous, else an ancestor,
  else the first stop, and a composite's active child likewise ([0350],
  [0360]).
- A modal confines focus and says which widgets input may reach, and
  gives focus back to what opened it when it closes ([0370]).
- Shown by `refine test`, module `frame`, fifteen cases in
  `focus_test.ldn`, with no window and no loop.

## Layout

- `layout.arrange` places items of measured sizes, in caller storage,
  along lines aligned to their logical start, end or centre, wraps them
  when the box narrows, and mirrors the whole layout for right-to-left
  text (`SPEC.md` [0400] to [0430]).
- Each item's visible part and cut, and a report of what was cut,
  hidden or refused for want of storage and of the content's extent
  ([0440], [0450]).
- Shown by `refine test`, module `layout`, six cases.

## Measuring text

- The caller's text system measures through `measure.measurer`: a run's
  advance, where it may be cut, a face's line metrics and where a caret
  steps; `elide` shortens what is drawn, never the text ([0460],
  [0470]).
- Shown by `refine test`, module `measure`, three cases, over a stub
  measurer.

## Theme tokens

- Colour tokens with a `host` palette after System 7, Mac OS 8 and BeOS,
  every text and part pair at WCAG 2.2 AA, and a one bit `panel`
  palette ([0480], [0490]).
- Size tokens set per profile from measured line or cell heights,
  among them a control's inset and a caret's width ([0500]).
- The `panel`'s state table, a channel per state, and the drawing of its
  frame, inversion and rings into the frame's commands ([0510] to
  [0530]); twelve widget states for the snapshot and the theme ([0540]).
- Shown by `refine test`, module `theme`, five cases, one of which draws
  every state combination of four kinds of widget on one bit.

## Widgets

- A label, a button, a check box and a single-line text field, each a
  call in every frame that declares it, takes its input, draws it from
  the tokens under the `panel` or the `host` profile and describes it
  with its role, name, states and box; the values are the
  application's (`SPEC.md` [0600] to [0640], [0660] to [0680]).
- The button, the check box and the field are reached and operated by
  keys alone, a desktop's or a panel's three keys or encoder, the label
  taking no focus, and the button and the check box by the pointer too, a click armed across frames ([0630] to [0650]). A
  field's text comes as text events: on a panel, from a keypad; three
  keys alone cannot enter text yet.
- The text field edits a single line in caller storage by grapheme
  clusters the caller's measure gives, takes the text typed while it
  had focus, shows an input method's composition at its caret without
  putting it in the value, commits and cancels it, tells the platform
  where its caret is, and refuses text that does not fit whole ([0700]
  to [0720]).
- A form of the four runs headless in a 128 by 64 panel viewport by its
  three keys and in a desktop viewport by keys, pointer and an input
  method, through the
  focused field's disappearance and a store of one record ([0730]).
  Shown by `refine test`, module `widget`, thirteen cases in
  `widget_test.ldn` and three in `form_test.ldn`.

## The drawing list

- A frame's picture, its commands, lettering, viewport and one scale,
  whole or fractional, is replayed in order to a painter the caller
  supplies, in device pixels by one rounding rule, each command clipped
  to what it shows, each run still a run of bytes with its face and
  direction (`SPEC.md` [0800] to [0840]).
- The commands that touch a band of device rows, in order and with no
  storage, so a display can be drawn a strip at a time ([0850]).
- The damage between two frames, matched by widget id, as rectangles in
  caller storage or the whole viewport, with a copy that keeps the last
  frame's picture in caller storage ([0860]).
- Shown by `refine test`, module `display`, five cases, and
  `picture_test.ldn` in module `widget`, three cases over the form.
  Nothing is rasterized yet.

## What does not exist yet

No window, no text system and no rasterizer: the widgets run headless,
and their drawing commands, snapshots and requests are read by tests,
not by a platform. The caret over text of mixed direction is not the platform's
yet. [The roadmap](../ROADMAP.md) holds that work.
