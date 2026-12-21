# Review: R3.20

You review R3.20 and change nothing: no edit, no commit, no push.  You
did not write it, and its author's reasoning is not evidence; the tree is.

- Worktree: /home/jan/src/Landin-GUI-r3-20, branch r3-20 at 1d7fca39326c776e0ae7f9c74c3ebf0acb8d7ac8
- The change: `git diff main...1d7fca39326c776e0ae7f9c74c3ebf0acb8d7ac8`
- The author's journal and report: /home/jan/src/Landin-GUI/.git/items/R3.20

## Diff summary

```text
AGENTS.md               |   7 +-
 README.md               |   7 +-
 ROADMAP.md              |  15 +-
 SPEC.md                 | 163 ++++++++++++-
 docs/capabilities.md    |  29 ++-
 docs/decisions.md       |   4 +
 docs/decisions/D-106.md |  25 ++
 docs/decisions/D-107.md |  27 +++
 docs/decisions/D-108.md |  26 ++
 docs/decisions/D-109.md |  24 ++
 docs/decisions/D-11.md  |   7 +-
 frame/focus.ldn         | 613 ++++++++++++++++++++++++++++++++++++++++++++++++
 frame/focus_test.ldn    | 588 ++++++++++++++++++++++++++++++++++++++++++++++
 frame/frame.ldn         |  96 ++++++--
 14 files changed, 1588 insertions(+), 43 deletions(-)
```

## What was asked


### R3.20 — Focus, keyboard and panel-encoder routing


Status: complete
Depends on: R3.10

Specify in `SPEC.md` and implement focus in two tiers, a `focused_id`
and in each composite an `active_child_id`; deterministic repair when
the focused widget disappears or becomes disabled; input gated by a
modal; and abstract navigation actions that serve both a desktop's
`Tab` and arrows and a panel's three to five keys or rotary encoder. The
input's sections "Focus and keys", "The panel's key model" and "Bounded
interaction state" bear on it.
Exit evidence: `SPEC.md` rules and headless tests that pin focus
traversal, a composite's roving focus and active descendant, repair on
disappearance and on disabling, modal gating and navigation by a panel's
encoder, passing under `scripts/refine test`.

Done: module `frame`, new file `focus.ldn`: widgets declared as a stop,
a composite, an item or none, enabled or not; a focused widget and each
composite's active child; caller key bindings on press or release and
an encoder's `turn` event, taken over the last frame's widgets when a
frame starts, unused actions delivered as deeds; repair to the last
frame's next sibling, else previous, else an ancestor, else the first
stop, for focus and active children; a modal that confines focus, gates
`reachable` and gives focus back. Review fixed stale modal returns, a
former composite's active child, Tab entering a sole stop, early
rebinding, items under stops and unordered neighbours. `SPEC.md` [0300]
to [0370]; D-106 to D-109.
`frame/focus_test.ldn`, fourteen cases.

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

    python3 scripts/item.py review R3.20 --commit 1d7fca39326c --by YOU --pass --findings FILE
    python3 scripts/item.py review R3.20 --commit 1d7fca39326c --by YOU --fail --findings FILE

The findings file may be anywhere; the tool keeps a copy with the item.
The commit named is the one you were briefed on: if the branch has moved
since, the tool refuses the verdict and you review the new head.
Pass only a change you would promote as it stands.  A finding that need
not hold up the promotion is still written down.
