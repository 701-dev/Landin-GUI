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
