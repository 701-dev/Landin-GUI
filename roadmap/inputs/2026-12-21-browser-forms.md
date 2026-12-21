# Two ways to run in the browser, compared on one form

Measured 2026-12-21 on `epycmicro` (NixOS, x86-64), headless Chromium
158.0.8127.107 from the nixpkgs `flake.lock` pins, Landin `refine`
0.2.15. Cited by D-36.

## What was built

One form: a label in right-to-left text, `שם מלא (Full name)`, a text
field it names, and a button `Send`. Both ways share one Landin core,
`spikes/browser/core/form.ldn`, a program for freestanding `wasm32` that
rebuilds the frame on every call. A frame gives a drawing list
(rectangles, text runs, focus rings, in theme tokens) and widget nodes
(id from `ident`, role, name, value, focus, box, the id of the label).
The core owns the field's value and the focus order. The two pages
differ only in what they do with a frame:

- **Canvas** (`site/canvas.html`, `site/canvas.js`): rasterizes the
  drawing list on a canvas marked `aria-hidden`, and keeps a parallel
  tree of elements (`span`, `input`, `button`) at the nodes' boxes,
  transparent. The `input` is visible over the field while it has focus.
- **Elements** (`site/dom.html`, `site/dom.js`): makes a `label`, an
  `input` and a `button` from the nodes and lets the browser lay them
  out and draw them, styled from the same tokens written as CSS.

`spikes/browser/build.sh` builds the core, `serve.sh` serves both pages
and `check.sh` runs `check.mjs`, which drives both in Chromium over the
DevTools protocol and writes `spikes/browser/evidence/results.json` and
two captures of each form.

## The points

| Point | Canvas | Elements | How it was checked |
|---|---|---|---|
| Screen reader's tree | textbox named `שם מלא (Full name)`, button `Send`, label text; canvas absent | the same, plus a `LabelText` node | `Accessibility.getFullAXTree` before and after typing; focused state and value follow |
| Input method | `compositionstart`, updates `にほ` and `日本`, `compositionend`; value `日本` in element and core | identical | `Input.imeSetComposition` then `Input.insertText`; the core saw the composition's length (2) and its end (0) |
| Caret by keys, mixed text | offsets 0 to 12 in order, core's caret equal | identical | `abc שלום def`, Home then ArrowRight twelve times, `selectionStart` and the core's caret read after each |
| Caret by pointer | 27 clicks across the field; offsets follow the visual order through the Hebrew run (7, 6, 5 left to right) | the same, two clicks one offset apart | `Input.dispatchMouseEvent` every 4 px; the 1 px difference is the field's border, which only the elements page has |
| Measuring text | whole run: canvas 87.47 px, layout 87.50 px | the same browser, the same numbers | canvas `measureText` of each logical prefix against a collapsed `Range` in a span |
| Placing a caret from measurements | canvas prefixes are wrong inside the Hebrew run, offsets 5 to 8, by up to 31 px | not needed: the browser places it | the same table; outside the run the two agree within 0.02 px |
| Drawing list shared | all 9 commands used | 0 of 9 used; 3 nodes used | count of what each page reads of the last frame |
| Size loaded | 19,620 bytes, 7,657 compressed | 17,919 bytes, 7,000 compressed | file sizes, gzip level 9; the core is 9,043 bytes in both |

Both pages ran the form by keys alone: Tab to the field, typing, Tab and
Enter on the button, the core counting one press.

## What this says

The three points that hang on the platform came out the same, because
the canvas way gives exactly those to real elements: the parallel tree
to accessibility and the `input` to editing, composition and the caret.
The canvas's own text measurement is enough for the width of a run and
not for a caret or a hit test in mixed-direction text, so those must
come from the browser's layout, which the `input` gives while the field
has focus.

What separates the two is the rest. The canvas page draws from the same
drawing list every other target receives; the elements page used none of
it, so each widget would be drawn a second time in CSS, with the theme
in two places. The canvas way costs 1.7 KB more, 0.7 KB compressed, for
its rasterizer, a fixed cost that does not grow with widgets.

## Found on the way

- Freestanding `wasm32` refuses every `extern(c)`, so the core can
  neither ask the page to measure text nor be called with arguments; the
  mailbox and the second call for measurement work round it (Q-32).
- A canvas has no automatic direction: the page finds the first strong
  character itself (`firstStrongRtl` in `site/form.js`) and sets
  `direction`. Canvas `fillText` then orders the mixed run correctly, as
  the captures show.
- The core's caret must follow `selectionchange` as well as `input`:
  keys and the pointer move it without an input event.
- The library's `refine build` read `spikes/browser/core` as one of its
  own modules until the trial became its own package with its own
  `landin.package`.

## Not checked

No screen reader ran and no real input method composed (SR-34). Only
Chromium was used, not Firefox or Safari. A field whose text is wider
than the field scrolls inside the `input` but not on the canvas, so the
picture may jump when focus leaves; that was not tried. Zoom, forced
colours, find in page and selecting the label's text were not tried;
on the canvas page the label is not selectable.
