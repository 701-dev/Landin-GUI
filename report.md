RESULT: done
  The maintainer's answers to Q-132 and Q-133 are recorded, R4.20, R4.30 and R4.40 now say they wait for Landin releases, and the register is regenerated. All of it is on main as a09e7ab.

EVIDENCE:
  - a09e7ab (branch record-q132-q133, promoted, main = a09e7ab) has these changes:
    - The answers are in roadmap/questions/Q-132.md and Q-133.md, word for word and dated 2026-12-22.
    - In ROADMAP.md, the R4 intro and the three Blocked because: lines changed:
      - R4.20 waits for the graphics module and the small-display one-bit strips.
      - R4.30 waits for the window provider and framework linking.
      - R4.40 waits for wasm32 imports and exports.
    - roadmap/register.md no longer lists either question as open.
  - `scripts/py check.py --generate` then `scripts/py check.py`: every check passed (whole document check).
  - Gate passed on a09e7ab1cc68: .git/items/record-q132-q133/runs/gate-a09e7ab1cc68-1.log
  - No new decision: both answers apply D-12 (drawing and windows come from Landin's library). I noted this in the journal.

NOT DONE:
  - Outside the brief: I reworded one sentence in R4.20's body. It said each renderer "draws fills, strokes and clips itself", which contradicts option 2. It now says Landin's graphics module draws them. R4.20's exit evidence is unchanged and needs rethinking when the item unblocks.
  - No product code was touched, and no tests were run beyond the gate.

STATE:
  - Journal: /home/jan/src/Landin-GUI/.git/items/record-q132-q133
  - Worktree: /home/jan/src/Landin-GUI-record-q132-q133. finish is run after this report.
  - Can be archived.

FRICTION:
  - python3 is not on PATH in this shell. AGENTS.md's command list leads with python3, but scripts/py is what works. No row filed: AGENTS.md already names scripts/py.

NEEDS MAINTAINER:
  - Your question in Q-133's answer, "Does Landin have it planned for R33?": yes. In Landin's ROADMAP (46d44b3d4):
    - R33.150 Graphics is complete (core/graphics, RGBA8, strips) but in no release; refine 0.2.15 lacks it.
    - The one-bit strips are R33.345 Small displays, still planned.
    - The window provider is R33.340, still planned.
    R4.20 therefore waits for a release that has R33.150 and R33.345.
