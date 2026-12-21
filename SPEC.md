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
list of nodes and a list of bytes for their names. Each refusal is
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

[0130] `frame.appear(which, parent, focusable)` declares a widget in the
frame. It is refused, and counted, for the absent id (`absent_ids`), for
an id already declared in the frame (`duplicates`; the first stands and
the two are never merged) and when the frame's widget list is full
(`widgets_refused`). A focusable widget that is placed takes the next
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
declared the widget or kept its record (`seen`), and four words of 64 bits that are the widget's own,
zero when the record is made. `frame.over` clears every record, and a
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
with its caret's rectangle, and `focus` the widget asked to take focus;
each is absent when nothing asked. A request naming the absent id is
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
