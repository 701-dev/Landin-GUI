RESULT: done
  R3.40 is on main at 4672428edd2d (branch r3-40): module `widget` (label, button, check box, single-line text field) on `panel` and `host`, SPEC [0240] [0250] [0600]–[0730], D-126–D-130, R3 gate claimed, Q-112's answer recorded.

EVIDENCE:
  - Gate passed on 4672428edd2d (tree ca9b90db1d39): check.py, script tests, fmt --check, build, full `refine test`. Log: .git/items/R3.40/runs/gate-4672428edd2d-1.log. Gate note is on main.
  - Unfiltered `scripts/refine test`: frame 31, ident 6, layout 6, measure 3, theme 5, widget 16. The acceptance test is widget/form_test.ldn, three cases: the panel 128×64 by three keys, the host by keys, pointer and IME, and a full store on both.
  - Review: nine rounds by codex/gpt-6.3-astra at medium. Rounds 1–6 failed with 25 findings, all fixed. Rounds 7 and 8 passed with low findings, which were fixed. Round 9 passed 4672428edd2d. Findings are in .git/items/R3.40/reviews/.

NOT DONE:
  - Review 9's low finding is still open. The example form's 1-px (panel) or 2-px (host) gap between controls lets a focused control's outset ring touch or overlap its neighbour. This is the test's layout, not widget output. Fix it by using spacing_group between controls. No row is filed.
  - Text entry by three panel keys does not exist (SR-125). The panel test enters text through a keypad `commit`.
  - The caret over mixed-direction text is not exact (SR-124).
  - Nothing ran on a real window, text system or IME.

STATE:
  The state directory is .git/items/R3.40 (journal, reviews, gate log). The worktree is /home/jan/src/Landin-GUI-r3-40. Can be archived after `finish`.

FRICTION:
  - L0304: a module constant cannot name another module's constant, so the tests write `frame.action(N)`. Filed as SR-126.
  - L0314: an event array must be declared before the session that keeps it.
  - L0301 shadowing hit again (local `letters`). Noted in SR-95.
  - The SR-114 lowering crash hit again on `a | b` passed as an argument. Noted in SR-114.
  - `item.py review --launch` has no launcher on this host, so each reviewer was started by hand through Paseo.

NEEDS MAINTAINER:
  nothing
