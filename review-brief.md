# Review: R2.10

You review R2.10 and change nothing: no edit, no commit, no push.  You
did not write it, and its author's reasoning is not evidence; the tree is.

- Worktree: /Users/jan/src/Landin-GUI-r2-10, branch r2-10 at 57015f533bac65b1300cb55d67092ef7431c8446
- The change: `git diff main...57015f533bac65b1300cb55d67092ef7431c8446`
- The author's journal and report: /Users/jan/src/Landin-GUI/.git/items/R2.10

## Diff summary

```text
ROADMAP.md                                         |  17 +-
 docs/decisions.md                                  |   1 +
 docs/decisions/D-56.md                             |  40 ++
 roadmap/inputs/2026-12-21-macos-window.md          | 123 ++++
 roadmap/questions/Q-32.md                          |   2 +
 roadmap/questions/Q-33.md                          |   2 +
 roadmap/questions/Q-52.md                          |  42 ++
 roadmap/questions/Q-53.md                          |  52 ++
 roadmap/register.md                                |   5 +-
 roadmap/register/SR-54.md                          |  21 +
 spikes/README.md                                   |   2 +
 spikes/macos/.gitignore                            |   1 +
 spikes/macos/README.md                             |  39 ++
 spikes/macos/build.sh                              |  10 +
 spikes/macos/cases/data_symbol.refused             |  12 +
 spikes/macos/cases/framework.ldn                   |  12 +
 spikes/macos/cases/msgsend_signatures.ldn          |  14 +
 spikes/macos/cases/package_framework/case.ldn      |   3 +
 .../macos/cases/package_framework/landin.package   |   7 +
 spikes/macos/cases/run.sh                          |  40 ++
 spikes/macos/cases/zero_address.ldn                |  15 +
 spikes/macos/check.sh                              |  16 +
 spikes/macos/check.swift                           | 568 ++++++++++++++++
 spikes/macos/evidence/frame-after.png              | Bin 0 -> 15213 bytes
 spikes/macos/evidence/frame-full.png               | Bin 0 -> 15213 bytes
 spikes/macos/evidence/frame.png                    | Bin 0 -> 13421 bytes
 spikes/macos/evidence/program.log                  | 754 +++++++++++++++++++++
 spikes/macos/evidence/results.json                 | 115 ++++
 spikes/macos/evidence/window.png                   | Bin 0 -> 8987 bytes
 spikes/macos/landin.package                        |   6 +
 spikes/macos/window/frame.ldn                      | 290 ++++++++
 spikes/macos/window/input.ldn                      | 112 +++
 spikes/macos/window/main.ldn                       | 151 +++++
 spikes/macos/window/runtime.ldn                    | 153 +++++
 spikes/macos/window/window.ldn                     | 248 +++++++
 35 files changed, 2869 insertions(+), 4 deletions(-)
```

## What was asked


### R2.10 — A window on macOS, driven from Landin


Status: complete
Depends on: R1.20

Find out whether the macOS layer can be written in Landin alone. A Landin
program reaches AppKit through the Objective-C runtime over the C
boundary, opens a window while AppKit owns the loop, shows a software
image, receives keys and a pointer, lays out and draws one line of text
with CoreText including a right-to-left run, takes composed text from an
input method, and offers one button with a name to VoiceOver. It runs on
the maintainer's Mac. Record what Landin's C boundary, linking of
frameworks and package build lacked, with a runnable case for each.
Exit evidence: the program and its build command under `spikes/macos/`,
an input that says for each of the six parts whether it worked and how
it was checked, and a decision on whether the layer is Landin alone or
needs a shim in C or Objective-C.

Done: `spikes/macos/` holds the program, Landin alone over libobjc and
AppKit loaded by `dlopen`, its own package, with `build.sh` and
`check.sh`, whose Swift checker drives it into `evidence/results.json`.
The input `roadmap/inputs/2026-12-21-macos-window.md` gives the six
parts: window, image, CoreText's rtl run, keys and dead-key composition
worked; pointer, Japanese input and the button's tree went unchecked on
a locked screen (Q-52). `cases/run.sh` holds what Landin lacked (Q-53).
D-56: no shim. SR-54: stale `refine` on PATH.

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

    python3 scripts/item.py review R2.10 --commit 57015f533bac --by YOU --pass --findings FILE
    python3 scripts/item.py review R2.10 --commit 57015f533bac --by YOU --fail --findings FILE

The findings file may be anywhere; the tool keeps a copy with the item.
The commit named is the one you were briefed on: if the branch has moved
since, the tool refuses the verdict and you review the new head.
Pass only a change you would promote as it stands.  A finding that need
not hold up the promotion is still written down.
