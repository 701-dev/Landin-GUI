# Review: R3.40

You review R3.40 and change nothing: no edit, no commit, no push.  You
did not write it, and its author's reasoning is not evidence; the tree is.

- Worktree: /home/jan/src/Landin-GUI-r3-40, branch r3-40 at 4672428edd2d1ec5a67a973eaab07ec5d8305df3
- The change: `git diff main...4672428edd2d1ec5a67a973eaab07ec5d8305df3`
- The author's journal and report: /home/jan/src/Landin-GUI/.git/items/R3.40

## Diff summary

```text
AGENTS.md                  |    5 +-
 README.md                  |    7 +-
 ROADMAP.md                 |   17 +-
 SPEC.md                    |  296 ++++++++++++-
 docs/capabilities.md       |   63 ++-
 docs/decisions.md          |    5 +
 docs/decisions/D-126.md    |   28 ++
 docs/decisions/D-127.md    |   21 +
 docs/decisions/D-128.md    |   42 ++
 docs/decisions/D-129.md    |   23 +
 docs/decisions/D-130.md    |   23 +
 frame/focus.ldn            |  111 ++++-
 frame/focus_test.ldn       |   99 +++++
 frame/frame.ldn            |  215 +++++++++-
 frame/frame_test.ldn       |   70 ++-
 measure/measure.ldn        |    6 +-
 measure/measure_test.ldn   |   23 +-
 roadmap/questions/Q-112.md |    2 +
 roadmap/register.md        |    4 +-
 roadmap/register/SR-114.md |    6 +-
 roadmap/register/SR-124.md |   24 ++
 roadmap/register/SR-125.md |   21 +
 roadmap/register/SR-126.md |   25 ++
 roadmap/register/SR-95.md  |    2 +
 theme/theme.ldn            |   26 +-
 theme/theme_test.ldn       |    7 +
 widget/field.ldn           |  369 ++++++++++++++++
 widget/form_test.ldn       |  367 ++++++++++++++++
 widget/widget.ldn          |  396 +++++++++++++++++
 widget/widget_test.ldn     | 1024 ++++++++++++++++++++++++++++++++++++++++++++
 30 files changed, 3233 insertions(+), 94 deletions(-)
```

## What was asked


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

## What to judge

1. Does the change do what the item asks, and is its exit evidence real:
   do the tests named exist, and do they test the claim?
2. Is it correct: read the changed code for defects, the changed prose
   against what it describes.
3. What did the author not run or not say?  Run what you need to check a
   claim, and say what you ran and its scope.
4. Does it keep the project's rules: AGENTS.md, the decisions it touches,
   docs/process.md's closing checklist?

## How it ends

Write your findings to a file, most serious first, each with the file and
line, what is wrong and how you know.  Then record the verdict, which is
the whole of your authority here:

    python3 scripts/item.py review R3.40 --commit 4672428edd2d --by YOU --pass --findings FILE
    python3 scripts/item.py review R3.40 --commit 4672428edd2d --by YOU --fail --findings FILE

The findings file may be anywhere; the tool keeps a copy with the item.
The commit named is the one you were briefed on: if the branch has moved
since, the tool refuses the verdict and you review the new head.
Pass only a change you would promote as it stands.  A finding that need
not hold up the promotion is still written down.
