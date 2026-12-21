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
- Each frame gives its drawing commands (filled and outlined rectangles
  in a theme colour's number), a wake time, a composition and a focus
  request, and a report counting every refusal ([0190] to [0210]).
- An accessibility snapshot of roles, states, rectangles and names is
  shown from one frame's finish to the next's, apart from the frame's
  storage ([0220], [0230]).
- Shown by `refine test`, module `frame`, fifteen cases in
  `frame_test.ldn`.

## Focus

- A widget is declared as a stop, a composite with items, an item or
  none, enabled or not; one widget holds focus, and each composite
  keeps its active child, so it is one stop that comes back to the item
  that was active (`SPEC.md` [0300], [0330]).
- The caller binds its keys to abstract actions on their press or
  release, and a rotary encoder's turn is an event: a desktop's Tab and
  arrows and a panel's three to five keys or encoder reach every stop
  and item, and activations, moves a widget takes as values and Escape
  are delivered as deeds into caller storage ([0310] to [0340]).
- Focus is repaired when its widget disappears or is disabled, to the
  next sibling of the last frame, else the previous, else an ancestor,
  else the first stop, and a composite's active child likewise ([0350],
  [0360]).
- A modal confines focus and says which widgets input may reach, and
  gives focus back to what opened it when it closes ([0370]).
- Shown by `refine test`, module `frame`, fourteen cases in
  `focus_test.ldn`, with no window and no loop.

## What does not exist yet

No window, no layout, no text, no theme and no widget: the frame's lists
and focus exist, but nothing yet draws into them or describes itself in
them. [The roadmap](../ROADMAP.md) holds that work.
