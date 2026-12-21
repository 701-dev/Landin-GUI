# Review: literature-design-input

You review literature-design-input and change nothing: no edit, no commit, no push.  You
did not write it, and its author's reasoning is not evidence; the tree is.

- Worktree: /home/jan/src/Landin-GUI-literature-design-input, branch literature-design-input at aec9ac62870f944d1bbf5a5209ea4a4c63d98980
- The change: `git diff main...aec9ac62870f944d1bbf5a5209ea4a4c63d98980`
- The author's journal and report: /home/jan/src/Landin-GUI/.git/items/literature-design-input

## Diff summary

```text
.../inputs/2026-12-21-literature-design-input.md   | 467 +++++++++++++++++++++
 1 file changed, 467 insertions(+)
```

## What was asked


Capture reviewed literature design input in roadmap/inputs/2026-12-21-literature-design-input.md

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

    python3 scripts/item.py review literature-design-input --commit aec9ac62870f --by YOU --pass --findings FILE
    python3 scripts/item.py review literature-design-input --commit aec9ac62870f --by YOU --fail --findings FILE

The findings file may be anywhere; the tool keeps a copy with the item.
The commit named is the one you were briefed on: if the branch has moved
since, the tool refuses the verdict and you review the new head.
Pass only a change you would promote as it stands.  A finding that need
not hold up the promotion is still written down.
