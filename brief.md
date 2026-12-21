# Brief: R3.20

You carry R3.20 from here to its report.  Read AGENTS.md, then
the change skill (.agents/skills/change/SKILL.md); this brief is the rest
of what you need, and nothing in another conversation is.

- Worktree: /home/jan/src/Landin-GUI-r3-20  (work only here)
- Branch: r3-20, from a6fa36e216db0a517620de6978be3b6b96f82d00
  Check first: `git merge-base HEAD a6fa36e216db0a517620de6978be3b6b96f82d00` prints that commit.
- Reserved numbers: decisions D-106 to D-115, rows SR-104 to SR-113, questions Q-102 to Q-111;
  `python3 scripts/next_id.py` gives them out.
- Running beside you: nothing.  Coordinate shared ground with its owner.
- State and journal: /home/jan/src/Landin-GUI/.git/items/R3.20
  `python3 scripts/item.py resume R3.20` after any reopen;
  `python3 scripts/item.py note R3.20 TEXT` for every decision and finding as you make it.

## Models

Set the model and effort on every subagent, stream or agent you start;
never let one inherit yours by default.  `python3 scripts/item.py model
ROLE` says what a role runs on here, and `item.py model` lists the roles.
Raise effort one step, never past the cap, only when a result at the
default was wrong or shallow, and say so in your report.

## The work

### R3.20 — Focus, keyboard and panel-encoder routing


Status: active
Depends on: R3.10

Specify in `SPEC.md` and implement focus in two tiers, a `focused_id`
and in each composite an `active_child_id`; deterministic repair when
the focused widget disappears or becomes disabled; input gated by a
modal; and abstract navigation actions that serve both a desktop's
`Tab` and arrows and a panel's three to five keys or rotary encoder. The
input's sections "Focus and keys", "The panel's key model" and "Bounded
interaction state" bear on it.
Exit evidence: `SPEC.md` rules and headless tests that pin focus
traversal, a composite's roving focus and active descendant, repair on
disappearance and on disabling, modal gating and navigation by a panel's
encoder, passing under `scripts/refine test`.

## How it ends

Check it with the exact tests for what it touches, close it by the
checklist in docs/process.md, commit it complete on its branch, then
gate it (`item.py gate`), promote it (`item.py promote`) and finish it (`item.py finish`).
End with one message in the report form (.agents/skills/change/report.md),
and write the same text to /home/jan/src/Landin-GUI/.git/items/R3.20/report.md before you
finish the item (finish keeps that directory under items/done/): whoever
runs the roadmap may be a later session than the one that started you, and
reads it there.  That file is yours alone to write.
A decision that is the maintainer's is a question file, never only a line
in the report: carry on with its default and with everything its answer
cannot change.
