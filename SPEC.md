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
widgets and its drawing commands; and two accessibility snapshots, each a
list of nodes and a list of bytes for their names; and, once
`frame.navigation` gives it, the list of delivered actions ([0340]).
Each refusal is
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
drew it and is a filled or an outlined rectangle in a theme colour given
by its number. A command that does not fit in the list is refused and
counted (`commands_refused`), and the commands before it stand. Pinned by
`test_full_lists_refuse`.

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
with its caret's rectangle, and `focus` the widget asked to take focus,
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
of the first binding that matches; a pointer event takes none; an
encoder's `turn` of n steps takes n `next` when n is positive and n
`previous` when it is negative. A long press is the platform's to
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

Pinned by `test_tab_moves_through_the_stops`,
`test_a_composite_is_one_stop_with_roving_focus`,
`test_a_panel_encoder_reaches_everything` and
`test_tab_with_one_stop_changes_nothing`.

[0330] A composite that takes focus keeps its active child when that is
still one of its items, and else its first item becomes active, or none
when it has no items. Whether F is entered holds only while focus stays
on the same composite; when focus moves to another widget, that one is
entered only as [0320] and [0350] say. A disabled item can be active
and is never activated. Pinned by
`test_a_composite_is_one_stop_with_roving_focus` and
`test_the_active_child_is_repaired`.

[0340] An action delivered to a widget is appended to the frame's
deeds, which `frame.deeds` gives in the order they were taken and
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
