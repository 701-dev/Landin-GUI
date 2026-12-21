# Review: r2-10-unlocked-and-answers

You review r2-10-unlocked-and-answers and change nothing: no edit, no commit, no push.  You
did not write it, and its author's reasoning is not evidence; the tree is.

- Worktree: /Users/jan/src/Landin-GUI-r2-10-unlocked-and-answers, branch r2-10-unlocked-and-answers at 3351c42747932d913567ff86ee7b0e069881f3db
- The change: `git diff main...3351c42747932d913567ff86ee7b0e069881f3db`
- The author's journal and report: /Users/jan/src/Landin-GUI/.git/items/r2-10-unlocked-and-answers

## Diff summary

```text
ROADMAP.md                                |   5 +-
 docs/decisions/D-56.md                    |   7 +-
 roadmap/inputs/2026-12-21-macos-window.md |  47 ++-
 roadmap/questions/Q-52.md                 |   2 +
 roadmap/questions/Q-53.md                 |   2 +
 roadmap/register.md                       |   2 -
 spikes/macos/README.md                    |   5 +-
 spikes/macos/check.swift                  | 136 ++++++--
 spikes/macos/evidence/frame-after.png     | Bin 15213 -> 15356 bytes
 spikes/macos/evidence/frame-full.png      | Bin 15213 -> 15356 bytes
 spikes/macos/evidence/program.log         | 522 ++++++++++++++++--------------
 spikes/macos/evidence/results.json        |  53 +--
 spikes/macos/evidence/window.png          | Bin 8987 -> 121096 bytes
 13 files changed, 458 insertions(+), 323 deletions(-)
```

## What was asked


Record Q-52 and Q-53 answers and run spikes/macos/check.sh unlocked on mac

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

    python3 scripts/item.py review r2-10-unlocked-and-answers --commit 3351c4274793 --by YOU --pass --findings FILE
    python3 scripts/item.py review r2-10-unlocked-and-answers --commit 3351c4274793 --by YOU --fail --findings FILE

The findings file may be anywhere; the tool keeps a copy with the item.
The commit named is the one you were briefed on: if the branch has moved
since, the tool refuses the verdict and you review the new head.
Pass only a change you would promote as it stands.  A finding that need
not hold up the promotion is still written down.
