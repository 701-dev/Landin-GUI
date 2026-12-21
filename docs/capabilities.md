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

## Widget identity

- `ident.root`, `ident.child` and `ident.indexed` give a widget an id
  that is the same in every frame and on every target, and `ident.absent`
  gives the id that means no widget (`SPEC.md` [0010] to [0050]). Shown
  by `refine test`, module `ident`, six cases.

## What does not exist yet

No window, no events, no layout, no drawing, no text, no accessibility
and no widget. [The roadmap](../ROADMAP.md) holds that work.
