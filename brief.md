# Brief: R4.10

You carry R4.10 from here to its report.  Read AGENTS.md, then
the change skill (.agents/skills/change/SKILL.md); this brief is the rest
of what you need, and nothing in another conversation is.

- Worktree: /home/jan/src/Landin-GUI-r4-10  (work only here)
- Branch: r4-10, from 846cfd5dc0ee85a9d9d985de4ab796de1d2ff1ba
  Check first: `git merge-base HEAD 846cfd5dc0ee85a9d9d985de4ab796de1d2ff1ba` prints that commit.
- Reserved numbers: decisions D-146 to D-155, rows SR-144 to SR-153, questions Q-142 to Q-151;
  `python3 scripts/next_id.py` gives them out.
- Running beside you: nothing.  Coordinate shared ground with its owner.
- State and journal: /home/jan/src/Landin-GUI/.git/items/R4.10
  `python3 scripts/item.py resume R4.10` after any reopen;
  `python3 scripts/item.py note R4.10 TEXT` for every decision and finding as you make it.

## Models

Set the model and effort on every subagent, stream or agent you start;
never let one inherit yours by default.  `python3 scripts/item.py model
ROLE` says what a role runs on here, and `item.py model` lists the roles.
Raise effort one step, never past the cap, only when a result at the
default was wrong or shallow, and say so in your report.

## The work

### R4.10 — A backend-agnostic drawing contract, clipping, damage and strips


Status: active
Depends on: R3.40
Review: required

Specify in `SPEC.md` and implement the drawing list as a contract that a
CPU rasterizer, a graphics processor and a vector capture (an SVG or PDF
screenshot) can each replay without losing what the frame meant. Text
stays a semantic run, its bytes, face, direction and box, never glyphs
or pixels, so a vector capture keeps selectable text and each platform
shapes it (D-8). Add strokes, lines and outlines with a width, and clips
that nest within a bound and are refused past it. Coordinates are
logical, with one scale per frame, whole or fractional (D-10), applied
by the backend, and rounding to device pixels is the backend's, by a
stated rule. Over the contract, implement clipping of each command to
its clip and the viewport; damage, the bounded set of rectangles where
two frames' lists differ, matched by widget id (D-7), the whole viewport
when the set does not fit; and strip slicing, the commands that touch a
band of rows, in order. The design input's "Layout and appearance" and
"Overflow and truncation" bear on it.
Exit evidence: `SPEC.md` rules and headless tests, passing under
`scripts/refine test`, that pin a list replayed at scales 1, 1.5 and 2
with its text still runs, nested clips and their refusal, damage between
two frames of R3.40's form (a focus move, a typed letter, an unchanged
frame giving none, an overflowing set giving the viewport), and the
strips of a 128 by 64 frame whose commands joined are the frame's.

## How it ends

Check it with the exact tests for what it touches, close it by the
checklist in docs/process.md, commit it complete on its branch, then
gate it (`item.py gate`), promote it (`item.py promote`) and finish it (`item.py finish`).
End with one message in the report form (.agents/skills/change/report.md),
and write the same text to /home/jan/src/Landin-GUI/.git/items/R4.10/report.md before you
finish the item (finish keeps that directory under items/done/): whoever
runs the roadmap may be a later session than the one that started you, and
reads it there.  That file is yours alone to write.
A decision that is the maintainer's is a question file, never only a line
in the report: carry on with its default and with everything its answer
cannot change.
