RESULT: done
  `ROADMAP.md` now has Phase R3, "The headless core and first widgets": R3.10 to R3.40, all planned, and the R3 gate. It is on main at 981d958.

EVIDENCE:
  - Commit 981d958 on add-phase-r3, promoted fast-forward to main.
  - Gate passed on 981d958 (tree a2196ca3ae0c). It ran check.py, the script tests, fmt --check, build and the full test suite. Log: .git/items/add-phase-r3/runs/gate-981d95887df5-1.log. Note: `git notes --ref=gate show 981d958`.
  - `scripts/py check.py`: every check passed (full run, after the edit).
  - `item.py status` after promotion names R3.10 as the next roadmap item.
  - Each item names the exact section headings of `roadmap/inputs/2026-12-21-literature-design-input.md` that bear on it.

NOT DONE:
  - No review: `item.py resume` gave gate as the next step and no item line says `Review: required`.
  - Wording: the brief's bullet points are written as the roadmap's prose. The host theme says "System 7, Mac OS 8 and BeOS" where the brief had "System 7/8 and BeOS".
  - The R3 gate mentions R4, which does not exist yet.

STATE:
  - Journal and runs: /home/jan/src/Landin-GUI/.git/items/add-phase-r3.
  - `item.py finish add-phase-r3` removes the worktree and branch.
  - Can be archived after finish.

FRICTION:
  - Before promotion, `item.py status` reads main's ROADMAP. It says "no item ready to start" until the change lands, so the brief's check that R3.10 is current can only pass after promotion. Noted in the journal; no row filed.

NEEDS MAINTAINER:
  nothing
