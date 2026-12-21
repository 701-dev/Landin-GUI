# Orientation

Everything a fresh reader, or a fresh session, needs before touching
anything. How work is done and checked is in
[docs/process.md](docs/process.md); what is left to do is in
[ROADMAP.md](ROADMAP.md).

## What this is

Landin GUI is a library for graphical user interfaces written in
[Landin](https://github.com/701-dev/Landin), a systems language without a
garbage collector, closures or destructors. It is for applications that
must run with one model from a 128 by 64 monochrome panel on a
microcontroller to Windows, macOS, Linux (X11 and Wayland) and the
browser; phones may follow. It draws its own widgets, in a look taken
from Apple's System 7 and 8 and from BeOS, and leaves text,
accessibility and input methods to each platform's own services. It is
developed outside Landin's repository and is the most demanding user of
Landin's graphics and window library. Its first version is far off.

Three things only this host or the maintainer's notes say:

- Standards the maintainer supplies, ISO 9241 and the documents on
  ergonomics and accessibility around it, go in `docs/literature/`, which
  Git ignores. Interface guidelines old and new are read for good ideas
  and bind nothing.
- Four changes for this library were handed to Landin's roadmap on
  2026-12-21, to its items for graphics, windows, glyph sets and small
  displays; whether they have landed is Landin's roadmap's to say.
  Requests to Landin go to its maintainer, who is also this project's.
- The compiler is not on this host's `PATH`. `scripts/refine` runs the
  one `flake.nix` pins, the published release, through `nix develop`;
  `nix build github:701-dev/Landin --no-link --print-out-paths` gives a
  directory whose `bin/refine` is Landin's latest published one.

## The design, in one page

**The tree is rebuilt every frame (D-6).** The application calls the
widgets it wants in a frame, in storage dropped after it, and keeps its
own state. A widget is known across frames by its id alone, a defined
function of its parent's id and a key (D-7). State between frames, such
as a scroll position, lives in a bounded store the caller supplies,
keyed by id.

**No loop of its own (D-13), and a list as output (D-14).** One step
takes events and returns a list of drawing commands and requests. The
application or the platform calls it. The same list goes to a software
rasterizer, a graphics processor or a display rendered in strips, and
two lists compared give the changed regions. Everything runs without a
window in a test.

**The platform's services, not copies of them.** Text is the platform's
where it has a text system (D-8), accessibility goes through the
platform's interface from the first widget (D-9), and the platform's own
menu bar, file dialogs and notifications are used where it imposes them
(D-10). On firmware there are prepared glyph sets and no accessibility
interface.

**Keys and buttons reach everything (D-11).** Focus is part of the core.

**Outside Landin, on top of its window provider (D-12).** This package
owns the text providers, accessibility, input methods, menus and
dialogs.

**Bounded and explicit, as Landin is.** The caller supplies storage; a
thing that does not fit is refused and never grown behind the caller's
back. This follows from the smallest target and has no decision of its
own yet.

## What was tried and dropped

- A retained tree of widget objects with callbacks (D-6).
- One shaper and rasterizer for text written in Landin and used on every
  platform (D-8). Landin's own plan for one was reduced to prepared glyph
  sets for the same reason.
- Wrapping each platform's native widgets (D-10).
- Windowing of the library's own, beside Landin's (D-12).
- A `run` call that owns the loop (D-13).
- Developing the library inside Landin's repository (D-12).
