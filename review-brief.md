# Review: R3.10

You review R3.10 and change nothing: no edit, no commit, no push.  You
did not write it, and its author's reasoning is not evidence; the tree is.

- Worktree: /home/jan/src/Landin-GUI-r3-10, branch r3-10 at a6fa36e216db0a517620de6978be3b6b96f82d00
- The change: `git diff main...a6fa36e216db0a517620de6978be3b6b96f82d00`
- The author's journal and report: /home/jan/src/Landin-GUI/.git/items/R3.10

## Diff summary

```text
AGENTS.md                 |   5 +-
 README.md                 |   5 +-
 ROADMAP.md                |  12 +-
 SPEC.md                   | 140 ++++++++++++
 docs/capabilities.md      |  23 +-
 docs/decisions.md         |   4 +
 docs/decisions/D-13.md    |   5 +-
 docs/decisions/D-96.md    |  25 +++
 docs/decisions/D-97.md    |  22 ++
 docs/decisions/D-98.md    |  19 ++
 docs/decisions/D-99.md    |  21 ++
 frame/frame.ldn           | 490 +++++++++++++++++++++++++++++++++++++++++
 frame/frame_test.ldn      | 541 ++++++++++++++++++++++++++++++++++++++++++++++
 roadmap/register.md       |   2 +
 roadmap/register/SR-94.md |  23 ++
 roadmap/register/SR-95.md |  24 ++
 16 files changed, 1351 insertions(+), 10 deletions(-)
```

## What was asked


### R3.10 — Frame step, bounded state store and output lists


Status: complete
Depends on: R2.10, R2.20

Specify in `SPEC.md` and implement the frame's lifecycle. The caller
supplies a bounded frame arena and a bounded persistent state store
keyed by id, with rules for admission, refusal when it is full,
retirement, and the parent and order of each focusable widget kept for
focus repair. A frame takes the input events and the frame's time, and
gives bounded output lists: the drawing commands, the requests (a
`wake_at` time, the input method's, focus) and a bounded accessibility
snapshot that survives the reset of the frame arena. The input's
sections "Bounded interaction state", "Time is an input, a wake request
an output" and "Accessibility within a budget" bear on it.
Exit evidence: `SPEC.md` rules and the tests that pin the lifecycle,
refusal when storage is exhausted, retirement and the snapshot's
survival, passing under `scripts/refine test`.

Done: module `frame`: a session over caller storage, a store keyed by
id that admits, refuses when full without evicting and retires after
`linger` absent frames, keeping each focusable widget's parent and
position; a frame arena of widgets and drawing commands; requests for a
wake time, composition and focus; a report of every refusal; and a
double-buffered accessibility snapshot. `SPEC.md` [0100] to [0230],
D-96 to D-99, D-13 now pinned; `frame/frame_test.ldn`, fifteen cases.
SR-94 holds change notifications, announcements and stale actions;
SR-95 a compiler diagnostic.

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

    python3 scripts/item.py review R3.10 --commit a6fa36e216db --by YOU --pass --findings FILE
    python3 scripts/item.py review R3.10 --commit a6fa36e216db --by YOU --fail --findings FILE

The findings file may be anywhere; the tool keeps a copy with the item.
The commit named is the one you were briefed on: if the branch has moved
since, the tool refuses the verdict and you review the new head.
Pass only a change you would promote as it stands.  A finding that need
not hold up the promotion is still written down.
