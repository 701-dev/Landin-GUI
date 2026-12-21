RESULT: done
  R2.10 is complete on main at 57015f5 (pushed): `spikes/macos/` holds a Landin-only macOS window program, a Swift checker and runnable cases, the input file is in, D-56 decides "Landin alone, no shim", and the R2 gate is claimed.

EVIDENCE:
  - Gate passed on 57015f533bac (tree bf2b601d8e86), log .git/items/R2.10/runs/gate-57015f533bac-3.log; note on main: `git notes --ref=gate show 57015f5`.
  - Review by codex/gpt-6.3-astra, effort medium, full-access: failed 19ce8c1 (six findings, all fixed), passed 475eaff, passed 57015f5 (reviews/1-3.md).
  - `spikes/macos/check.sh` on mac, screen locked: worked: window, software image (651/651 exact, 117/117 squares on screen), CoreText rtl run 7–11 drawn, keys, dead key â, field-room refusals. Exits 1 on the three below. Evidence: spikes/macos/evidence/results.json.
  - `spikes/macos/cases/run.sh`: five refusals as recorded (L0509, L0103, L0347, L0335, L0702).

NOT DONE:
  - Pointer, Japanese composition and the AX tree read from outside: not checked, because mac's screen was locked (secure input; AX sees no window of any process). `check.sh` checks them in an unlocked session.
  - VoiceOver never spoke. Unmark refusal checked only by reading the code.

STATE:
  Item state: /Users/jan/src/Landin-GUI/.git/items/done/R2.10 after finish. Worktree and branch removed by finish. Reviewer agent archived. Can be archived.

FRICTION:
  - scripts/refine silently used Homebrew refine 0.2.13 from PATH; brew upgraded to 0.2.15 (SR-54).
  - `refine fmt --check .` stops at a deliberately unparsable case; kept as `.refused`.
  - L0335 refuses a mut module address written before use (case; Q-53).

NEEDS MAINTAINER:
  - Q-52: unlock mac and run `spikes/macos/check.sh`, or accept the three parts unchecked? Recommend unlocking (15 s). Default taken: closed with them marked unchecked. Nothing waits.
  - Q-53: ask Landin for framework linking, C data imports and the L0335 fix? Recommend all three. Default: dlopen/dlsym workarounds stay in spikes/macos. Nothing in R2 waits.
