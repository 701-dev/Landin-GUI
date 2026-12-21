# Review: R1.20

You review R1.20 and change nothing: no edit, no commit, no push.  You
did not write it, and its author's reasoning is not evidence; the tree is.

- Worktree: /home/jan/src/Landin-GUI-r1-20, branch r1-20 at 5c4ac86db6d5dca2d4135e6e904ba3b9bdfe392a
- The change: `git diff main...5c4ac86db6d5dca2d4135e6e904ba3b9bdfe392a`
- The author's journal and report: /home/jan/src/Landin-GUI/.git/items/R1.20

## Diff summary

```text
.github/workflows/gate.yml |  3 ++
 AGENTS.md                  | 14 ++++++++-
 README.md                  |  3 ++
 ROADMAP.md                 | 13 +++++++-
 docs/capabilities.md       |  4 +++
 docs/decisions.md          |  1 +
 docs/decisions/D-16.md     | 31 +++++++++++++++++++
 flake.lock                 | 60 ++++++++++++++++++++++++++++++++++++-
 flake.nix                  | 29 +++++++++++++-----
 handoff.md                 |  7 +++--
 process.toml               | 13 ++++++--
 scripts/py                 |  2 +-
 scripts/refine             | 18 +++++++++++
 scripts/tests/test_gate.py | 75 ++++++++++++++++++++++++++++++++++++++++++++++
 14 files changed, 257 insertions(+), 16 deletions(-)
```

## What was asked


### R1.20 — The product's own gate


Status: complete
Depends on: R1.10

The product's build, tests and lints join `process.toml`'s gate commands
beside the process's own tests, `AGENTS.md` lists them and how to select
one test, and the pinned environment in `flake.nix` provides what they
need. Where a CI host runs the project's workflow, it runs the same
commands; the workflow file alone, with no host running it, is not CI. Q-1 decides
whether the project starts in batches, and SR-1 says what a remote gate
would need.
Exit evidence: a gate run, recorded by `item.py gate`, that builds and
tests the product, with no `still the template's` note left; and, where
a CI host runs the workflow, that run passing on the same commit.

Done: `flake.nix` takes Landin's flake as an input, which pins the
published `refine` 0.2.15 by `flake.lock`. `process.toml`'s gate adds
`refine fmt --check .`, `refine build` and `refine test`, each through
`scripts/refine`, which takes the compiler from `PATH` or the pinned
environment (D-16, pinned by `scripts/tests/test_gate.py`); the Python
commands go through `scripts/py`, so the gate runs where neither tool is
on `PATH`. `AGENTS.md` lists the commands and how to select one test,
with no `still the template's` note left. The workflow installs Nix for
the compiler. Evidence: `item.py gate R1.20`'s run, and GitHub Actions'
run of the workflow on the promoted commit.

## What to judge

1. Does the change do what the item asks, and is its exit evidence real:
   do the tests named exist, and do they test the claim?
2. Is it correct: read the changed code for defects, the changed prose
   against what it describes.
3. What did the author not run or not say?  Run what you need to check a
   claim, and say what you ran and its scope.
4. Does it keep the project's rules: AGENTS.md, the decisions it touches,
   docs/process.md's closing checklist?

## How it ends

Write your findings to a file, most serious first, each with the file and
line, what is wrong and how you know.  Then record the verdict, which is
the whole of your authority here:

    python3 scripts/item.py review R1.20 --commit 5c4ac86db6d5 --by YOU --pass --findings FILE
    python3 scripts/item.py review R1.20 --commit 5c4ac86db6d5 --by YOU --fail --findings FILE

The findings file may be anywhere; the tool keeps a copy with the item.
The commit named is the one you were briefed on: if the branch has moved
since, the tool refuses the verdict and you review the new head.
Pass only a change you would promote as it stands.  A finding that need
not hold up the promotion is still written down.
