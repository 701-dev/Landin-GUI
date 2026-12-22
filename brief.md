# Brief: add-phase-r4

You carry add-phase-r4 from here to its report.  Read AGENTS.md, then
the change skill (.agents/skills/change/SKILL.md); this brief is the rest
of what you need, and nothing in another conversation is.

- Worktree: /home/jan/src/Landin-GUI-add-phase-r4  (work only here)
- Branch: add-phase-r4, from 4672428edd2d1ec5a67a973eaab07ec5d8305df3
  Check first: `git merge-base HEAD 4672428edd2d1ec5a67a973eaab07ec5d8305df3` prints that commit.
- Reserved numbers: decisions D-136 to D-145, rows SR-134 to SR-143, questions Q-132 to Q-141;
  `python3 scripts/next_id.py` gives them out.
- Running beside you: nothing.  Coordinate shared ground with its owner.
- State and journal: /home/jan/src/Landin-GUI/.git/items/add-phase-r4
  `python3 scripts/item.py resume add-phase-r4` after any reopen;
  `python3 scripts/item.py note add-phase-r4 TEXT` for every decision and finding as you make it.

## Models

Set the model and effort on every subagent, stream or agent you start;
never let one inherit yours by default.  `python3 scripts/item.py model
ROLE` says what a role runs on here, and `item.py model` lists the roles.
Raise effort one step, never past the cap, only when a result at the
default was wrong or shallow, and say so in your report.

## The work

Add Phase R4 to ROADMAP.md: R4.10 (backend-agnostic 2D renderer contract preserving semantic text runs, strokes, clips, and logical coordinates/scale for future CPU, GPU, and vector-screenshot backends, plus clipping, dirty-region diffing, and strip slicing), R4.20 (1-bit panel strip and 32-bit RGBA software renderers over caller storage), R4.30 (live macOS host over AppKit/CoreText/VoiceOver using the RGBA software renderer, D-56), R4.40 (live browser host over wasm32 canvas + parallel accessibility tree + overlaid input, D-36), and R4 gate.

## How it ends

Check it with the exact tests for what it touches, close it by the
checklist in docs/process.md, commit it complete on its branch, then
gate it (`item.py gate`), promote it (`item.py promote`) and finish it (`item.py finish`).
End with one message in the report form (.agents/skills/change/report.md),
and write the same text to /home/jan/src/Landin-GUI/.git/items/add-phase-r4/report.md before you
finish the item (finish keeps that directory under items/done/): whoever
runs the roadmap may be a later session than the one that started you, and
reads it there.  That file is yours alone to write.
A decision that is the maintainer's is a question file, never only a line
in the report: carry on with its default and with everything its answer
cannot change.
