# Brief: R2.20

You carry R2.20 from here to its report.  Read AGENTS.md, then
the change skill (.agents/skills/change/SKILL.md); this brief is the rest
of what you need, and nothing in another conversation is.

- Worktree: /home/jan/src/Landin-GUI-r2-20  (work only here)
- Branch: r2-20, from 5c4ac86db6d5dca2d4135e6e904ba3b9bdfe392a
  Check first: `git merge-base HEAD 5c4ac86db6d5dca2d4135e6e904ba3b9bdfe392a` prints that commit.
- Reserved numbers: decisions D-36 to D-45, rows SR-34 to SR-43, questions Q-32 to Q-41;
  `python3 scripts/next_id.py` gives them out.
- Running beside you: nothing.  Coordinate shared ground with its owner.
- State and journal: /home/jan/src/Landin-GUI/.git/items/R2.20
  `python3 scripts/item.py resume R2.20` after any reopen;
  `python3 scripts/item.py note R2.20 TEXT` for every decision and finding as you make it.

## Models

Set the model and effort on every subagent, stream or agent you start;
never let one inherit yours by default.  `python3 scripts/item.py model
ROLE` says what a role runs on here, and `item.py model` lists the roles.
Raise effort one step, never past the cap, only when a result at the
default was wrong or shallow, and say so in your report.

## The work

### R2.20 — Drawing, text and accessibility in the browser


Status: active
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

## How it ends

Check it with the exact tests for what it touches, close it by the
checklist in docs/process.md, commit it complete on its branch, then
gate it (`item.py gate`), promote it (`item.py promote`) and finish it (`item.py finish`).
End with one message in the report form (.agents/skills/change/report.md),
and write the same text to /home/jan/src/Landin-GUI/.git/items/R2.20/report.md before you
finish the item (finish keeps that directory under items/done/): whoever
runs the roadmap may be a later session than the one that started you, and
reads it there.  That file is yours alone to write.
A decision that is the maintainer's is a question file, never only a line
in the report: carry on with its default and with everything its answer
cannot change.
