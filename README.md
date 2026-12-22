# Landin GUI

A library for graphical user interfaces written in
[Landin](https://github.com/701-dev/Landin), for one range of targets:
a 128 by 64 monochrome panel on a microcontroller at one end, and
Windows, macOS, Linux and the browser at the other.

**Status: begun, not usable.** The package builds and holds seven
modules: widget identity, the frame's lifecycle over bounded storage
with focus and navigation by keys or an encoder, layout, the boundary
through which the caller measures text, the theme's tokens, the
first widgets, a label, a button, a check box and a single-line text
field, run headless in tests, and the drawing list as a backend
replays it, at any scale, in strips, with the damage between frames.
There is no window yet.
[What the product does today](docs/capabilities.md) is the full list.

## What it is to become

- **The same model at every size.** An application builds its tree of
  widgets again for every frame and keeps its own state. The library
  gives back what to draw and what happened.
- **Accessible from the first widget.** Every widget has a role and a
  name, offered through the platform's own accessibility interface.
- **The platform's own text.** DirectWrite, CoreText, the browser's text
  and Linux's text stack lay out and draw text, so right-to-left text and
  input methods work as users expect. Firmware draws from prepared glyph
  sets.
- **Usable without a pointer** on every target, down to a few buttons or
  a rotary encoder.
- **A look of its own**, drawn by the library: Apple's System 7 and 8 and
  BeOS, with present-day idioms, themed through tokens.
- **No loop of its own.** The application or the platform calls one step
  per frame, and the library runs without a window in a test.

The reasons for each are in [the orientation](handoff.md) and in the
[decisions](docs/decisions.md).

## Building it

The library needs Landin 0.2.15 or later; [Installing
Landin](https://github.com/701-dev/Landin/blob/main/docs/install.md) says
how to get its compiler, `refine`. In a clone of this repository:

```sh
refine build     # checks every module of the package
refine test      # runs every module's tests
```

With Nix, `nix develop` gives a shell with the pinned compiler, and
`scripts/refine` stands for `refine` without one.

The package is `dev701/gui`. That name is provisional.

## Where to read more

| document | what it holds |
|---|---|
| [SPEC.md](SPEC.md) | what the library does, rule by rule |
| [handoff.md](handoff.md) | the design in one page, and what was dropped |
| [docs/decisions.md](docs/decisions.md) | each choice, its alternative and what pins it |
| [docs/capabilities.md](docs/capabilities.md) | what works today |
| [ROADMAP.md](ROADMAP.md) | the open work |
| [AGENTS.md](AGENTS.md), [docs/process.md](docs/process.md) | how work is done and checked here |

## Licence

MIT or Apache 2.0, at your choice: [LICENSE](LICENSE).
