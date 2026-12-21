# Brief: r1-gate-and-answers

You carry r1-gate-and-answers from here to its report.  Read AGENTS.md, then
the change skill (.agents/skills/change/SKILL.md); this brief is the rest
of what you need, and nothing in another conversation is.

- Worktree: /home/jan/src/Landin-GUI-r1-gate-and-answers  (work only here)
- Branch: r1-gate-and-answers, from bca120054d257e4b6cf8ab8876e09bb11b86346d
  Check first: `git merge-base HEAD bca120054d257e4b6cf8ab8876e09bb11b86346d` prints that commit.
- Reserved numbers: decisions D-46 to D-55, rows SR-44 to SR-53, questions Q-42 to Q-51;
  `python3 scripts/next_id.py` gives them out.
- Running beside you: nothing.  Coordinate shared ground with its owner.
- State and journal: /home/jan/src/Landin-GUI/.git/items/r1-gate-and-answers
  `python3 scripts/item.py resume r1-gate-and-answers` after any reopen;
  `python3 scripts/item.py note r1-gate-and-answers TEXT` for every decision and finding as you make it.

## Models

Set the model and effort on every subagent, stream or agent you start;
never let one inherit yours by default.  `python3 scripts/item.py model
ROLE` says what a role runs on here, and `item.py model` lists the roles.
Raise effort one step, never past the cap, only when a result at the
default was wrong or shallow, and say so in your report.

## The work

Claim R1 gate in ROADMAP.md and record maintainer answers to Q-32 and Q-33

## How it ends

Check it with the exact tests for what it touches, close it by the
checklist in docs/process.md, commit it complete on its branch, then
gate it (`item.py gate`), promote it (`item.py promote`) and finish it (`item.py finish`).
End with one message in the report form (.agents/skills/change/report.md),
and write the same text to /home/jan/src/Landin-GUI/.git/items/r1-gate-and-answers/report.md before you
finish the item (finish keeps that directory under items/done/): whoever
runs the roadmap may be a later session than the one that started you, and
reads it there.  That file is yours alone to write.
A decision that is the maintainer's is a question file, never only a line
in the report: carry on with its default and with everything its answer
cannot change.
