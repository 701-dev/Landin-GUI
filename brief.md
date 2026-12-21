# Brief: R3.30

You carry R3.30 from here to its report.  Read AGENTS.md, then
the change skill (.agents/skills/change/SKILL.md); this brief is the rest
of what you need, and nothing in another conversation is.

- Worktree: /home/jan/src/Landin-GUI-r3-30  (work only here)
- Branch: r3-30, from a6fa36e216db0a517620de6978be3b6b96f82d00
  Check first: `git merge-base HEAD a6fa36e216db0a517620de6978be3b6b96f82d00` prints that commit.
- Reserved numbers: decisions D-116 to D-125, rows SR-114 to SR-123, questions Q-112 to Q-121;
  `python3 scripts/next_id.py` gives them out.
- Running beside you: R3.20.  Coordinate shared ground with its owner.
- State and journal: /home/jan/src/Landin-GUI/.git/items/R3.30
  `python3 scripts/item.py resume R3.30` after any reopen;
  `python3 scripts/item.py note R3.30 TEXT` for every decision and finding as you make it.

## Models

Set the model and effort on every subagent, stream or agent you start;
never let one inherit yours by default.  `python3 scripts/item.py model
ROLE` says what a role runs on here, and `item.py model` lists the roles.
Raise effort one step, never past the cap, only when a result at the
default was wrong or shallow, and say so in your report.

## The work

### R3.30 — Layout, text-measure boundary and theme tokens


Status: active
Depends on: R3.10

Specify in `SPEC.md` and implement bounded layout: alignment to the
logical start and end, a hook for mirroring in right-to-left text,
reflow, and clipping with an explicit overflow status. Add the
interface through which the caller measures text (D-8), stubbed in
headless tests, and the two sets of theme tokens: the `panel`'s, whose
1-bit state table gives each state a channel of its own, and the
`host`'s, neutral grey, accent and highlight after System 7, Mac OS 8
and BeOS. The input's sections "Sizes are tokens, not numbers", "The
panel's 1-bit state table", "Layout and appearance", "Theme and chrome"
and "Overflow and truncation" bear on it.
Exit evidence: `SPEC.md` rules and headless tests that pin layout,
overflow reporting, the stubbed text measure, the `host` tokens'
contrast and the distinctness of each state on one bit, passing under
`scripts/refine test`.

## How it ends

Check it with the exact tests for what it touches, close it by the
checklist in docs/process.md, commit it complete on its branch, then
gate it (`item.py gate`), promote it (`item.py promote`) and finish it (`item.py finish`).
End with one message in the report form (.agents/skills/change/report.md),
and write the same text to /home/jan/src/Landin-GUI/.git/items/R3.30/report.md before you
finish the item (finish keeps that directory under items/done/): whoever
runs the roadmap may be a later session than the one that started you, and
reads it there.  That file is yours alone to write.
A decision that is the maintainer's is a question file, never only a line
in the report: carry on with its default and with everything its answer
cannot change.
