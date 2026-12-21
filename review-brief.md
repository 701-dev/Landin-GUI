# Review: R3.30

You review R3.30 and change nothing: no edit, no commit, no push.  You
did not write it, and its author's reasoning is not evidence; the tree is.

- Worktree: /home/jan/src/Landin-GUI-r3-30, branch r3-30 at 72925feee390c49010320d0485d0c47f01ba42d7
- The change: `git diff main...72925feee390c49010320d0485d0c47f01ba42d7`
- The author's journal and report: /home/jan/src/Landin-GUI/.git/items/R3.30

## Diff summary

```text
AGENTS.md                  |   7 +-
 README.md                  |   7 +-
 ROADMAP.md                 |  10 +-
 SPEC.md                    | 170 ++++++++++++++++++++++
 docs/capabilities.md       |  38 ++++-
 docs/decisions.md          |   5 +
 docs/decisions/D-116.md    |  26 ++++
 docs/decisions/D-117.md    |  28 ++++
 docs/decisions/D-118.md    |  24 +++
 docs/decisions/D-119.md    |  26 ++++
 docs/decisions/D-120.md    |  30 ++++
 frame/frame.ldn            |   8 +
 layout/layout.ldn          | 243 +++++++++++++++++++++++++++++++
 layout/layout_test.ldn     | 179 +++++++++++++++++++++++
 measure/measure.ldn        |  72 +++++++++
 measure/measure_test.ldn   | 123 ++++++++++++++++
 roadmap/questions/Q-112.md |  33 +++++
 roadmap/register.md        |   2 +
 roadmap/register/SR-114.md |  14 ++
 theme/theme.ldn            | 345 ++++++++++++++++++++++++++++++++++++++++++++
 theme/theme_test.ldn       | 353 +++++++++++++++++++++++++++++++++++++++++++++
 21 files changed, 1733 insertions(+), 10 deletions(-)
```

## What was asked


### R3.30 — Layout, text-measure boundary and theme tokens


Status: complete
Depends on: R3.10

Specify in `SPEC.md` and implement bounded layout: alignment to the
logical start and end, a hook for mirroring in right-to-left text,
reflow, and clipping with an explicit overflow status. Add the
interface through which the caller measures text (D-8), stubbed in
headless tests, and the two sets of theme tokens: the `panel`'s, whose
1-bit state table gives each state a channel of its own, and the
`host`'s, neutral grey, accent and highlight after System 7, Mac OS 8
and BeOS. The input's sections "Sizes are tokens, not numbers", "The
panel's 1-bit state table", "Layout and appearance", "Theme and chrome"
and "Overflow and truncation" bear on it.
Exit evidence: `SPEC.md` rules and headless tests that pin layout,
overflow reporting, the stubbed text measure, the `host` tokens'
contrast and the distinctness of each state on one bit, passing under
`scripts/refine test`.

Done: modules `layout` (logical alignment, mirroring for right-to-left,
reflow, per-item clipping and an overflow report over caller storage),
`measure` (the caller's text measure, elision at the platform's
boundaries) and `theme` (colour and size tokens, the `host` palette at
WCAG AA, the `panel`'s one-channel-per-state table and drawing); twelve
states in `frame`. `SPEC.md` [0400] to [0540], D-116 to D-120; six,
three and five cases in `layout_test`, `measure_test`, `theme_test`.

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

    python3 scripts/item.py review R3.30 --commit 72925feee390 --by YOU --pass --findings FILE
    python3 scripts/item.py review R3.30 --commit 72925feee390 --by YOU --fail --findings FILE

The findings file may be anywhere; the tool keeps a copy with the item.
The commit named is the one you were briefed on: if the branch has moved
since, the tool refuses the verdict and you review the new head.
Pass only a change you would promote as it stands.  A finding that need
not hold up the promotion is still written down.
