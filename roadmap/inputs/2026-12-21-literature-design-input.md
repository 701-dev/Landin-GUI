# What the literature offers Landin GUI

Read 2026-12-21 from the 14 documents in `docs/literature/`, distilled
from a first draft and two independent critiques of it. This is a
design input and binds nothing: `handoff.md` says interface guidelines
"are read for good ideas and bind nothing", and the same holds here for
the standards. An item that takes a rule from this page decides it in
its own decision, with the alternative and what pins it. Because
`docs/literature/` is ignored by Git, this page is written to stand
without it: every rule is stated here in full, and a reader without the
sources can act on it.

## The sources

| Source | Kind | Clauses cited here |
|---|---|---|
| ISO 9241-11:2018, usability: definitions and concepts | standard | unverified |
| ISO 9241-110:2020, interaction principles | standard | unverified |
| ISO 9241-112:2017, principles for the presentation of information | standard | unverified |
| ISO 9241-125:2017, visual presentation of information | standard | unverified |
| ISO 9241-143:2012, forms | standard | unverified |
| ISO 9241-161:2025, guidance on visual user-interface elements | standard | unverified |
| ISO 9241-171:2025, guidance on software accessibility | standard | unverified |
| ISO 9241-210:2019, human-centred design for interactive systems | standard | unverified |
| WAI-ARIA Authoring Practices Guide (a checkout of its sources) | W3C guidance, informative | verified |
| WCAG 2.2, W3C Recommendation | W3C, normative for web content | verified |
| WCAG2ICT 2.2, W3C Group Note of 11 December 2025 | W3C, informative | verified |
| Apple, Macintosh Human Interface Guidelines, 1992 (System 7) | classic guideline | unverified |
| Apple, Mac OS 8 Human Interface Guidelines, 1997 (Platinum) | classic guideline | unverified |
| Haiku Human Interface Guidelines, dated 9-1-2006 | classic guideline | verified date |

The Haiku guidelines are Haiku's of 2006, written for an operating
system that reimplements BeOS; they are not BeOS R5's own documents,
which none of the 14 is. Where this page says "BeOS" of a look, it means
what the Haiku text and the screenshots it describes show.

**Verified** means the wording was read against the local file on
2026-12-21: WCAG 2.2 success criteria 1.4.3, 1.4.4, 1.4.10, 1.4.11, 2.3.1, 2.4.11,
2.4.12, 2.4.13, 2.5.2, 2.5.7 and 2.5.8; WCAG2ICT's statement that it is
informative; the APG's button, checkbox, radio group, tooltip and
alert dialog patterns and its keyboard-interface practice on disabled
controls. **Unverified** means a clause number was carried from the
first draft and not re-read: the ISO and Apple documents are PDFs this
host could not extract. Treat each such number as a pointer to check
before a decision cites it.

## How each rule is classified

Every rule below carries two labels.

**Owner**, who would carry it out:

- `core`: the library's own logic, the same on every target (ids,
  state, focus, layout, the frame's output).
- `theme`: a value or drawing the theme's tokens decide (D-10).
- `platform bridge`: the part that talks to a platform's text,
  accessibility, input-method or window services (D-8, D-9, D-12).
- `application guidance`: what the application decides; the library
  offers a mechanism at most. Gathered in its own section and
  non-binding twice over.
- `open engineering question`: a gap the sources expose and do not
  settle, to be decided by a later item.

**Profile**, where it applies:

- `panel`: a 1-bit display as small as 128 by 64, a microcontroller,
  three to five keys or a rotary encoder, no pointer, no platform text,
  accessibility or input method.
- `host`: a desktop or a browser, with a pointer, a keyboard and the
  platform's text, accessibility and input-method services.
- `both`.

## Sizes are tokens, not numbers

The sources give sizes in CSS pixels, device pixels or points for
screens of about 72 to 160 pixels per inch. None of them fits a 128 by
64 panel, where a 2 pixel ring is a sixth of a 12 pixel row. So no size
below is a constant of the library. Each is a named token whose value
the theme sets per profile; the table gives the source's value as the
`host` default and says what it was in the source.

| Token | `host` default and source | `panel` |
|---|---|---|
| `target.min` | 24 by 24 CSS pixels, WCAG 2.2 SC 2.5.8 (AA), with its exceptions | not applicable: no pointer |
| `focus.indicator` | an area at least that of a 2 CSS pixel perimeter of the unfocused component, changing by 3:1 or more between focused and unfocused, SC 2.4.13 (AAA) | one pixel rule or inversion, by the state table below |
| `default.ring` | about 3 pixels, outset, System 7 and Mac OS 8 (unverified) | one pixel, outset, or none if the panel has no default action |
| `spacing.group` and `spacing.label` | derived from the measured line height | derived from the glyph set's cell |
| `scrollbar.thumb.min` | the theme's minimum draggable length | not drawn as a draggable part |
| `reflow.width` | 320 CSS pixels for vertical scrolling, SC 1.4.10 (AA) | the panel's own width |
| `text.scale.max` | 200 %, WCAG 2.2 SC 1.4.4 | the glyph sets the panel has |

What the WCAG criteria say, kept exact because the first draft blurred
it:

- SC 2.5.8 Target Size (Minimum), AA: a pointer target is at least 24
  by 24 CSS pixels, except, among others, when an undersized target's
  24 pixel circle, centred on its box, intersects no other target and no
  other undersized target's circle (the spacing exception).
- SC 2.4.11 Focus Not Obscured (Minimum), AA: the focused component is
  not *entirely* hidden by content the author made. SC 2.4.12
  (Enhanced), AAA: *no part* of it is hidden.
- SC 2.4.13 Focus Appearance, AAA: a requirement on the indicator's
  *area* (at least that of a 2 CSS pixel thick perimeter) and its
  contrast change, not on a stroke 2 pixels thick.
- SC 1.4.11 Non-text Contrast, AA: 3:1 for what identifies a component
  and its states, except inactive components.
- SC 2.3.1, A: nothing flashes more than three times in any one second,
  or it stays under the flash thresholds.
- WCAG2ICT applies these to non-web software as informative guidance;
  it sets no requirement. What binds non-web software in the EU is
  EN 301 549, chapter 11, which is not among the 14.

These metrics belong to the `host` profile. A panel follows their
intent (focus is always visible, never hidden, never told by one
channel the theme cannot show) through the state table, not their
numbers.

## The panel's 1-bit state table

On one bit there is no lightness order to preserve, so the first
draft's "preserve relative lightness" is dropped for the `panel`
profile. What is preserved is the distinction between states, each by
one visual channel of its own. Owner `theme`, profile `panel`; the
mechanism that every state reaches the theme is `core`.

| State | Channel on the panel | Not used for it |
|---|---|---|
| focused | a one pixel rule around the widget, outset, or a marker glyph beside it in a list | inversion |
| selected (list row, tab) | inversion of the row | the focus rule |
| pressed | the widget's frame drawn inset by one pixel, for as long as the activating key is held | inversion |
| checked, unchecked, mixed | the glyph inside the box: a mark, empty, a dash | inversion, the frame |
| disabled | the label drawn in a sparse pattern on glyphs of 7 pixels or more, or a struck or bracketed label on smaller glyphs | a 50 % stipple on a 5 by 7 glyph, which makes it illegible |
| expanded, collapsed | a disclosure glyph | inversion |
| invalid | a marker glyph and the description text | the frame alone |
| read-only | no field frame; text stays focusable | the disabled pattern |
| default action | the default ring | inversion |
| hovered | none: there is no pointer | anything |

Rules that come with it:

- Inversion means one thing, selection. Focused, selected and pressed
  never all invert at once, or a focused selected row could not be told
  from an unfocused one.
- Every combination that can occur is drawn and checked in a test, at
  least focused with selected, focused with disabled in a composite,
  selected with disabled, and focused with invalid. Each frame is a
  drawing list (D-14), so these tests need no display.
- On a `host` profile the same states may use colour too, but never
  colour alone (ISO 9241-125 and -171, unverified clauses), and a
  monochrome or high-contrast theme still tells each pair apart.

## Layout and appearance

- Geometry does not move with a transient state. Focus, press, hover and
  the default ring are drawn outset or inside the widget's box and
  never change its size or its neighbours' places. Owner `core` and
  `theme`, profile `both`. Mac OS 8's "appearance may change, but layout
  does not" (unverified page) is the source.
- Geometry may change when what it is measured from changes: font
  metrics, the text scale, the glyph set, the window's size. Sizes come
  from measured metrics, not fixed pixels. Owner `core`, profile
  `both`.
- Spacing is measured between the outer borders of controls, leaving
  out the outset rings. Owner `theme`, profile `both`.
- A label sits nearer its own field than any other (ISO 9241-143 and
  -112, unverified). Owner `core` for the layout helpers, profile
  `both`.
- Text aligns to the start of the line, not the left, and numbers in
  columns to the end or the decimal point, with tabular digits where the
  font has them. Owner `core`, profile `both`.

## Theme and chrome

- Chrome is neutral, content sits on a surface token, and two tokens,
  `accent` and `highlight`, carry the user's or theme's colour. The
  surface is a semantic token, never a fixed white, so a dark or
  high-contrast preference can change it. Owner `theme`, profile `host`.
- Contrast on `host`: body text 4.5:1, large text 3:1 (WCAG 2.2 SC
  1.4.3), the parts that identify a component and its states 3:1 (SC
  1.4.11). These are AA, the baseline; AAA's 7:1 is a theme's option,
  not a requirement. Owner `theme`, profile `host`.
- The look of an active window (a dark frame, System 7's stripes in the
  title bar, a BeOS-style tab) and its flattening when inactive apply
  only where the library draws the frame. Where the host draws its own
  frame (D-10, D-12), the library draws only the inactive state of its
  content: selection demoted, focus ring hidden until reactivation.
  Owner `theme`, profile `host`, and `panel` if a panel ever has
  windows.
- At most one default button in a dialog, marked by `default.ring`.
  Owner `core` for the one-default rule, `theme` for the ring, profile
  `both`.
- Scroll bars: hiding the bar when the content fits saves pixels on a
  panel but changes the content's width, and in an immediate-mode tree
  it can take a frame to learn that it fits. System 7 kept an empty track
  instead. This is a widget candidate with the trade-off stated, not a
  rule. Owner `open engineering question`, profile `both`.
- The host's preferences for contrast, dark appearance and reduced
  motion reach the theme. Caret blink and animations can be turned off;
  nothing flashes more than three times a second (SC 2.3.1); text never
  blinks. Owner `platform bridge` for reading the preferences, `theme`
  for using them, profile `host`.

## Overflow and truncation

- What is cut off never looks complete: a scroll bar, a `page x/y`
  indicator, a trailing ellipsis or a row cut at the edge shows there is
  more (ISO 9241-112 and -125, unverified). Owner `core`, profile
  `both`.
- Visual elision is not refusal. Text elided to fit a box is still whole
  in the widget's value and in the accessibility name. Input that does
  not fit the caller's storage is refused whole and visibly, never
  truncated in silence (the browser comparison of the same date refused
  a whole edit past 256 bytes). Owner `core`, profile `both`.
- Selection is kept apart from the selection cursor: the focused row
  carries the focus channel and the selected rows the selection channel,
  as the state table says. Owner `core` and `theme`, profile `both`.

## Focus and keys

- Two levels of focus: one focused widget, and inside a composite one
  active child. The composite takes one Tab stop; arrows move inside it
  (APG keyboard-interface practice, verified). Owner `core`, profile
  `both`.
- Four things are kept apart, which resolves the first draft's conflict
  between "focus never stays on a disabled widget" and "disabled items
  stay discoverable": keyboard focus, the active child of a composite,
  selection, and whether the item can be activated. A standalone
  disabled control is skipped in the Tab order. A disabled item in a
  menu, list, tab set or tree can be the active child, so it can be
  found and read, and cannot be activated (APG, verified: "disabled
  items are focusable when navigating through a menu with the arrow
  keys"). Owner `core`, profile `both`.
- Caret and selection cursor survive a loss of focus and come back when
  the window is reactivated. Owner `core`, profile `both`; where they
  are kept is the lifecycle section's.
- Enter is decided per platform and per widget. The APG's button
  activates on Space and on Enter (verified); on classic Mac OS, Return
  fires the dialog's default button wherever focus is. A text field may
  take Enter for itself. The library offers both and the platform
  profile chooses. Owner `platform bridge` and `core`, profile `host`.
- Checkbox: Space changes it (APG, verified; the pattern names no other
  key). It may apply its effect at once, as in Haiku's settings windows;
  whether a change applies at once or on confirmation is the
  application's.
- Radio group: arrows move focus and check, wrapping at the ends; Tab
  enters on the checked button or else the first (APG, verified). A
  group nested in a toolbar moves focus without checking. Owner
  `core`, profile `both`.
- A button activates on the key's or the pointer's release and is
  cancelled if the pointer leaves first (WCAG 2.2 SC 2.5.2, verified).
  On a panel, release of the activate key. Owner `core`, profile `both`.
- Every drag (a scroll thumb, a slider, a splitter) has a way without
  dragging, by keys and by single pointer actions (SC 2.5.7, verified).
  Owner `core`, profile `both`.
- A tooltip never takes focus, appears on focus as well as on hover and
  closes on Escape (APG, verified). Owner `core`, profile `host`.
- A modal dialog keeps Tab inside it and closes on Escape; focus goes
  back to what opened it. An alert dialog's first focus may be its least
  destructive action (APG, verified: "it may be advisable"). Owner
  `core` for the mechanism, profile `both`.
- A read-only field looks not editable and stays focusable, so its text
  can be copied and read. Owner `core` and `theme`, profile `both`.

## The panel's key model

Owner `open engineering question`, profile `panel`. Tab and arrows are
a desktop's keys. A panel has three to five keys, or a rotary encoder
with a press. The library defines abstract navigation actions and lets
the application map its keys to them:

| Action | Five keys | Three keys | Encoder |
|---|---|---|---|
| next, previous | down, up | down, up | turn |
| activate | centre | centre | press |
| enter a composite | right, or activate on it | activate on it | press on it |
| leave a composite, back | left, or a back key | long press of centre | long press |

In a composite such as a list or a stepper, next and previous move the
active child or change the value; leaving returns to the composite as
one stop. Every widget states what each action does to it, so D-11's
"everything without a pointer" holds with three keys, not only with a
keyboard. LVGL's groups and encoder mode are the prior art to read
before deciding (see the last section).

## Bounded interaction state

Owner `open engineering question`, profile `both`. The tree is rebuilt
every frame (D-6) and storage is the caller's and bounded. The state
that outlives a frame (focus, the active child, carets, a captured
pointer or key, open menus, scroll offsets) is kept by id in that
storage, and its whole life needs rules the sources do not give:

- **Admission.** A widget's state is created the first frame it needs
  it, in the caller's storage.
- **Exhaustion.** When that storage is full, the new state is refused,
  and the widget works without it in a stated way (no caret memory, no
  scroll offset kept) rather than evicting another widget's state in
  silence. The same is said for each bounded buffer in turn: the drawing
  list, the semantic (accessibility) nodes, the input events of a frame,
  the composition text, and the kept state. Each says what is refused,
  and the frame reports it.
- **Retirement.** State whose id did not appear in a frame is released,
  or after a stated number of frames, so a widget that flickers out for
  a frame keeps its caret.
- **Duplicate ids.** Two widgets with one id in a frame are detected
  and reported, not merged.
- **Capture.** A press captured by a widget that disappears is
  cancelled, never delivered to whatever takes its place.
- **Focus repair.** When the focused widget disappears, focus goes to a
  defined neighbour: the next sibling in the previous frame's order,
  else the previous, else the parent. Ids are one-way hashes (SPEC
  [0030]), so the parent and the order cannot be computed from the id;
  the library records each focusable widget's parent and position in
  the previous frame for this.
- **Stale accessibility actions.** An action an assistive technology
  sent for an id that no longer exists is dropped and reported.

## Time is an input, a wake request an output

Owner `core`, profile `both`. The library owns no loop (D-13), yet caret
blink, tooltip delay, key repeat, long press on a panel and double
click all need time. So the frame takes the current time as an input,
and its output carries, beside the drawing list, the earliest time at
which the frame would look different without new input (a wake
request). The application or platform sleeps until then or until input
comes. A frame that needs no time asks for no wake, so an idle panel
sleeps. Tests drive time like any other input.

## Input methods and bidirectional text

Owner `platform bridge`, profile `host`; the `panel` has neither. Text
is the platform's where it has a text system (D-8), so the library
draws neither the composition nor a bidirectional caret itself. It
needs, and the bridge must carry:

- the preedit (composition) text and its cursor, shown in the field but
  not yet in its value;
- a caret rectangle the library reports, so the platform can place its
  candidate window;
- commit and cancel, of which only commit changes the value, and which
  is refused whole if the value would not fit;
- precedence: while a composition is open, Enter and Escape belong to
  the input method, not to the field's default button or the dialog's
  cancel;
- start and end alignment, a layout mirrored for right-to-left with
  directional icons mirrored too, and a caret moved and placed by the
  platform over grapheme clusters, which the browser comparison of the
  same date showed is necessary inside a right-to-left run.

## Accessibility within a budget

Owner `open engineering question`, profile `host`. Each widget gives a
role, a short name (not its id and without its role's word; a checkbox
or radio button's name includes its group's label), a description, a
value, its box, its states, a language, and its relations (labelled
by, described by, controls) (ISO 9241-171, unverified clauses). Three
streams are distinct:

- **Snapshots**, the tree as it is, which a platform may query at any
  time, including between frames. The frame's own memory is reset each
  frame, so what answers such a query lives in caller storage beyond
  that reset, or the bridge copies it out.
- **Change notifications** (focus, selection, value, state, structure),
  found by comparing two snapshots. The comparison keeps the previous
  snapshot, which is bounded caller storage; when it does not fit, the
  bridge reports the whole tree as changed rather than missing a change.
- **Announcements** the application makes on purpose, a live region's
  equivalent, kept apart from changes.

Each stream has its bound and its refusal stated. Assistive technology
may also set focus and selection, which comes back as input to the next
frame.

## Application guidance

Non-binding. These are the application's to decide; the library offers
the named mechanism and no workflow.

- Buttons name their action with a verb rather than Yes and No; an
  ellipsis marks a command that asks for more input. Mechanism: the
  button's label.
- Past five or six choices, a list or a drop-down serves better than
  radio buttons.
- A group box around one control, nested group boxes, nested tabs, and
  confirm or cancel buttons inside a tab are avoided.
- A context menu holds nothing that is not reachable elsewhere.
- Long work shows a progress indicator with a label and keeps the
  interface responsive, rather than a busy cursor. Mechanism: a
  progress widget and the wake request.
- Validation: when to check a field, marking every invalid field on
  submit, focusing the first, and stepping between them. Mechanism: the
  `invalid` state, a description, and a focus request.
- A destructive action is not the default, and undo is offered where it
  can be. Mechanism: the default ring is the application's to place.
- Whether a dialog is modal is the application's; trapping Tab inside
  one is the library's mechanism above.

## Widget candidates, not rules

For a later item to weigh, each with the profile where it helps:

- a stepper or an entry field rather than a slider, and an accordion or
  a drop-down rather than many rows of tabs, on `panel` (ISO 9241-161,
  unverified);
- one view at a time or tiled panes on a panel, overlapping windows on
  a host (ISO 9241-110 and -161, unverified);
- column headers that stay while a table scrolls, `both`;
- an initial checked radio button where the choice has a safe default,
  `both`.

## A note for Landin's glyph sets

Glyphs that are easily confused (`O` and `0`, `I` and `l`, `B` and `8`,
`S` and `5`) are told apart in the prepared glyph sets (ISO 9241-125,
unverified). This is the glyph sets' concern, Landin's, not a rule of
this library.

## Left out, and why

- The organisation of design work, staffing, procurement and surveys
  (ISO 9241-11, -210, -110's governance clauses): not a library's.
- The operating system's own accessibility shortcuts and filters (five
  presses of Shift, holding Right Shift): the library never sees those
  keys.
- The rule against adjacent saturated red and blue, the caps of six
  colours and three sizes, and AAA's 7:1 as a baseline: too narrow or
  too strong for a library's default; a theme may adopt any of them.
- "Preserve relative lightness" on a panel: impossible on one bit;
  replaced by the state table.
- An unconditional "a checkbox never has an effect at once": contradicts
  instant-apply settings.
- Copy-writing rules, parity with paper forms, automatic advance
  between fixed-length fields.
- What only the web has (`tabindex`, `aria-owns`, landmarks) and what
  only classic Mac OS or Haiku has (the Appearance Manager, Finder,
  Tracker, replicants, the layout kit).
- Widgets that suit a small screen badly: avatar, carousel, map, token
  input, colour picker, grid date pickers.

## A first acceptance example

For whoever plans the first widgets: a button and a small editable form
run headless at both extremes, a 128 by 64 panel driven by three keys
and a host driven by keyboard, each checked through its drawing list
and its semantic nodes, including a full state store and the focused
field disappearing between frames.

## Future engineering references

Not among the 14 and not read for this page; named so a later item
knows where to look.

- EN 301 549, chapter 11 (software), and WCAG 2.2 SC 2.1.2, 2.5.3,
  3.2.1, 3.2.2 and 4.1.2.
- Platform accessibility: UI Automation, NSAccessibility, AT-SPI2, the
  Core Accessibility API Mappings, and AccessKit as a cross-platform
  example.
- Platform input methods: NSTextInputClient, the Text Services
  Framework, Wayland's text-input-v3, the browser's EditContext.
- Unicode: UAX #9 (the bidirectional algorithm) and UAX #29 (text
  segmentation).
- Immediate-mode prior art: Nuklear (bounded storage the caller gives),
  Dear ImGui (how interaction state fails), egui, microui, Clay.
- Small displays: LVGL's groups and encoder model, u8g2, Flipper Zero's
  interface.
- Primary sources for the look: BeOS R5's own documents, and Inside
  Macintosh's 1-bit drawings of controls.
