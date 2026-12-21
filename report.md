RESULT: done
  R1.20 is on main at 5c4ac86 (pushed to origin): the gate builds, lints and tests the product with the `refine` 0.2.15 that `flake.nix` pins, both locally and on GitHub Actions.

EVIDENCE:
  - Local gate passed on 5c4ac86 (tree 95cc5f2c8eed), all five commands: scripts/py check.py; scripts/py -m unittest discover -s scripts/tests (56 tests); scripts/refine fmt --check .; scripts/refine build; scripts/refine test (6 tests). Log: /home/jan/src/Landin-GUI/.git/items/R1.20/runs/gate-5c4ac86db6d5-1.log. The host has neither python3 nor refine on PATH.
  - Actions run 50840802846 on main at 5c4ac86 passed, and so did run 50840256671 on r1-20 at the same commit. The runner took refine through scripts/refine and nix develop.
  - Review passed, by codex/gpt-6.3-astra at medium effort, on 5c4ac86. Its findings are kept with the item.
  - D-16 is the wrapper rule, pinned by scripts/tests/test_gate.py (5 tests). check.py passes and prints no `still the template's` note.

NOT DONE:
  - Two low review findings are left open, since fixing them would need another commit and review: README.md's Nix line does not say that x86_64-darwin gets no pinned compiler (Landin publishes none), and the Done paragraph does not name the fix that silences nix's dirty-tree warning (it is in the commit message).
  - Tested on Linux x86-64 only, locally and in CI.
  - A gate run on 42b25f1 was stopped before it recorded anything, when main moved.

STATE:
  /home/jan/src/Landin-GUI/.git/items/R1.20. The worktree is removed by finish. The reviewer agent is archived. I can be archived.

FRICTION:
  - The gate runs commands from whatever shell started item.py, so a bare python3 or refine fails on a host without them. Fixed with the wrappers (D-16).
  - nix develop printed "Git tree is dirty" on every scripts/py call and into gate logs. Fixed with --option warn-dirty false; the template could take this fix too.
  - Actions warns that actions/checkout@v4 and setup-python@v5 target the deprecated Node 20. No row filed; it comes from the template's workflow.

NEEDS MAINTAINER:
  nothing
