# Brief: r2-10-unlocked-and-answers

You carry r2-10-unlocked-and-answers from here to its report.  Read AGENTS.md, then
the change skill (.agents/skills/change/SKILL.md); this brief is the rest
of what you need, and nothing in another conversation is.

- Worktree: /Users/jan/src/Landin-GUI-r2-10-unlocked-and-answers  (work only here)
- Branch: r2-10-unlocked-and-answers, from 57015f533bac65b1300cb55d67092ef7431c8446
  Check first: `git merge-base HEAD 57015f533bac65b1300cb55d67092ef7431c8446` prints that commit.
- Reserved numbers: decisions D-66 to D-75, rows SR-64 to SR-73, questions Q-62 to Q-71;
  `python3 scripts/next_id.py` gives them out.
- Running beside you: nothing.  Coordinate shared ground with its owner.
- State and journal: /Users/jan/src/Landin-GUI/.git/items/r2-10-unlocked-and-answers
  `python3 scripts/item.py resume r2-10-unlocked-and-answers` after any reopen;
  `python3 scripts/item.py note r2-10-unlocked-and-answers TEXT` for every decision and finding as you make it.

## Models

Set the model and effort on every subagent, stream or agent you start;
never let one inherit yours by default.  `python3 scripts/item.py model
ROLE` says what a role runs on here, and `item.py model` lists the roles.
Raise effort one step, never past the cap, only when a result at the
default was wrong or shallow, and say so in your report.

## The work

Record Q-52 and Q-53 answers and run spikes/macos/check.sh unlocked on mac

## How it ends

Check it with the exact tests for what it touches, close it by the
checklist in docs/process.md, commit it complete on its branch, then
gate it (`item.py gate`), promote it (`item.py promote`) and finish it (`item.py finish`).
End with one message in the report form (.agents/skills/change/report.md),
and write the same text to /Users/jan/src/Landin-GUI/.git/items/r2-10-unlocked-and-answers/report.md before you
finish the item (finish keeps that directory under items/done/): whoever
runs the roadmap may be a later session than the one that started you, and
reads it there.  That file is yours alone to write.
A decision that is the maintainer's is a question file, never only a line
in the report: carry on with its default and with everything its answer
cannot change.
