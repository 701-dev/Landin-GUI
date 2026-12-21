# Brief: R3.40

You carry R3.40 from here to its report.  Read AGENTS.md, then
the change skill (.agents/skills/change/SKILL.md); this brief is the rest
of what you need, and nothing in another conversation is.

- Worktree: /home/jan/src/Landin-GUI-r3-40  (work only here)
- Branch: r3-40, from 1d7fca39326c776e0ae7f9c74c3ebf0acb8d7ac8
  Check first: `git merge-base HEAD 1d7fca39326c776e0ae7f9c74c3ebf0acb8d7ac8` prints that commit.
- Reserved numbers: decisions D-126 to D-135, rows SR-124 to SR-133, questions Q-122 to Q-131;
  `python3 scripts/next_id.py` gives them out.
- Running beside you: nothing.  Coordinate shared ground with its owner.
- State and journal: /home/jan/src/Landin-GUI/.git/items/R3.40
  `python3 scripts/item.py resume R3.40` after any reopen;
  `python3 scripts/item.py note R3.40 TEXT` for every decision and finding as you make it.

## Models

Set the model and effort on every subagent, stream or agent you start;
never let one inherit yours by default.  `python3 scripts/item.py model
ROLE` says what a role runs on here, and `item.py model` lists the roles.
Raise effort one step, never past the cap, only when a result at the
default was wrong or shallow, and say so in your report.

## The work

### R3.40 — First widgets: label, button, checkbox and single-line text field


Status: active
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

## How it ends

Check it with the exact tests for what it touches, close it by the
checklist in docs/process.md, commit it complete on its branch, then
gate it (`item.py gate`), promote it (`item.py promote`) and finish it (`item.py finish`).
End with one message in the report form (.agents/skills/change/report.md),
and write the same text to /home/jan/src/Landin-GUI/.git/items/R3.40/report.md before you
finish the item (finish keeps that directory under items/done/): whoever
runs the roadmap may be a later session than the one that started you, and
reads it there.  That file is yours alone to write.
A decision that is the maintainer's is a question file, never only a line
in the report: carry on with its default and with everything its answer
cannot change.
