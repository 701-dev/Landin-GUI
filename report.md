RESULT: done
  The R1 gate is claimed in ROADMAP.md, the answers to Q-32 and Q-33 are recorded, and roadmap/register.md is regenerated. All of it is on main at 45a12e785174.

EVIDENCE:
  - Commit 45a12e785174 on r1-gate-and-answers, promoted: main is at 45a12e785174.
  - ROADMAP.md, under `### R1 gate`: `Claimed: 5c4ac86db6d5 (2026-12-21)`.
  - roadmap/questions/Q-32.md and Q-33.md each end with `**Answer (2026-12-21, the maintainer):** 1. ...`, worded as the brief gave it.
  - `scripts/py check.py --generate` rewrote roadmap/register.md: Q-32 and Q-33 left the open-questions table, and Q-1 is the only open question left.
  - `scripts/py check.py`: every check passed (scope: all document invariants).
  - Gate passed on 45a12e785174 (tree ba6976089ffe). Log: /home/jan/src/Landin-GUI/.git/items/r1-gate-and-answers/runs/gate-45a12e785174-1.log
  - No review was needed: review.level is "marked", and the change touches no `always` path and no item marked `Review: required`.

NOT DONE:
  Nothing the brief asked for is left undone. I ran no product commands myself; the gate ran them.

STATE:
  The state and journal are in /home/jan/src/Landin-GUI/.git/items/r1-gate-and-answers. `item.py finish` removes the worktree and branch. This agent can be archived.

FRICTION:
  - The roadmap manager's message reached this session as an empty marker, without its text. The brief was enough to do the work.

NEEDS MAINTAINER:
  nothing
