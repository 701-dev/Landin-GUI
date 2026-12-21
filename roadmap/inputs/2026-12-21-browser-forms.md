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
two captures of each form. The run fails, rather than recording less, when a
tree lacks the named field or button within five seconds or a step of
the keys-only run does not move focus or count a press as keys should;
four runs in a row passed before these results were kept.

## The points

| Point | Canvas | Elements | How it was checked |
|---|---|---|---|
| Accessibility tree | textbox named `שם מלא (Full name)`, button `Send`, label text; canvas absent | the same, plus a `LabelText` node | `Accessibility.getFullAXTree` before and after typing; focused state and value follow |
| Composition | `compositionstart`, updates `にほ` and `日本`, `compositionend`; value `日本` in element and core | identical | `Input.imeSetComposition` then `Input.insertText`; the core saw the composition's length (2) and its end (0) |
| Caret by keys, mixed text | offsets 0 to 12 in order, core's caret equal | identical | `abc שלום def`, Home then ArrowRight twelve times, `selectionStart` and the core's caret read after each |
| Caret by pointer | 27 clicks across the field; offsets follow the visual order through the Hebrew run (7, 6, 5 left to right) | the same, two clicks one offset apart | `Input.dispatchMouseEvent` every 4 px; the 1 px difference is the field's border, which only the elements page has |
| Measuring text | whole run: canvas 87.47 px, layout 87.50 px | the same browser, the same numbers | canvas `measureText` of each logical prefix against a collapsed `Range` in a span |
| Placing a caret from measurements | canvas prefixes are wrong inside the Hebrew run, offsets 5 to 8, by up to 31 px | not needed: the browser places it | the same table; outside the run the two agree within 0.02 px |
| The field's room | an edit past 256 bytes of UTF-8 (255 `a` and `ש`, a paste of 1,020) is refused whole; 254 `a` and `ש`, 256 bytes, is kept | identical | `Input.insertText` over a selection; element and core values compared, no U+FFFD, no page error |
| Direction of a run | `١abc` (an Arabic-Indic digit first) left to right, focused in the `input` and drawn on the canvas | left to right in the `input` | `:dir(rtl)` on the `input`; the direction the canvas was given, recorded as it paints |
| Drawing list shared | all 9 commands of a frame painted | 0 of 9 painted; 3 nodes used | the canvas page counts each rectangle, ring and text as it paints it; the elements page has no painting code, so its 0 is by reading the code |
| Size loaded | 21,380 bytes, 8,305 compressed | 19,529 bytes, 7,628 compressed | file sizes, gzip level 9; the core is 9,011 bytes in both |

Both pages ran the form by keys alone, in a page of its own with no
pointer event (`keysOnly` in the results): Tab to the field, typing
`שלום abc`, Tab and Enter on the button, Tab round to the field,
Shift+Tab back and Space, the core counting two presses and following
the focus at each step.

## What this says

As far as Chromium reports them, the three points that hang on the
platform came out the same, because
the canvas way gives exactly those to real elements: the parallel tree
to accessibility and the `input` to editing, composition and the caret.
The canvas's own text measurement is enough for the width of a run and
not for a caret or a hit test in mixed-direction text, so those must
come from the browser's layout, which the `input` gives while the field
has focus.

What separates the two is the rest. The canvas page draws from the same
drawing list every other target receives; the elements page used none of
it, so each widget would be drawn a second time in CSS, with the theme
in two places. The canvas way costs 1.9 KB more, 0.7 KB compressed, for
its rasterizer, measured on this one form. By reading the code, the
rasterizer grows with the kinds of drawing command and the elements page
with the kinds of widget; how each grows was not measured.

## Found on the way

- Freestanding `wasm32` refuses every `extern(c)`, so the core can
  neither ask the page to measure text nor be called with arguments; the
  mailbox and the second call for measurement work round it (Q-32).
- A canvas has no automatic direction. A first-strong test of the page's
  own got `١abc` wrong, taking a weak digit for a strong letter; the
  page now asks a hidden probe element in the page with `dir=auto` (`resolvedRtl` in
  `site/form.js`). Canvas `fillText` then orders the mixed run
  correctly, as the captures show.
- The core first cut a long value at its 256 bytes, which could split a
  UTF-8 sequence, and a long paste overflowed the mailbox; both now
  refuse the edit and put back the text the core kept.
- The core's caret must follow `selectionchange` as well as `input`:
  keys and the pointer move it without an input event.
- The library's `refine build` read `spikes/browser/core` as one of its
  own modules until the trial became its own package with its own
  `landin.package`.

## Not checked

No screen reader ran and no real input method composed (SR-34, Q-33):
the reading above is the tree Chromium hands the platform, and the
composition is the one DevTools injects. Orca 51.1 was tried under Xvfb
with a private D-Bus session and xdotool; it echoed the keys but saw no
application, because Chromium never registered on the AT-SPI bus, whose
launcher starts dbus-broker through systemd. Only
Chromium was used, not Firefox or Safari. A field whose text is wider
than the field scrolls inside the `input` but not on the canvas, so the
picture may jump when focus leaves; that was not tried. Zoom, forced
colours, find in page and selecting the label's text were not tried;
on the canvas page the label is not selectable.
