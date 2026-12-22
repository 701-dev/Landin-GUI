RESULT: done
  ROADMAP.md now has Phase R4: R4.10 drawing contract (Review: required), R4.20 software renderers, R4.30 macOS host, R4.40 browser host, and the R4 gate. Two questions (Q-132, Q-133) were added with it. All of this is on main at 846cfd5dc0ee.

EVIDENCE:
  - Commit 846cfd5dc0ee on add-phase-r4, promoted to main.
  - `item.py gate add-phase-r4` passed on 846cfd5dc0ee (tree dc3602c3d0fd). Log: .git/items/add-phase-r4/runs/gate-846cfd5dc0ee-1.log. The gate ran the full command set: check.py, the script tests, and refine fmt/build/test.
  - `scripts/py check.py`: every check passed. register.md was regenerated.

NOT DONE:
  - No product code. The brief asked for roadmap text only.
  - Released Landin 0.2.15 has no window provider, no core/graphics, no framework linking and no wasm32 imports. So R4.20, R4.30 and R4.40 are blocked on Q-133 and Q-132, both of which default to waiting. R4.10 is the next item to start.
  - R4.40 depends on R4.10 only: per D-36 the canvas replays the drawing list itself.
  - The roadmap does not cite Landin's own item ids, because those are outside this roadmap.

STATE:
  - Journal and report: .git/items/add-phase-r4 (done/ after finish).
  - SR-94 and SR-124 are scheduled on R4.30, SR-34 on R4.40.
  - Nothing is running. Can be archived.

FRICTION:
  - The host has no `python3`, while AGENTS.md and the skill write `python3 ...` throughout. Only `scripts/py` worked here. It is noted in AGENTS.md's first command line but is easy to miss.
  - `item.py status` said "no item ready to start" before promotion. It apparently reads main's ROADMAP.md, not the worktree's.

NEEDS MAINTAINER:
  - roadmap/questions/Q-132.md: May the macOS and browser hosts open their window or canvas themselves before Landin ships a window provider, framework linking and wasm32 imports?
    - Recommendation: 1, wait.
    - Default: R4.30 and R4.40 stay blocked.
    - Waiting on it: R4.30, R4.40 and the R4 gate.
  - roadmap/questions/Q-133.md: May R4.20 rasterize the list itself before Landin ships a graphics module?
    - Recommendation: 1, rasterize in the library: a small axis-aligned rasterizer, RGBA8 and one bit.
    - Default: R4.20 blocked.
    - Waiting on it: R4.20 and, through it, R4.30.
  - Both questions are also in the inbox as aq-68 and aq-69.
