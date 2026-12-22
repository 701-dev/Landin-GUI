# Roadmap

## Authority and scope

`SPEC.md` decides what the product does. This file is the sole authority
for open work: its phases, items, dependencies and gates. A work item
cannot overrule the specification; a change to what the product does
updates `SPEC.md`, the tests that pin it and this file together.

There is no second list. Work is not tracked in issue files, in `TODO`
comments, in the specification or in a chat: an idea that is not an item
here, a row under `roadmap/register/` or a question under
`roadmap/questions/` is not planned. Item, row and question identities are
cited in this file and under `roadmap/` and nowhere else; `check.py`
refuses one anywhere else, outside a code span.

This roadmap covers the Landin GUI library: its core (identity, the
frame's step, layout, focus, the drawing list), its providers for text,
accessibility and input methods on each platform, its widgets and theme,
and the tools and tests that belong to them. It also covers trials whose
only product is a decision and the evidence for it; their code stays
under `spikes/` and is no part of the library.

Landin itself is outside it: the language, the compiler `refine` and
Landin's library, including the drawing, window, glyph-set and
small-display modules this library builds on. Those are planned in
Landin's own roadmap. What this work needs from Landin, or learns about
it, is put to the maintainer, who owns both, and is never an item here.

Applications built with the library are outside it too, apart from the
examples its tests run.

Releases and version designations are outside every item: each needs the
maintainer's explicit decision.

## Mechanics

**Identities.** Phases are `R1`, `R2` and so on, in order, and each ends in
one gate. Items are `R1.10`, `R1.20`, spaced in tens; work found between
two items takes a unit identity, the earlier item's number plus one, so 21
after 20. An identity is never reused or renumbered. An item that will not
be done keeps its heading with the title marked `(retired)` and a
paragraph saying why, and no status, dependency, promotion or review line; a phase
retired before it started keeps its heading the same way, with no item and
no gate. Every live item has one status line, one dependency line and its
exit evidence:

```text
### R2.10 — Title

Status: active
Depends on: R1.20

What the item does, in a paragraph or two.
Exit evidence: what will exist, and the test or run that shows it.
```

A status is `planned`, `active`, `blocked` or `complete`. `blocked`
carries one `Blocked because:` line, which no other status keeps. An item
is `active` or `complete` only when its dependencies are complete; several
may be active at once. There are no dates, estimates or versions here.

**Order.** Items are worked in the order they stand in this file. The
current item is the first that is `active`, or `planned` with its
dependencies complete; `python3 scripts/item.py status` names it, and no
document stores it (D-3). An item whose dependencies are complete may run
beside it.

**Completion.** An item is complete when its exit evidence exists. It then
gets a `Done:` paragraph of a few lines, which `check.py` holds to a byte
budget: what now exists and the evidence for it, by name. The reasoning
goes in the commits and in the decisions under `docs/decisions/`; the
roadmap does not narrate. The gate's pass on the promoted tree is recorded
as a note on the promoted commit (D-2), `git notes --ref=gate show COMMIT`.
A phase's gate is claimed when all its items have their exit evidence:
the change that completes the last item adds one line under the gate's
heading, `Claimed: ` and the commit or date.

**Authority.** An item's agent decides everything inside its item, checks
it with the exact tests for what it touches, commits it complete on its
branch and removes its worktree and branch once it has landed, without
asking again. Who gates and promotes is `process.toml`'s to say: alone, the
item's agent on its own passed gate; in batches, the batch's integrator,
and an item does not push, gate or promote alone. An item opts out with
one line, `Promotion: maintainer`, which returns promotion of any
candidate holding it to the maintainer, whose own word for that candidate
lets it be promoted with `--maintainer`. An item whose change needs a
second judgement says `Review: required`, and `process.toml`'s
`review.level` says whether that line, every item or none is held to a
passed review before promotion. What the product does, anything
breaking for its users, an exception to a rule here and every release or
version are the maintainer's, asked as questions.

**The register.** A row is only for what outlives the item that met it and
waits for a trigger. A finding the item fixes is named in its commit
message and its `Done:` paragraph, not filed. Each row is one file under
`roadmap/register/`, its identity the file name, `SR-1` onward: a front
matter block of `key: value` lines, then a body of a few lines saying what
stands and what would complete it. The keys are `kind` (`limit`, `watch`,
`defect`, `proposal` or `usability`), `family` (one of `process.toml`'s),
`status` (`open`, or `scheduled: R2.10` with the items that take it on,
each of whose text names the row), `opened` (a date), `activation` (what
triggers it), `effort` and `impact` (each `S`, `M` or `L`) and `count`
(the number of complete items when it was filed or last kept).
`python3 scripts/next_id.py --row --file` writes one. A settled or retired
row has no file: it is deleted in the commit that says why, and the
history keeps it. `roadmap/register.md` is generated and never edited.

The register holds at most 60 open rows; at the cap an item cannot close
until it has brought the count under it. An open row that has stood
through more than ten completed items is reviewed: scheduled on an item,
put to the maintainer for retirement, or kept with a body line `Kept:` and
one sentence saying why, which restarts its count. An item's agent may
delete a row its change fixed or one that duplicates another, naming the
evidence in the commit; retiring a row as not worth doing is the
maintainer's.

**Questions.** A decision only the maintainer can take is a question, one
file under `roadmap/questions/`, `Q-1` onward, never a register row and
never asked only in a report or a chat. The file begins with the question
as its heading, then `Asked by WHO on DATE.`, then what the maintainer
needs to decide it, and four paragraphs each opening with its label in
bold: `Options:`, a list numbered from 1 with at least two;
`Recommendation:`; `Default until answered:`, in words and not by an
option's number alone; and `What waits on the answer:`, the work it holds
up or `nothing`. The asker carries on with the default and with everything
the answer cannot change; a stated default is not approval for an action
that needs the answer. A question closes with one paragraph, `**Answer
(YYYY-MM-DD, the maintainer):**`, in the maintainer's words (or naming
whoever the maintainer had answer it), and where the
answer is a rule, a decision under `docs/decisions/`. A decision reopened
is a new question. `roadmap/register.md` lists the open ones with their
defaults.

**Inputs.** A measurement, inventory or review that a decision item cites
is a file under `roadmap/inputs/`, dated in its name when it is a
measurement.

The gate is a safety net rather than a verdict: green says a tree passed
there, and no item claims more.

## R1 — The template made the project's own

The first phase of every project started from this template. Its items
replace the template's placeholders with the product's own text and
checks; `python3 check.py` notes each part still marked `TEMPLATE:`.

### R1.10 — The product named, specified and begun

Status: complete
Depends on: none

Write what the product is: `README.md`, the scope paragraphs of this
file's "Authority and scope", the first rules of `SPEC.md`, the
orientation in `handoff.md`, the repository state and design constraints
in `AGENTS.md`, and the register's families in `process.toml`. Write the
first slice of the product that those rules describe, with the tests that
pin them, and list it in `docs/capabilities.md`: a decision names the
test that pins it, and that test is in the tree by the same commit.
Exit evidence: the product's first tests pass, and the only `still the
template's` note `python3 check.py` prints is the one for the commands
in `AGENTS.md`.

Done: The product is Landin GUI, the package `dev701/gui`. `README.md`,
`handoff.md`, `AGENTS.md` and this file's scope say what it is; D-6 to
D-14 record its design. `SPEC.md` [0010] to [0050] define widget
identity, the module `ident` implements it and `ident/ident_test.ldn`
pins it against `scripts/tests/ident_reference.py`: `refine test`, six
cases passed with Landin 0.2.15 on Linux x86-64. `python3 check.py`
prints only the note for the commands in `AGENTS.md`. Q-2 asks the
package's name and Q-3 whether to create the remote. R2 holds the two
trials.

### R1.20 — The product's own gate

Status: complete
Depends on: R1.10

The product's build, tests and lints join `process.toml`'s gate commands
beside the process's own tests, `AGENTS.md` lists them and how to select
one test, and the pinned environment in `flake.nix` provides what they
need. Where a CI host runs the project's workflow, it runs the same
commands; the workflow file alone, with no host running it, is not CI. Q-1 decides
whether the project starts in batches, and SR-1 says what a remote gate
would need.
Exit evidence: a gate run, recorded by `item.py gate`, that builds and
tests the product, with no `still the template's` note left; and, where
a CI host runs the workflow, that run passing on the same commit.

Done: `flake.nix` takes Landin's flake as an input, which pins the
published `refine` 0.2.15 by `flake.lock`. `process.toml`'s gate adds
`refine fmt --check .`, `refine build` and `refine test`, each through
`scripts/refine`, which takes the compiler from `PATH` or the pinned
environment (D-16, pinned by `scripts/tests/test_gate.py`); the Python
commands go through `scripts/py`, so the gate runs where neither tool is
on `PATH`. `AGENTS.md` lists the commands and how to select one test,
with no `still the template's` note left. The workflow installs Nix for
the compiler. Evidence: `item.py gate R1.20`'s run, and GitHub Actions'
run of the workflow on the promoted commit.

### R1 gate

Claimed when both items are complete: the project then runs on its own
documents and its own gate.

Claimed: 5c4ac86db6d5 (2026-12-21)

## R2 — Trials that decide the platform layer

Two trials, each ending in a decision and a dated input under
`roadmap/inputs/`. Their code stays under `spikes/` and no rule of
`SPEC.md` changes. They may run side by side.

### R2.10 — A window on macOS, driven from Landin

Status: complete
Depends on: R1.20

Find out whether the macOS layer can be written in Landin alone. A Landin
program reaches AppKit through the Objective-C runtime over the C
boundary, opens a window while AppKit owns the loop, shows a software
image, receives keys and a pointer, lays out and draws one line of text
with CoreText including a right-to-left run, takes composed text from an
input method, and offers one button with a name to VoiceOver. It runs on
the maintainer's Mac. Record what Landin's C boundary, linking of
frameworks and package build lacked, with a runnable case for each.
Exit evidence: the program and its build command under `spikes/macos/`,
an input that says for each of the six parts whether it worked and how
it was checked, and a decision on whether the layer is Landin alone or
needs a shim in C or Objective-C.

Done: `spikes/macos/` holds the program, Landin alone over libobjc and
AppKit loaded by `dlopen`, its own package, with `build.sh` and
`check.sh`, whose Swift checker drives it into `evidence/results.json`.
The input `roadmap/inputs/2026-12-21-macos-window.md` gives the six
parts, all worked on an unlocked session (Q-52): window, image, rtl run,
keys and pointer, dead-key and Japanese composition, the button's tree. `cases/run.sh` holds what Landin lacked (Q-53).
D-56: no shim. SR-54: stale `refine` on PATH.

### R2.20 — Drawing, text and accessibility in the browser

Status: complete
Depends on: R1.20

Compare two ways to run in the browser on one small form: a button, a
text field and a label with right-to-left text. In the first the library
draws on a canvas, a hidden parallel tree of elements carries
accessibility, and a real input element lies over the focused field. In
the second each widget is an element and the browser draws it. Judge
each on a screen reader's reading of the form, an input method composing
in the field, measuring text and placing a caret in mixed-direction
text, how much of the drawing list (D-14) it can share with other
targets, and the size of what is loaded.
Exit evidence: both forms under `spikes/browser/` with the commands that
build and serve them, an input with the comparison and how each point
was checked, and a decision naming the way the library takes.

Done: `spikes/browser/` holds both forms over one Landin core for
freestanding wasm32, its own package so the library's build skips it,
with `build.sh`, `serve.sh` and `check.sh`, which drives both in headless
Chromium 158 into `evidence/results.json`. The input
`roadmap/inputs/2026-12-21-browser-forms.md` compares them: in Chromium's
tree role, name, value and focus agree, as do composition and carets; canvas
prefixes misplace the caret in Hebrew; the elements way paints none of
the drawing list. D-36 takes the canvas way. Q-32 asks for wasm32
imports, Q-33 and SR-34 hold the real reader.

### R2 gate

Claimed when both trials have their decisions: the platform layer's
shape on macOS and in the browser is then settled by evidence.

Claimed: 2026-12-21

## R3 — The headless core and first widgets

Build the platform-independent core of `dev701/gui` in Landin, and the
first widgets on it. Nothing here needs a window: every item runs
headless under `refine test`, on both profiles, the `panel` (128 by 64,
one bit, three to five keys or a rotary encoder) and the `host` (a
desktop or a browser), and shows what is refused when bounded storage is
full and what happens when the focused widget disappears. D-6 to D-14,
D-36 and D-56 frame it; `roadmap/inputs/2026-12-21-literature-design-input.md`
is its design input, and each item reads the sections it names there
and decides what it takes in its own decision.

### R3.10 — Frame step, bounded state store and output lists

Status: complete
Depends on: R2.10, R2.20

Specify in `SPEC.md` and implement the frame's lifecycle. The caller
supplies a bounded frame arena and a bounded persistent state store
keyed by id, with rules for admission, refusal when it is full,
retirement, and the parent and order of each focusable widget kept for
focus repair. A frame takes the input events and the frame's time, and
gives bounded output lists: the drawing commands, the requests (a
`wake_at` time, the input method's, focus) and a bounded accessibility
snapshot that survives the reset of the frame arena. The input's
sections "Bounded interaction state", "Time is an input, a wake request
an output" and "Accessibility within a budget" bear on it.
Exit evidence: `SPEC.md` rules and the tests that pin the lifecycle,
refusal when storage is exhausted, retirement and the snapshot's
survival, passing under `scripts/refine test`.

Done: module `frame`: a session over caller storage, a store keyed by
id that admits, refuses when full without evicting and retires after
`linger` absent frames, keeping each focusable widget's parent and
position; a frame arena of widgets and drawing commands; requests for a
wake time, composition and focus; a report of every refusal; and a
double-buffered accessibility snapshot. `SPEC.md` [0100] to [0230],
D-96 to D-99, D-13 now pinned; `frame/frame_test.ldn`, fifteen cases.
SR-94 holds change notifications, announcements and stale actions;
SR-95 a compiler diagnostic.

### R3.20 — Focus, keyboard and panel-encoder routing

Status: complete
Depends on: R3.10

Specify in `SPEC.md` and implement focus in two tiers, a `focused_id`
and in each composite an `active_child_id`; deterministic repair when
the focused widget disappears or becomes disabled; input gated by a
modal; and abstract navigation actions that serve both a desktop's
`Tab` and arrows and a panel's three to five keys or rotary encoder. The
input's sections "Focus and keys", "The panel's key model" and "Bounded
interaction state" bear on it.
Exit evidence: `SPEC.md` rules and headless tests that pin focus
traversal, a composite's roving focus and active descendant, repair on
disappearance and on disabling, modal gating and navigation by a panel's
encoder, passing under `scripts/refine test`.

Done: module `frame`, new file `focus.ldn`: widgets declared as a stop,
a composite, an item or none, enabled or not; a focused widget and each
composite's active child; caller key bindings on press or release and
an encoder's `turn` event, taken over the last frame's widgets when a
frame starts, unused actions delivered as deeds; repair to the last
frame's next sibling, else previous, else an ancestor, else the first
stop, for focus and active children; a modal that confines focus, gates
`reachable` and gives focus back. Review fixed stale modal returns, a
former composite's active child, Tab entering a sole stop, early
rebinding, items under stops and unordered neighbours. `SPEC.md` [0300]
to [0370]; D-106 to D-109.
`frame/focus_test.ldn`, fourteen cases.

### R3.30 — Layout, text-measure boundary and theme tokens

Status: complete
Depends on: R3.10

Specify in `SPEC.md` and implement bounded layout: alignment to the
logical start and end, a hook for mirroring in right-to-left text,
reflow, and clipping with an explicit overflow status. Add the
interface through which the caller measures text (D-8), stubbed in
headless tests, and the two sets of theme tokens: the `panel`'s, whose
1-bit state table gives each state a channel of its own, and the
`host`'s, neutral grey, accent and highlight after System 7, Mac OS 8
and BeOS. The input's sections "Sizes are tokens, not numbers", "The
panel's 1-bit state table", "Layout and appearance", "Theme and chrome"
and "Overflow and truncation" bear on it.
Exit evidence: `SPEC.md` rules and headless tests that pin layout,
overflow reporting, the stubbed text measure, the `host` tokens'
contrast and the distinctness of each state on one bit, passing under
`scripts/refine test`.

Done: modules `layout` (logical alignment, mirroring for right-to-left,
reflow, per-item clipping and an overflow report over caller storage),
`measure` (the caller's text measure, elision at the platform's
boundaries) and `theme` (colour and size tokens, the `host` palette at
WCAG AA, the `panel`'s one-channel-per-state table and drawing); twelve
states in `frame`. `SPEC.md` [0400] to [0540], D-116 to D-120; six,
three and five cases in `layout_test`, `measure_test`, `theme_test`.

### R3.40 — First widgets: label, button, checkbox and single-line text field

Status: complete
Depends on: R3.20, R3.30

Specify in `SPEC.md` and implement the first four widgets, each with a
role, a name, its state and its bounding box; operation by keyboard, by
pointer and by a panel's keys; for the text field, the input method's
requests for preedit, the caret's rectangle, commit and cancel; and
drawing commands under both the `panel` and the `host` theme. The
input's sections "Input methods and bidirectional text", "Widget
candidates, not rules" and "A first acceptance example" bear on it.
Exit evidence: `SPEC.md` rules, the widgets' tests, and a headless
acceptance test that runs a small form (a label, a single-line text
field, a checkbox and a button) in a 128 by 64 panel viewport and a
desktop host viewport, checking the drawing commands, the accessibility
snapshots, operation by keys alone, preedit, commit and cancel, the
focused widget's disappearance and a full state store, passing under
`scripts/refine test`.

Done: module `widget`: a label, a button, a check box and a text field
over the application's values, drawn under `panel` and `host`, with
role, name, states and box in the snapshot; keys, a panel's keys, a
click armed across frames. The field edits caller storage by
the measure's clusters and shows, commits and cancels a composition,
keys waiting while it is open. `frame` gains text runs, node values
and deeds with their event. `SPEC.md` [0240], [0250], [0600] to
[0730]; D-126 to D-130; `widget_test.ldn` thirteen cases,
`form_test.ldn` three. Reviews fixed text sent after focus moved,
refused nodes' values, split composition state, keys the input method
held, carets in clusters, raw text commands, line breaks, refusal
counts, stale presses, panel evidence, tiny boxes. SR-124 to SR-126.

### R3 gate

Claimed when all four items are complete: `dev701/gui` then has a
tested, platform-independent headless core and a first form, ready for
the platform layers of R4.

Claimed: 2026-12-21

## R4 — Rendering and the first live hosts

Turn the frame's drawing list (D-14) into pixels and put the first form
in front of a person. A contract for the list that any backend can
replay comes first, then two software renderers over caller storage,
then a live host on macOS (D-56) and one in the browser (D-36), each
running R3.40's form with the platform's text, accessibility and input
methods. Released Landin lacks a window provider, a graphics module,
framework linking and wasm32 imports; the items that need them wait
for a Landin release that has them (Q-132, Q-133), and the headless
items go on meanwhile.

### R4.10 — A backend-agnostic drawing contract, clipping, damage and strips

Status: complete
Depends on: R3.40
Review: required

Specify in `SPEC.md` and implement the drawing list as a contract that a
CPU rasterizer, a graphics processor and a vector capture (an SVG or PDF
screenshot) can each replay without losing what the frame meant. Text
stays a semantic run, its bytes, face, direction and box, never glyphs
or pixels, so a vector capture keeps selectable text and each platform
shapes it (D-8). Add strokes, lines and outlines with a width, and clips
that nest within a bound and are refused past it. Coordinates are
logical, with one scale per frame, whole or fractional (D-10), applied
by the backend, and rounding to device pixels is the backend's, by a
stated rule. Over the contract, implement clipping of each command to
its clip and the viewport; damage, the bounded set of rectangles where
two frames' lists differ, matched by widget id (D-7), the whole viewport
when the set does not fit; and strip slicing, the commands that touch a
band of rows, in order. The design input's "Layout and appearance" and
"Overflow and truncation" bear on it.
Exit evidence: `SPEC.md` rules and headless tests, passing under
`scripts/refine test`, that pin a list replayed at scales 1, 1.5 and 2
with its text still runs, nested clips and their refusal, damage between
two frames of R3.40's form (a focus move, a typed letter, an unchanged
frame giving none, an overflowing set giving the viewport), and the
strips of a 128 by 64 frame whose commands joined are the frame's.

Done: module `display`: a picture (commands, lettering, viewport, one
rational scale) replayed to a caller's painter in pixels by edges, a
half up; clipping to clip and viewport; strips by device rows; damage
matched per widget, command by command, in caller storage or the whole
viewport; copies. `frame` gives each command its clip, nested eight
deep and refused past it, outlines and lines with a width, and runs
with a direction. `SPEC.md` [0800] to [0860]; D-146 to D-149;
`display_test.ldn` six cases, `picture_test.ldn` three,
`test_clips_nest_within_their_bound`.

### R4.20 — Software renderers: a one-bit panel in strips and RGBA over caller storage

Status: blocked
Blocked because: it waits for a Landin release with the graphics module and the one-bit strips of the small-display item, as Q-133's answer chose.
Depends on: R4.10

Implement two renderers of R4.10's contract into storage the caller
gives: one bit per pixel for the `panel`, in strips of caller-chosen
height, drawing only the strips that R4.10's damage touches; and 32-bit
RGBA for the `host`, at whole and fractional scales with coverage on
the edges of strokes. Each has Landin's graphics module draw fills,
strokes and clips, the panel's through its one-bit strips (Q-133), and
hands every text run, with its clip and the scale, to a painter the
caller supplies: on a host the platform's text system draws into the
same storage (D-8), on the panel a precomputed glyph set, and in the
tests a stub that marks the run's box. What does not fit the storage
is refused, as everywhere. The design input's "The panel's 1-bit state
table" and "A note for Landin's glyph sets" bear on it.
Exit evidence: headless tests under `scripts/refine test` that render
R3.40's form under both themes and compare captures with references in
the tree; a 128 by 64 frame rendered whole in 1,024 bytes and again in
strips, equal pixel for pixel; a frame after a focus move redrawing only
the strips its damage touches and equal to a full render; the RGBA
renderer at scales 1 and 2 against references, with pixels outside a
clip untouched; and storage one byte short refused.

### R4.30 — A live macOS host over AppKit, CoreText and VoiceOver

Status: blocked
Blocked because: it waits for a Landin release with the window provider and framework linking, as Q-132's answer chose (D-12, Q-53).
Depends on: R4.20

Run R3.40's form in a window on macOS, in Landin alone (D-56), with
AppKit owning the loop (D-13) and the library stepping a frame in the
methods AppKit calls. R4.20's RGBA renderer draws the list into the
window's image at the screen's scale, and CoreText is its text painter
and the caller's measure, which places carets and moves them in text of
both directions (SR-124). The accessibility snapshot becomes
NSAccessibility elements with roles, names, values and states, kept in
step by the changes between snapshots, with announcements (SR-94); keys
reach the core's focus and navigation (D-11); NSTextInputClient carries
composition to the field and the caret's rectangle back. The design
input's "Accessibility within a budget" and "Input methods and
bidirectional text" bear on it.
Exit evidence: the host's package and its build under the library, on
the maintainer's Mac, naming no file of C or Objective-C (D-56's pin); a
check run there, on an unlocked session, that drives the form by keys
alone, reads its roles, names and states from another process through
`AXUIElement` and with VoiceOver, composes Japanese and a dead key in the
field, and places the caret in mixed-direction text, each step recorded
in an input under `roadmap/inputs/`.

### R4.40 — A live browser host on a wasm32 canvas with a parallel tree

Status: blocked
Blocked because: it waits for a Landin release with wasm32 imports and exports, as Q-132's answer chose (D-12, Q-32).
Depends on: R4.10

Run R3.40's form in the browser as D-36 says: the core compiled for
wasm32 on the page's thread, the frame's list replayed on a canvas
hidden from accessibility, text runs drawn by the browser's text at the
direction it resolves, a parallel tree of elements over each widget's
box carrying role, name and state and taking pointer and keys, and a
real `input` over the focused field, from whose layout the caret and hit
testing come (SR-124 as the browser has it). Focus moves by the core,
and the host focuses the element of the node the core names. The size of
what is loaded is measured and stated. The design input's "Accessibility
within a budget" and "Input methods and bidirectional text" bear on it.
Exit evidence: the host under the library with the commands that build
and serve it; a check in headless Chromium that reads the parallel
tree's roles and names and the canvas's commands from one frame (D-36's
pin), drives the form by keys alone and composes in the field; and the
form read by one real screen reader and composed in by one real input
method, each step recorded in an input under `roadmap/inputs/` (SR-34).

### R4 gate

Claimed when all four items are complete: one drawing list then reaches
pixels on a panel and a host and stands in front of a person in a macOS
window and a browser, read by each platform's accessibility.
