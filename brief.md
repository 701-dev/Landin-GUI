# Brief: R3.10

You carry R3.10 from here to its report.  Read AGENTS.md, then
the change skill (.agents/skills/change/SKILL.md); this brief is the rest
of what you need, and nothing in another conversation is.

- Worktree: /home/jan/src/Landin-GUI-r3-10  (work only here)
- Branch: r3-10, from 981d95887df5a3679921ab19f110a06ee7d14c60
  Check first: `git merge-base HEAD 981d95887df5a3679921ab19f110a06ee7d14c60` prints that commit.
- Reserved numbers: decisions D-96 to D-105, rows SR-94 to SR-103, questions Q-92 to Q-101;
  `python3 scripts/next_id.py` gives them out.
- Running beside you: nothing.  Coordinate shared ground with its owner.
- State and journal: /home/jan/src/Landin-GUI/.git/items/R3.10
  `python3 scripts/item.py resume R3.10` after any reopen;
  `python3 scripts/item.py note R3.10 TEXT` for every decision and finding as you make it.

## Models

Set the model and effort on every subagent, stream or agent you start;
never let one inherit yours by default.  `python3 scripts/item.py model
ROLE` says what a role runs on here, and `item.py model` lists the roles.
Raise effort one step, never past the cap, only when a result at the
default was wrong or shallow, and say so in your report.

## The work

### R3.10 — Frame step, bounded state store and output lists


Status: active
Depends on: R2.10, R2.20

Specify in `SPEC.md` and implement the frame's lifecycle. The caller
supplies a bounded frame arena and a bounded persistent state store
keyed by id, with rules for admission, refusal when it is full,
retirement, and the parent and order of each focusable widget kept for
focus repair. A frame takes the input events and the frame's time, and
gives bounded output lists: the drawing commands, the requests (a
`wake_at` time, the input method's, focus) and a bounded accessibility
snapshot that survives the reset of the frame arena. The input's
sections "Bounded interaction state", "Time is an input, a wake request
an output" and "Accessibility within a budget" bear on it.
Exit evidence: `SPEC.md` rules and the tests that pin the lifecycle,
refusal when storage is exhausted, retirement and the snapshot's
survival, passing under `scripts/refine test`.

## How it ends

Check it with the exact tests for what it touches, close it by the
checklist in docs/process.md, commit it complete on its branch, then
gate it (`item.py gate`), promote it (`item.py promote`) and finish it (`item.py finish`).
End with one message in the report form (.agents/skills/change/report.md),
and write the same text to /home/jan/src/Landin-GUI/.git/items/R3.10/report.md before you
finish the item (finish keeps that directory under items/done/): whoever
runs the roadmap may be a later session than the one that started you, and
reads it there.  That file is yours alone to write.
A decision that is the maintainer's is a question file, never only a line
in the report: carry on with its default and with everything its answer
cannot change.
