# Brief: record-q132-q133

You carry record-q132-q133 from here to its report.  Read AGENTS.md, then
the change skill (.agents/skills/change/SKILL.md); this brief is the rest
of what you need, and nothing in another conversation is.

- Worktree: /home/jan/src/Landin-GUI-record-q132-q133  (work only here)
- Branch: record-q132-q133, from fe9c2f828ebb69c38f977a96611aaa19c1bf9a9f
  Check first: `git merge-base HEAD fe9c2f828ebb69c38f977a96611aaa19c1bf9a9f` prints that commit.
- Reserved numbers: decisions D-156 to D-165, rows SR-154 to SR-163, questions Q-152 to Q-161;
  `python3 scripts/next_id.py` gives them out.
- Running beside you: nothing.  Coordinate shared ground with its owner.
- State and journal: /home/jan/src/Landin-GUI/.git/items/record-q132-q133
  `python3 scripts/item.py resume record-q132-q133` after any reopen;
  `python3 scripts/item.py note record-q132-q133 TEXT` for every decision and finding as you make it.

## Models

Set the model and effort on every subagent, stream or agent you start;
never let one inherit yours by default.  `python3 scripts/item.py model
ROLE` says what a role runs on here, and `item.py model` lists the roles.
Raise effort one step, never past the cap, only when a result at the
default was wrong or shallow, and say so in your report.

## The work

Record the maintainer's verbatim answers to Q-132 ('1. Wait for Landin') and Q-133 ('Does Landin have it planned for R33? We should probably move that out just like text rendering. Confirm Option 2') dated 2026-12-22; update the Blocked because lines on R4.20, R4.30, and R4.40 in ROADMAP.md to reflect waiting on the corresponding Landin releases (per Q-133 and Q-132); regenerate roadmap/register.md with scripts/py check.py --generate.

## How it ends

Check it with the exact tests for what it touches, close it by the
checklist in docs/process.md, commit it complete on its branch, then
gate it (`item.py gate`), promote it (`item.py promote`) and finish it (`item.py finish`).
End with one message in the report form (.agents/skills/change/report.md),
and write the same text to /home/jan/src/Landin-GUI/.git/items/record-q132-q133/report.md before you
finish the item (finish keeps that directory under items/done/): whoever
runs the roadmap may be a later session than the one that started you, and
reads it there.  That file is yours alone to write.
A decision that is the maintainer's is a question file, never only a line
in the report: carry on with its default and with everything its answer
cannot change.
