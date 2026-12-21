RESULT: done
  R3.20 is on main at 1d7fca39326c: focus in two tiers, key and encoder navigation, repair and modals, in `frame/focus.ldn`, pinned by SPEC.md [0300] to [0370] and D-106 to D-109.

EVIDENCE:
  Gate passed on 1d7fca39326c (the merge with R3.30's main), tree db83feaed8a2: check.py, script tests (56), refine fmt --check, build, test (49: frame 29, ident 6, layout 6, measure 3, theme 5). Log: items/R3.20/runs/gate-1d7fca39326c-2.log. Earlier gate on 2870087eee7f before the merge.
  Review (codex/gpt-6.3-astra, medium): FAIL on f756c25 (5 findings), FAIL on f6b6cec (1 finding), PASS on 2870087; a fresh reviewer passed the merged tree 1d7fca3. Every fix has a regression test that fails on the commit before it.
  frame/focus_test.ldn: 14 cases (traversal, roving composite, panel encoder, repair on disappearance and on disabling, active child, modal gating, full store, regressions).

NOT DONE:
  Left unapplied: the merged-tree reviewer's non-blocking note that SPEC [0350] should point to the full-store case, where a requested item's composite takes focus but keeps no active child. The code already follows [0300] and [0170].
  Not covered: accessibility "active descendant" in the snapshot nodes (that is R3.40's or SR-94's), and Enter or default-button profiles per platform.
  Tests have run only on Linux x86-64.

STATE:
  items/R3.20 (journal, reviews, gate logs); worktree /home/jan/src/Landin-GUI-r3-20 until finish. Can be archived after finish.

FRICTION:
  `item.py review --launch` does nothing on epycmicro: `[launch] review` is not set in process.local.toml, so I started the reviewer by hand through Paseo.
  Landin: `from` is a keyword; each file of a module needs its own imports; a helper that passes `events` to `start` needs `escaping into s`. The compiler's messages said all of this clearly. No row filed.

NEEDS MAINTAINER:
  nothing
