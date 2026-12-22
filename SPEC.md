# Specification

The normative statement of what the product does. Where this file and any
other document could be read differently, this one decides. It says what
holds, not how it came about: a rule that was a choice has its reasoning
in a decision under [docs/decisions/](docs/decisions.md), and every rule
names or is named by the test that pins it.

Paragraphs are numbered `[0010]`, `[0020]` and so on, in steps of ten so
that a rule can be inserted between two others. A number is a stable
citation anchor: it is never reused or renumbered, and the document is
arranged by subject, so the numbers need not ascend down the page. A
paragraph begins with its number, and `check.py` refuses a number defined
twice.

## Widget identity

[0010] A widget is identified by an id, a value of 64 bits. Two ids are
the same widget's when they are equal. Zero is the absent id, which means
no widget: `ident.absent` gives it, and `ident.root`, `ident.child` and
`ident.indexed` never do. Pinned by `test_nothing_is_absent` in
`ident/ident_test.ldn`, which also holds that a final state of zero
gives the id 1.

[0020] The id of the root of a tree is 0xcbf29ce484222325 in every
program. Pinned by `test_root_is_fixed`.

[0030] `ident.child(parent, key)` is the id of the child of `parent` that
the application names with the bytes `key`. It is computed by FNV-1a over
64 bits: a state starts at 0xcbf29ce484222325, and each input byte in
turn is combined into it by exclusive or and the state is then multiplied
by 0x100000001b3, keeping the low 64 bits. The input bytes are the eight
bytes of the parent's id, least significant first, then the byte 0x6b,
then the key's bytes in order. A final state of zero gives the id 1.
Pinned by `test_child_matches_reference`, whose expected values
`scripts/tests/ident_reference.py` computes apart from Landin.

[0040] `ident.indexed(parent, index)` is the id of the child of `parent`
at position `index`, for children that have a number and no name. It is
computed as [0030] says, over the eight bytes of the parent's id, least
significant first, then the byte 0x69, then the eight bytes of the index,
least significant first. Pinned by `test_indexed_matches_reference`.

[0050] So equal parents with equal keys, or with equal indexes, give
equal ids, in every frame, on every host and on every target (D-7). A
key is compared byte by byte, with no folding of case or of Unicode
forms, and an index is not the same child as its digits written as a
key. Pinned by `test_same_inputs_same_id` and
`test_different_inputs_differ`.

## The frame

[0100] The library owns no loop (D-13). A session, made by `frame.over`
over storage the caller supplies, runs one frame at a time:
`frame.start` opens a frame with the input events that came and the
frame's time, the application declares its widgets, their drawing
commands and their accessibility nodes and asks for what it needs, and
`frame.finish` closes the frame. Frames are numbered from 1; the session
holds the number of the last one started. Between `finish` and the next
`start` no frame is open, and every call that would add to a frame is
refused there: it adds nothing, and one that answers returns false. A
`start` while a frame is open finishes that frame first. Pinned by
`test_a_frame_without_a_loop` and `test_nothing_outside_a_frame` in
`frame/frame_test.ldn`, which drive a session with no loop at all.

[0110] Every list the session writes is storage the caller supplied,
bounded by its length, and nothing is grown, allocated or evicted behind
the caller's back (D-96). The storage is: the persistent store, a list of
records keyed by id; the frame arena, two lists that hold one frame, its
widgets and its drawing commands, and, once `frame.lettering` gives it,
a third for the bytes of its text runs ([0240]); two accessibility
snapshots, each a list of nodes and a list of bytes for their names and
values; and, once `frame.navigation` gives it, the list of delivered
actions ([0340]). The clips open ([0810]) are no list of the caller's:
the session holds at most eight of them itself. Each refusal is
counted in the frame's report, which `start` clears, and
`frame.clean` is true of a report with nothing refused and a time that
did not go back. Pinned by `test_a_full_store_refuses`,
`test_full_lists_refuse` and `test_time_and_wake`.

[0120] The frame arena is reset when a frame starts, and what it holds
is readable from then until the next frame starts: `frame.widgets` gives
the frame's widgets and `frame.commands` its drawing commands, each in
the order they were added. The events passed to `start` are the
caller's; the session keeps a view of them for the frame and copies
nothing, so they have no bound of the library's. Pinned by
`test_a_frame_without_a_loop`.

[0130] `frame.appear_as(which, parent, how, enabled)` declares a widget
in the frame, with how it takes focus and whether it is enabled
([0300]); `frame.appear(which, parent, focusable)` declares an enabled
stop, or an enabled widget that takes no focus. A declaration is refused, and counted, for the absent id (`absent_ids`), for
an id already declared in the frame (`duplicates`; the first stands and
the two are never merged) and when the frame's widget list is full
(`widgets_refused`). A focusable widget, one whose `how` is not
`reach_none`, that is placed takes the next
position among the frame's focusable widgets, counting from zero; a
widget that is not focusable has the position `frame.no_order`. Pinned by
`test_duplicate_and_absent_ids_are_refused` and `test_full_lists_refuse`.

[0140] A drawing command, added by `frame.draw`, names the widget that
drew it and the rectangle it is shown inside, its clip ([0810]), and is
a fill, an outline or a line in a theme colour given by its number
([0800]), or a run of text, which only `frame.write` adds ([0240]);
`draw` refuses and counts a run of text, and an outline or a line whose
width is not positive. A command that does not fit in the list is
refused and counted (`commands_refused`), and the commands before it
stand. Pinned by `test_full_lists_refuse` and
`test_clips_nest_within_their_bound`.

[0240] A run of text, added by `frame.write`, is a command that names
the widget, the box of its pen (its top left the pen's start, as wide as
the run's advance and as high as its face's line), the rectangle it is
shown inside, cut by the clips open ([0810]), its colour token, its face
([0460]), the base direction the platform lays it out in, right to left
or not, and where its bytes are in the frame's lettering, which `frame.letters` gives (D-127). The
bytes are copied into the list `frame.lettering` gives, which takes
effect when the next frame starts, as bindings do ([0310]), and is reset
with the frame arena; until then every run is refused. A run that does
not fit in what is left of the lettering is refused whole and counted
as a command refused. The platform's text system or the panel's glyph
set draws it (D-8). Pinned by `test_text_runs_and_values` in
`frame/frame_test.ldn`.

## The drawing list

[0800] A frame's drawing commands are a list a backend replays in
order, each command over the ones before it: a CPU rasterizer, a
graphics processor or a vector capture, such as an SVG or PDF
screenshot, each from the same list (D-14). Coordinates are logical
units, from the top left, x to the right and y down. Each command stands
alone: it names its widget, its clip and what it draws. A `fill` paints
its area. An `outline` strokes its `width` along the inside of its
area's edges, and never reaches outside the area. A `line` moves a square
pen `width` on a side, its top left corner from its `start` to its
`stop`, so a line of width 1 from (0, 5) to (10, 5) covers the
rectangle (0, 5, 11, 1). A `text` is a run of bytes ([0240]). Widths are
whole logical units (D-148). Pinned by
`test_commands_are_clipped_to_their_clip_and_the_viewport` in
`display/display_test.ldn`.

[0810] Clips (D-146). `frame.clip(s, area)` opens a clip and
`frame.unclip(s)` closes the one opened last; a command's clip is the
rectangle it was given, cut by every clip open when it is added, and
`frame.clipped` gives that cut for any rectangle. `frame.everywhere` is
no clip at all, no rectangle but its absence: `frame.meet` and
`frame.unbounded` know it, so a command given it with no clip open is
cut by the viewport alone, wherever in the coordinates it lies. Clips nest `frame.clip_depth` deep, eight; one opened past
that is refused, false, and counted in `clips_refused`, a refusal
([0110]), and every command added while it is open is refused and
counted in `commands_refused`, so that nothing is drawn where its clip
could not be kept. `unclip` closes a refused clip as it closes any; with
none open it is refused and counted in `clips_refused`. The clips open
when a frame finishes end with it, and each frame starts with none.
Pinned by `test_clips_nest_within_their_bound` in `frame/frame_test.ldn`.

[0820] Text stays a run (D-8). The list holds a run's bytes, its face,
its direction and its pen's box, never glyphs or pixels, so a vector
capture keeps selectable text and each platform shapes the run at the
frame's scale. A run may mark any pixel of its clip, since glyphs reach
past the pen's box, and none outside it. Pinned by
`test_text_stays_runs_at_every_scale` in `widget/picture_test.ldn`,
which replays the first widgets' form ([0730]), in both directions, at the scales 1, 3/2 and
2 and finds each run given to the painter as a run, with its bytes, face
and direction.

[0830] Scale and rounding (D-147). `display.of(s, viewport, scale)` is
the frame's picture: its commands and lettering, the viewport in logical
units and one scale for the frame, a ratio of two positive numbers of 16
bits, whole or fractional (D-10). The backend applies the scale: the
logical coordinate c is the device coordinate floor(c × scale + ½), the
nearest pixel with a half rounding up; a rectangle is mapped by its
edges, so rectangles that meet in logical units meet in pixels with no
gap and no overlap; a point is mapped by its coordinates; and a stroke's
width rounds as a coordinate does and is never less than a pixel
(`display.edge`, `device`, `device_point` and `thickness`). Device
geometry is over 64 bits, `display.span` and `display.spot`, since a
scale takes a logical coordinate past what 32 bits name: the viewport
in pixels, `display.whole`, the windows and bands a backend draws and
the clips it is given are all spans, and nothing is cropped to 32 bits.
`display.narrow` holds a span's origin and size each to 32 bits, which
keeps exactly any rectangle cut by one of 32 bits. At a scale
with a term of zero every coordinate maps to zero, so the viewport and
every band have no pixels. At 3/2 the
rectangle (0, 0, 1, 1) is (0, 0, 2, 2) in pixels and (1, 0, 1, 1) is
(2, 0, 1, 2). `display.replay(p, window, painter)` gives each command, in
the list's order and in device pixels, to the functions of a
`display.painter` the caller supplies, a run with its bytes and the
scale; a scale with a term of zero is refused and nothing is painted.
Pinned by `test_coordinates_round_by_edges`, `test_geometry_at_the_limits` and
`test_text_stays_runs_at_every_scale`.

[0840] Clipping. What a command shows, `display.shown`, is its extent
cut by its clip and the viewport: a fill's or an outline's area, a
line's pen swept from its start to its stop (the box of its two points
widened by its width to the right and down), or a run's clip, the
viewport for a run with no clip; the cut is made over 64 bits and the
result, inside the viewport, is held to 32 by its origin and size. A backend
marks no pixel outside the device image of what the command shows, cut
by the window it draws, `display.marks`, which is the clip `replay`
gives the painter with each command; a command that marks nothing there
is not given. Pinned by
`test_commands_are_clipped_to_their_clip_and_the_viewport` and
`test_geometry_at_the_limits`.

[0850] Strips. `display.band(p, top, height)` is the band of device rows
from `top`, `height` high, across the viewport. `display.next(p, after,
window)` gives the first command at or after `after` that marks a pixel
in a window, so a display drawn a band at a time walks a strip's
commands in the list's order with no storage, and `replay` with the band
as its window draws the strip, each command clipped to it. A command is
in every strip its marks reach and in no other, so the strips joined
give every command the frame shows. Pinned by
`test_strips_of_a_panel_frame` in `widget/picture_test.ldn`, over the
form ([0730]) on a 128 by 64 panel in eight strips of eight rows.

[0860] Damage (D-149). `display.damage(before, after, out, partners)` is where two
pictures differ, in logical units inside the viewport, as at most
`lenof out` rectangles that neither meet nor touch. Each widget's
commands in `after` are matched in order with the same commands it drew
in `before`, the same in every field and a run's bytes compared rather
than where they lie in the lettering (D-7), each to the first such
command after the last one matched, into `partners`, the caller's
storage of a position for each command of `after`; what a command
matched in neither picture shows is damaged, and the time this takes
grows at most with the square of the longer list's length. Two equal
pictures give no damage when `partners` has room. When the matched commands stand in another order across
widgets, when the viewports or the scales differ, or when the
rectangles do not fit in `out` or the match in `partners`, the damage is
the whole viewport, `whole` is true and it is
`out[0]`, or no rectangle when `out` has no room. `display.copy` keeps a
picture in the caller's storage for the next frame to be compared with,
and is refused whole, with no commands, when it does not fit, as
`display.fits` says beforehand. Pinned by
`test_damage_between_frames_of_the_form` in `widget/picture_test.ldn`: a
focus move damages the field and its ring alone, a typed letter only the
inside of the field, an unchanged frame nothing, and two changes in room
for one rectangle the whole viewport; and by
`test_damage_is_matched_by_widget`, `test_runs_are_compared_by_their_bytes`
and `test_a_copy_outlives_the_frame_or_is_refused` in
`display/display_test.ldn`.

## The persistent store

[0150] The store holds at most one record per id. A record holds the
id, the parent and position the widget had in the last finished frame
that declared it, whether it was focusable then, that frame's number
(`placed`, zero until one has), the number of the last frame that
declared the widget or kept its record (`seen`), a composite's active
child ([0300]), what a modal gives focus back to and the last frame that
declared the widget a modal ([0370]), and four words of 64 bits that are
the widget's own, each zero or absent when the record is made. `frame.over` clears every record, and a
record whose id is absent is free. `frame.find` gives the slot of an
id's record. Pinned by `test_state_is_admitted_and_kept`.

[0160] Admission. `frame.keep(which)` gives the record of `which`, made
in a free slot the first time it is asked for, and marks it seen in this
frame; for the absent id it is refused and counted (`absent_ids`).
Declaring a focusable widget admits its record in the same way, so that
its parent and position are kept, and declaring any widget that has a
record marks it seen. When a frame finishes, the record of each widget
it declared takes that widget's parent, position and whether it was
focusable, and that frame's number, however late in the frame the
record was made. Until then a record keeps the last finished frame's,
so the neighbours a widget had in that frame are the records whose
`placed` is that frame's number, found while the next is built; a
record kept through `linger` from an earlier frame has an earlier
`placed`. A widget with no
record and no need of one has none. Pinned by
`test_state_is_admitted_and_kept`,
`test_focusable_widgets_keep_parent_and_order`,
`test_positions_stand_until_the_frame_finishes`,
`test_a_returning_sibling_is_told_apart` and
`test_a_record_made_late_takes_the_declared_parent`.

[0170] Refusal. When no slot is free, the record is refused and counted
(`state_refused`), `keep` says it kept nothing, and the widget works
without kept state; a focusable widget is still declared and takes its
position, but nothing is kept of where it stood. No other record is
released or overwritten to make room. Pinned by
`test_a_full_store_refuses`.

[0180] Retirement. When a frame finishes, each record not seen for more
than the session's `linger` frames is released, its slot free from the
next frame on, and counted in `retired`, which is no refusal: with
`linger` 0 a record is released at the end of the first frame that does
not see it, and with `linger` 1 a widget that is out for one frame keeps
its record (D-98). A record admitted again after its release starts from
zero. Until it is released, the record of a widget that disappeared
still says its parent and position in the last frame that declared it.
Pinned by `test_retirement_after_linger`,
`test_retirement_with_no_linger` and
`test_focusable_widgets_keep_parent_and_order`.

## Time and requests

[0190] A frame's time is an instant, microseconds on the caller's
monotonic clock from an origin the caller chooses. A time earlier than
the last frame's is not taken: the frame keeps the last frame's time and
the report says `time_back` (D-99). Pinned by `test_time_and_wake`.

[0200] What a frame asks of the caller is its requests, reset when a
frame starts and readable until the next starts. `wake` is the earliest
instant any `frame.wake_at` of the frame named, at which the frame would
look different without new input; it is `frame.never`, no wake, when
nothing asked for time, so an idle program can sleep until input comes.
An instant at or before the frame's time asks for a frame at once.
Pinned by `test_time_and_wake`.

[0210] `compose` names the widget whose text the input method composes,
with its caret's rectangle and whether it holds an open composition
(`holding`, [0700]), and `focus` the widget asked to take focus,
which the session also honours as [0350] says; each is absent when
nothing asked. A request naming the absent id is
refused and counted (`absent_ids`). The first request of a kind in a
frame stands, and a later one is refused and counted
(`requests_refused`) (D-99). Pinned by `test_requests_first_stands`.

## The accessibility snapshot

[0220] `frame.describe` adds a node for a widget to the snapshot being
built: its id, its parent's id, its role, its states, its rectangle and
its name, whose bytes are copied into the snapshot's own text. A node
that does not fit is refused and counted (`nodes_refused`). A name that
does not fit in what is left of the text is left out whole, never cut
part way: the node is kept with an empty name, `name_cut` set, and
counted (`names_cut`). Pinned by `test_full_lists_refuse`.

[0250] `frame.value(which, text)` gives the node last added in the frame
its value, a text field's text, copied into the snapshot's text as a
name is and read back by `frame.value_of`; a node has an empty value
until given one. It is refused outside a frame, and refused and
counted in `names_cut` when the last node of the frame is not
`which`'s, as when `which`'s node was refused, so a value never lands
on another widget's node. A
value that does not fit is left out whole: the node keeps an empty
value, `value_cut` set, counted in `names_cut`. Pinned by
`test_text_runs_and_values`.

[0230] When a frame finishes, the snapshot it built becomes the shown
one, which `frame.shown` gives, and the shown one's storage is used to
build the next frame's (D-97). The shown snapshot is apart from the frame
arena and from the snapshot being built, so it holds the last finished
frame's nodes and names, whole, from that frame's `finish` until the
next frame's, while the next frame resets the arena and builds its own;
before the first frame finishes it is empty and its frame number is
zero. Pinned by `test_the_snapshot_survives_the_arena`.

## Focus

[0300] How a widget takes focus is its reach, given when it is declared
([0130]): `reach_none`, none; `reach_stop`, a stop; `reach_group`, a
composite, which is one stop whose items are reached inside it; and
`reach_item`, an item of the composite that is its parent, never a stop
of its own. A widget can hold focus when it is declared as a stop or a
composite, enabled, and within the modal in effect ([0370]). Focus is
held in two tiers (D-106): the session holds the focused widget, which
`frame.focused` gives, a widget that could hold focus when focus last
moved or was settled, or absent; and each composite's record holds its active
child, which `frame.active_child` gives, one of its items or absent.
Keys act on the focused widget, or, when it is a composite with an
active child, on that child, and `frame.has_focus` is true of either. A
composite whose record was refused ([0170]) keeps no active child, and a
widget a frame declares as other than a composite keeps none from the
finish of that frame. Pinned by `test_tab_moves_through_the_stops`,
`test_a_composite_is_one_stop_with_roving_focus`,
`test_focus_works_with_a_full_store` and
`test_a_stop_that_was_a_composite_has_no_active_child` in
`frame/focus_test.ldn`.

[0310] Keys reach focus as abstract actions (D-107).
`frame.navigation(keys, deeds)` gives the session the caller's bindings,
each a key code, an edge (the press or the release) and an action, and
the list into which actions are delivered. They take effect when the
next frame starts, so the deeds already delivered stay readable until
then; until a frame starts after the first call no key is bound. A key event whose code and edge match a binding takes the action
of the first binding that matches, unless a composition is open
([0700]); a text event takes `text`, delivered to the focused widget
([0700]); a pointer event takes none; an
encoder's `turn` of n steps takes n `next` when n is positive and n
`previous` when it is negative, and none while a composition is
open. A long press is the platform's to
recognise, as a key of its own. The actions are taken in the order of
the events when the frame starts, over the widgets the last frame
declared and before the arena is reset (D-106), so that the widgets of
the new frame are declared with focus already moved. Pinned by
`test_a_panel_encoder_reaches_everything` and
`test_rebinding_keeps_the_deeds_until_the_next_frame`.

[0320] With F the focused widget and the widgets those of the last
frame, in the order they were declared:

- `next_stop` and `previous_stop` move focus to the next or the
  previous widget that can hold focus, wrapping at the ends; from no
  widget, or one the last frame did not declare, to the first or the
  last. A composite reached so is entered. Nothing changes when no
  other widget can hold focus.
- `next` and `previous` act as `next_item` and `previous_item` when F
  is an entered composite, and else as `next_stop` and `previous_stop`,
  except that a composite reached so is not entered.
- `next_item` and `previous_item`, when F is a composite, enter it and
  move its active child to the next or the previous of its items,
  staying at the first and the last, or to its first item when the
  active child is not one of them; a composite with no items, or no
  record, has the action delivered to it. When F is no composite the
  action is delivered to F.
- `enter` enters F when it is a composite.
- `activate` enters F when it is a composite not entered. An entered
  composite with items and a record delivers it to its active child
  when that is enabled, and to nothing when it is disabled. Otherwise it
  is delivered to F.
- `leave` leaves F when it is an entered composite, focus staying on
  it. Otherwise it is delivered to the modal in effect, or to F when no
  modal is.
- Every other action is delivered to F: `press`, a desktop's Space,
  the text field's edits `erase_previous`, `erase_next`, `text_start`
  and `text_end`, and `text` ([0710]).

Pinned by `test_tab_moves_through_the_stops`,
`test_a_composite_is_one_stop_with_roving_focus`,
`test_a_panel_encoder_reaches_everything`,
`test_tab_with_one_stop_changes_nothing` and
`test_keys_wait_for_the_input_method`.

[0330] A composite that takes focus keeps its active child when that is
still one of its items, and else its first item becomes active, or none
when it has no items. Whether F is entered holds only while focus stays
on the same composite; when focus moves to another widget, that one is
entered only as [0320] and [0350] say. A disabled item can be active
and is never activated. Pinned by
`test_a_composite_is_one_stop_with_roving_focus` and
`test_the_active_child_is_repaired`.

[0340] An action delivered to a widget is appended to the frame's
deeds, which `frame.deeds` gives in the order they were taken, each with
the position among the frame's events of the event that gave it, and
`frame.acted(which, action)` counts. They are reset when a frame starts
and readable until the next starts. One that does not fit is refused
and counted (`actions_refused`); an action delivered to no widget is no
deed. Pinned by `test_a_panel_encoder_reaches_everything`.

[0350] When a frame finishes, and before the records take its positions
([0160]), focus is settled over the widgets it declared: first the
modal's change ([0370]); then the frame's focus request ([0210]), which
is honoured when it names a widget of the frame that can hold focus,
which then holds it, not entered, or an item whose composite can hold
focus, which then holds it, entered, with that item active, and is
otherwise refused and counted (`focus_refused`); then, when the widget
that would hold focus cannot, repair ([0360]); and last each composite
of the frame has its active child repaired ([0360]) and the focused one
takes an active child as [0330] says. Pinned by
`test_focus_is_repaired_when_its_widget_is_disabled`,
`test_the_active_child_is_repaired`, `test_an_item_needs_a_composite`
and `test_a_modal_gates_input`.

[0360] Repair (D-108). When the widget that would hold focus is not
declared in the frame, is declared disabled or is outside the modal in
effect, focus goes to a widget that can hold it now: of those that stood
under the same parent, with a position ([0130]), in the frame the lost
widget's record was last placed in, the next in that frame's order, else the previous; else its
parent, or the nearest of its ancestors in this frame that can hold
focus; else the first widget that can; else none. A lost widget with no
record gives focus to the first widget that can hold it. A composite's
active child that is not one of its items in the frame is repaired in
the same way among its items, else its first item becomes active, else
none; a disabled item is not lost. Pinned by
`test_focus_is_repaired_when_its_widget_disappears`,
`test_focus_is_repaired_when_its_widget_is_disabled`,
`test_the_active_child_is_repaired`,
`test_focus_works_with_a_full_store` and
`test_a_sibling_with_no_position_is_no_neighbour`.

[0370] Modals (D-109). `frame.modal(which)` declares `which` a modal in
the frame and keeps its record; it is refused outside a frame, and for
the absent id, which is counted (`absent_ids`). The modal in effect is the
last the last finished frame declared, or none. `frame.reachable(which)`
is true when no modal is in effect, or when `which` is the modal or
below it through the parents of the widgets declared so far in the
frame; callers drop the input of a widget that is not reachable. When a
frame finishes declaring a modal that is not the one in effect, and the
modal's record holds nothing to give focus back to, the record takes
the widget that holds focus, or the modal itself when none does, which
stands for nothing. When the modal in effect is not declared a modal by
the frame that finishes, focus goes back to what its record holds, or
to nothing when it holds itself. The record of every modal the
finishing frame did not declare, whether it was the one in effect or one
covered by it, then holds nothing, so that a modal declared again keeps
the focus it finds then; a covered modal still declared keeps what it
holds. Focus is then repaired as [0360] says, so that it moves into a modal
that opens; with a modal in effect and nothing focused, the first
widget within it that can hold focus takes it. Pinned by
`test_a_modal_gates_input` and `test_a_covered_modal_forgets_its_opener`.

[0540] A widget's states are a set of flags, one each: `focusable`,
`focused`, `disabled`, `checked`, `selected`, `pressed`, `mixed`,
`expanded`, `collapsed`, `invalid`, `read_only` and `default`, the
last for the default action, as `frame.state_focusable` and the rest
name them. The same set goes into the accessibility snapshot and to the
theme ([0510]). Pinned by `test_each_state_has_its_own_channel` in
`theme/theme_test.ldn`.

## Layout

[0400] A layout is computed in logical terms, from the start of a line
to its end and from the top down. Its rules name the text direction,
`layout.left_to_right` or `layout.right_to_left`, and a right-to-left
layout is the left-to-right one mirrored as a whole across the vertical
centre line of its box: `layout.mirror(area, within)` is that
reflection, and mirroring twice gives the area back. A widget draws its
directional icons mirrored where `layout.mirrored` says so, which is in
right-to-left text only (D-116). Pinned by
`test_right_to_left_mirrors_the_layout` in `layout/layout_test.ldn`.

[0410] `layout.arrange(box, rules, sizes, out)` places items, whose
sizes the caller measured ([0460]), in order, one slot of `out` each.
Items go along a line `gap` apart, and lines down the box `line_gap`
apart, both measured between the items' boxes. A line is as tall as its
tallest item, and its items sit at its top. A negative width or height
is taken as zero. The arithmetic is over 64 bits, so no sizes overflow
it, and a coordinate or extent past the range of `i32` is clamped to it.
A layout depends on the box, the rules and the sizes alone: a widget's
state never moves it or its neighbours, and the rings a theme draws
outset ([0530]) are no part of an item's size (D-117). Pinned by
`test_lines_align_to_start_and_end`, `test_reflow` and
`test_large_sizes_are_reported_not_trapped`.

[0420] Each line is aligned to its start, its end or its centre, as the
rules' `align` says: `layout.align_start`, `layout.align_end` or
`layout.align_centre`. Start is the left in left-to-right text and the
right in right-to-left. A centred line's offset is half the room left,
rounded toward the start, and a line wider than the box is aligned to
its start. There is no left or right alignment. Pinned by
`test_lines_align_to_start_and_end` and
`test_right_to_left_mirrors_the_layout`.

[0430] Reflow. With the rules' `wrap`, an item that would cross the
box's end begins the next line, unless it is the first item of its
line, which stays and is cut ([0440]); an item that ends at the box's
end stays. So a narrower box gives more lines, a wider one fewer, and
the order of the items is kept. Without `wrap` every item is on one
line. Pinned by `test_reflow` and, with text measured at two sizes,
`test_sizes_come_from_measurement` in `measure/measure_test.ldn`.

[0440] Clipping. Each slot holds the item's area, where it would be
drawn whole, its visible part inside the box, empty when none is, how
much of it the box cuts (`layout.clip_none`, `clip_part` or
`clip_all`) and its line, counting from zero. Pinned by
`test_overflow_is_reported`.

[0450] Overflow is reported, never silent (D-117). `arrange` returns
how many items were placed, how many were refused because `out` was
full, how many of the placed were cut by the box's edge and how many
hidden outside it, the index of the first item not shown whole, the
refused included, or `layout.no_item`, the number of lines, and the
content's extent: its widest line and the height of its lines and the
gaps between them. `layout.fits` is true of a report with nothing cut
or refused. The items past the end of `out` are refused whole and
change nothing before them. A widget whose content is cut shows that
there is more, by a scroll bar, a page indicator, an ellipsis or a row
cut at the edge. Pinned by `test_overflow_is_reported` and
`test_full_storage_refuses`.

## Measuring text

[0460] The library measures no text itself (D-8, D-118). The caller
gives a `measure.measurer`: the functions `advance`, the width of a run
of text in a face, `fit`, the number of leading bytes of a run that end
at a boundary the platform may cut at, a grapheme cluster's at least,
and whose advance is at most a given width, `line`, a face's
ascent, descent and line height, and `step`, the boundary after or
before a byte offset at which the platform places a caret, a grapheme
cluster's at least (D-130), together with a state pointer each is
given back. A face is a text style of the theme, by its number:
`measure.face_body`, `face_label`, `face_heading` and `face_mono`.
`measure.extent` is the size a run takes: its advance and its face's
line height. Sizes in a layout come from these measures, so a larger
text scale gives larger items and the layout reflows. Pinned by
`test_the_caller_measures_text` and `test_sizes_come_from_measurement`
in `measure/measure_test.ldn`, over a stub measurer of the test's own.

[0470] Elision. `measure.elide(m, face, text, room)` says how much of
`text` to draw in `room`: all of it, with `elided` false, when its
advance fits; otherwise `elided` is true, and the part shown is the
longest leading part `fit` allows in what `measure.ellipsis`, U+2026,
leaves, or nothing when not even the ellipsis fits. The cut is at a
boundary the platform chose. Elision is drawing only: the text, the
widget's value and its accessible name stay whole. Pinned by
`test_elision_keeps_the_text_whole`.

## Theme tokens

[0480] A widget is drawn from tokens, never from fixed colours or sizes
(D-10). A colour token is the number a drawing command carries ([0140]):
`theme.token_surface`, `token_text`, `token_chrome`, `token_light`,
`token_shadow`, `token_outline`, `token_accent`, `token_highlight`,
`token_highlight_text`, `token_disabled` and `token_focus`, numbered
from 0 to 10. Each profile has a table that gives every token its
value: `theme.host_palette` an sRGB colour, `theme.panel_palette` one
bit. Pinned by `test_host_contrast` and
`test_each_state_has_its_own_channel` in `theme/theme_test.ldn`.

[0490] The `host` colours are neutral chrome with two tokens of colour,
after System 7, Mac OS 8 and BeOS: a white surface, black text,
Platinum's grey chrome #DDDDDD with a white light and a #888888 shadow
bevel, black outlines, a lavender accent #6666CC that also draws the
focus ring, an indigo highlight #3B3B99 under white text, and #808080
disabled text (D-119). `theme.contrast` is WCAG 2.2's contrast ratio of
two colours over their relative luminance, and `theme.host_pairs` the
pairs the host is held to: 4.5:1 for text on the surface, on the chrome
and on the highlight, and 3:1 for the outline, the focus ring, the
accent and the highlight against the surface and the chrome.
`theme.short_pairs` counts the pairs of a palette that fall short, and
the host's are none. Disabled text is exempt, as SC 1.4.3 exempts an
inactive component. Pinned by `test_host_contrast`, whose controls, a
lavender highlight and grey text, fall short.

[0500] A size is a token each profile sets, none a constant of the
library: the least pointer target, the focus indicator's and the default
ring's thickness, the space between groups and between a label and its
own field, a scroll bar thumb's least length, the width content reflows
down to, the largest text scale, the inset between a control's frame and
its content, and a text caret's width. `theme.host_sizes(line)` gives the
`host`'s for a measured body line: a 24 pixel target, a ring of 2, a
default ring of 3, a group space of a line, at least 2, and a label
space of a quarter line, at least 1, a thumb of 24, reflow at 320 and
text to 200 %, an inset of a quarter line, at least 2, and a caret of a
sixteenth of a line, at least 1. `theme.panel_sizes(cell, width)` gives the `panel`'s: no
target and no dragged thumb, one pixel rings, a group space of half a
glyph cell, at least 2, a label space of 1, reflow at the panel's width,
text at 100 %, and an inset and a caret of 1. On both a label sits nearer its field than the next
group. Pinned by `test_sizes_are_tokens`.

[0510] On the `panel` each state is shown by a channel of its own, and
`theme.panel_channel` gives it: focus a one pixel rule outside the
widget; selection inversion; pressed the frame drawn inset; checked and
mixed the glyph in the box; disabled the label's pattern; expanded and
collapsed a disclosure glyph; invalid a marker glyph; read-only a field
without its frame; the default action the default ring (D-120). No two
states share a channel, and only selection inverts: the panel's
highlight is ink and the text on it paper. Pinned by
`test_each_state_has_its_own_channel`.

[0520] `theme.panel_look(flags, boxed, glyph_height)` is a widget's look
in its states: whether it is inverted, ruled, ringed, inset and framed,
the glyph in its box (empty, a mark or a dash, for a widget with a box),
its disclosure glyph (closed or open), its marker, and its label's
style, sparse for disabled glyphs of 7 pixels or more and struck
through below. Every combination of states a button, a check box, a
field and a list row can take looks different from every other on one
bit. Pinned by `test_states_are_distinct_on_one_bit`, which draws each
combination at both glyph heights into a one bit canvas and finds no
two alike, and holds a control, focus drawn as an inversion, to looking
like selection.

[0530] `theme.panel_draw` draws the parts of a look that are rectangles:
the selection's inversion as a fill in the highlight; the frame at the
widget's area or, pressed, a pixel inside it, and none for a read-only
field or where it has no room, in the outline token, or on the inversion in the text on the
highlight, so that a press shows under it; the default ring a pixel
outside the area; and the focus rule two pixels outside, or three beside
the default ring, so that a pixel of the surface always parts the rule
from the frame and the ring. The rings are outset and change no size. A
command that does not fit is refused as [0140] says, and `panel_draw`
returns false. Pinned by `test_rings_are_outset`, which reads the pixels
of a focused widget and of a focused default one, and shows a selected
widget's press, and by `test_small_boxes_and_struck_text` in
`widget/widget_test.ldn`, where a pressed widget one pixel high has no
frame.

## Widgets

[0600] A widget is a call the application makes in every frame that
shows it (D-6, D-126): `widget.label`, `widget.button`,
`widget.checkbox` and `widget.field`. Each is given the session, a
`widget.style`, which holds the profile (`widget.profile_panel` or
`widget.profile_host`), the caller's measure, the profile's size tokens
([0500]) and the text direction, its id and its parent's id, its
bounding box and its name. In that one call it declares itself
([0130]), takes the frame's input that concerns it, draws itself from
the theme's tokens under the style's profile, and adds its node to the
snapshot ([0220]): its id, its parent's, its role, its states, its
bounding box and its name, whole. What it shows is the application's
value, passed in and given back; nothing is kept by address and nothing
is called back. A widget whose declaration is refused does nothing else
and gives its value back unchanged. Pinned by
`test_a_label_names_and_takes_nothing` in `widget/widget_test.ldn` and
by `widget/form_test.ldn`.

[0610] `widget.label_size`, `button_size`, `checkbox_size` and
`field_size` give the size a widget needs, from the caller's measure and
the size tokens, for `layout.arrange` ([0410]): a label its text's
extent ([0460]); a button its name with the inset and a one pixel frame
on every side; a check box a box one line square, the label space and
its name, inside the frame and the inset on the `panel` only; and a text
field a line of body text of the width asked, with the inset and the
frame on every side. A button is at least the least pointer target each
way, and a check box and a field at least as high. A widget is drawn in
the box it is given, whatever its size, a check box's box never larger
than the room inside it, and a name that does not fit in
a label, a button or a check box is elided as [0470] says, its node's
name whole. Pinned by `test_a_label_names_and_takes_nothing`,
`test_a_checkbox_turns_over` and `test_the_form_on_a_panel`.

[0620] A label has the role `label`, no state, takes no focus and no
input, and is drawn as its name in the `label` face and the text token,
at the start of its box and centred on its height. Pinned by
`test_a_label_names_and_takes_nothing`.

[0630] A button has the role `button` and is a stop ([0300]), enabled or
not; `default` marks it the default action. It is pressed, and
`widget.button` true, in the frame in which `activate` or `press` is
delivered to it ([0320]) or the pointer activates it ([0650]). Its
states are `focusable`, or `disabled` when it is not enabled; `focused`
when keys act on it ([0300]); `pressed` while the pointer arms it; and
`default`. A disabled button takes no input. Pinned by
`test_a_button_by_keys_and_pointer`.

[0640] A check box has the role `checkbox` and is a stop that shows the
application's value. It takes input as a button does, and gives back
the value turned over, and `changed`, in the frame that activated it.
Its states are a button's, without `default`, and `checked` when the
value it shows is true. Pinned by `test_a_checkbox_turns_over`.

[0650] A pointer event is the primary button's press or release at a
point (D-129). A press inside a button's or a check box's box arms it
and asks for focus ([0210]); a release inside one that is armed
activates it, and every release disarms it. Whether a widget is armed is
kept in its record from frame to frame, so a press and its release may
come in different frames, but only from the frame just before: a widget
that was out of a frame may have missed its release and is not armed. A
widget whose record was refused ([0170]) is armed only within one
frame's events. A disabled widget, or one input
may not reach ([0370]), takes no pointer input and is not armed. A press
inside a text field asks for focus and places its caret ([0720]).
Pinned by `test_a_button_by_keys_and_pointer`,
`test_a_press_does_not_outlive_its_absence` and
`test_the_form_on_a_host`.

[0660] Under the `host` profile a button is a chrome fill, a bevel a
pixel inside its frame, light above and at its start and shadow below
and at its end, the two swapped while it is pressed, a frame in the
outline token, and its name centred in the text token; the default ring
is `default_ring` outlines from two pixels outside, and the focus ring
`focus_indicator` outlines in the focus token from one pixel outside,
or just outside the default ring. A check box is a box of a line square
at its start, a surface fill (chrome while pressed) in an outlined
frame, a filled square a quarter of the box inside it, at least two
pixels, when checked, and its name a label space after the box, with
the focus ring round its whole box. A text field is a surface fill, a
frame and the focus ring. A disabled widget's text, frame and mark are
in the disabled token. Pinned by `test_a_button_by_keys_and_pointer`,
`test_right_to_left_mirrors_a_widget` and `test_the_form_on_a_host`.

[0670] Under the `panel` profile a button, a check box and a text field
are drawn by `theme.panel_look` and `theme.panel_draw`, as [0520]
and [0530] say: their frame, focus rule, default ring, press and
inversion. A
check box's box is an outlined square two pixels less than a line, at
least 3, inside its frame and inset, with its mark a filled square two
pixels inside it, or the whole box when it is less than 5. Text is in
the text token, in the text on the highlight on the inversion, and in
the disabled token when disabled, which the panel draws in its sparse
pattern; where `panel_look` says `label_struck` a one pixel rule in the
same token crosses the middle of a button's, a check box's or a text
field's text. Pinned by
`test_a_checkbox_turns_over`, `test_small_boxes_and_struck_text` and
`test_the_form_on_a_panel`.

[0680] Each widget lays out its parts from the start of its box and, in
right-to-left text, mirrors them across its box's centre ([0400]): a
check box's box is at its right, and a field's text and caret start
from its right. Pinned by `test_right_to_left_mirrors_a_widget`.

## The input method

[0700] Text reaches a frame as events (D-128): `commit`, text the input
method or the keyboard enters, which ends any composition, and
`preedit`, the input method's composition with its caret as a byte
offset, replacing the last; a `preedit` with no text cancels the
composition. Each text event is addressed to the widget that holds
focus when the session takes it, in the order of the frame's events
([0310]), as the action `text` delivered to that widget at the event's
position ([0340]). A text event with no widget focused, or whose
delivery is refused, is addressed to none and changes nothing. A
composition is open, and `frame.composing` true, from a `preedit` with
text until a `commit`, a `preedit` with no text, or the finish of a
frame after which the widget that held focus when the composition was
taken holds focus no longer or made no composition request ([0210])
saying it holds the composition, as a field does not whose first
composition was refused ([0710]). A key pressed while a composition is
open is the input method's until it is released: its repeated presses
and its release take no action either, in the same frame or a later one, even when the
composition has closed by then; the session holds up to eight such
keys, and the release of a further one acts as any release does.
That widget, while its composition was open when a frame started, is
the frame's `frame.composer`; no other field holds a composition in
that frame.
While it is
open, key events and an encoder's turns take no action ([0310]):
Enter, Escape and the rest
belong to the input method, not to focus, a field's submission, a
default button or a modal. Pinned by
`test_keys_wait_for_the_input_method` in `frame/focus_test.ldn`,
`test_a_field_composes_with_the_input_method`,
`test_text_goes_where_focus_was`,
`test_the_session_owns_the_composition` and
`test_keys_the_input_method_took_stay_its`.

[0710] A text field has the role `text_field` and is a stop. Its value,
its caret and its composition are in a `widget.editor` over storage the
application supplies, `widget.editing(text, preedit)`: the value is
bounded by `text` and the composition by `preedit`, and neither is part
of the other. While the field is enabled and input may reach it, it
takes the frame's events in their order, with each action delivered to
it ([0340]) at the position of the event that gave it, so the text and
the keys addressed to it while it held focus are taken even when a
later event of the frame moved focus away: a `commit` addressed to it
ends the composition and inserts its text at the caret, the caret after
it, a change when the text is not empty; a `preedit` addressed to it
replaces the composition; a single line
holds no line break, so in either a carriage return and a line feed
together, either alone, U+2028 and U+2029 are each entered as one
space; `next_item` and
`previous_item` move the caret to the next or the previous boundary
`step` gives ([0460], D-130); `text_start` and `text_end` move it to the
start or the end; `erase_previous` and `erase_next` erase from the
caret to the boundary before or after it; the caret stays on a boundary
`step` gives, so one inside a cluster, as after text that joins the
cluster before it, where a pointer's press put it at a cut that is no
caret's boundary, or where the application left it, moves to that
cluster's end; `activate` submits the field
when no composition is open; and `press` and every other action do
nothing, as Space is text in a field. While a composition is open it
takes no action. Text that does not fit, a `commit` past `text` or a
`preedit` past `preedit`, is refused whole and changes no value, each
event so refused counted in the report (`text_refused`) and said by
the field's `refused`; a refused `preedit` leaves the composition as
it was, and a refused `commit` still ends it, as the input method's
composition has ended with the commit. A field that has no focus when it has taken the
frame's events, or that is not the frame's composer ([0700]) when it
takes them, drops its composition. The
field's node has the field's value ([0250]), never its composition.
Pinned by `test_a_field_edits_its_value`,
`test_a_field_composes_with_the_input_method`,
`test_text_goes_where_focus_was`,
`test_the_session_owns_the_composition`,
`test_the_caret_stays_on_a_boundary` and
`test_a_press_puts_the_caret_on_a_boundary`.

[0720] A field draws the value before its caret, the composition and
the rest of the value as runs in the `body` face, one after the other
from its start inside the frame and the inset, scrolled toward the
start so that the caret shows at the end of the room, and shown inside
it. The composition is underlined by a one pixel rule, and a field that
has focus draws its caret, a bar `caret` wide and a line high, at its
caret, or at the composition's caret while one is open. A field that has
focus asks the input method to compose into it ([0210]), with its
caret's rectangle, so that the platform places its candidate window
there. The rectangle comes from the advance of the text before the
caret, in logical order, mirrored in right-to-left text, which is exact
for a run of one direction. A pointer's press inside the field places
the caret at the boundary `fit` gives before the point, unless a
composition is open, which the press leaves, with the caret, to the
input method. Pinned by `test_a_field_edits_its_value`,
`test_a_field_composes_with_the_input_method` and
`test_right_to_left_mirrors_a_widget`.

[0730] The first widgets run as a form, a label, a text field, a check
box and a button, laid out by `layout.arrange`, with no window and no
loop, each read through its drawing commands, its snapshot and its
requests. In a 128 by 64 `panel` the panel's three keys alone reach
every focusable widget, submit the field, check the box and press the button; the
panel has no input method, and its text comes as a keypad's `commit`.
In a `host` a desktop's keys and its pointer operate it, and the field
is given a composition that is committed and one that is cancelled, and
disappears while focused and composing, focus going to the widget
after it and the composition closing; on the panel too the focused
field disappears and focus goes to the widget after it. On both, with
a store of one record, every widget still works by the profile's
keys. Pinned by `test_the_form_on_a_panel`,
`test_the_form_on_a_host` and `test_the_form_with_a_full_store` in
`widget/form_test.ldn`.
