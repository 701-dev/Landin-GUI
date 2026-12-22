# Review: R4.10

You review R4.10 and change nothing: no edit, no commit, no push.  You
did not write it, and its author's reasoning is not evidence; the tree is.

- Worktree: /home/jan/src/Landin-GUI-r4-10, branch r4-10 at fe9c2f828ebb69c38f977a96611aaa19c1bf9a9f
- The change: `git diff main...fe9c2f828ebb69c38f977a96611aaa19c1bf9a9f`
- The author's journal and report: /home/jan/src/Landin-GUI/.git/items/R4.10

## Diff summary

```text
AGENTS.md                 |   7 +-
 README.md                 |   8 +-
 ROADMAP.md                |  12 +-
 SPEC.md                   | 140 +++++++++++-
 display/display.ldn       | 531 ++++++++++++++++++++++++++++++++++++++++++++++
 display/display_test.ldn  | 314 +++++++++++++++++++++++++++
 docs/capabilities.md      |  34 ++-
 docs/decisions.md         |   4 +
 docs/decisions/D-146.md   |  29 +++
 docs/decisions/D-147.md   |  30 +++
 docs/decisions/D-148.md   |  21 ++
 docs/decisions/D-149.md   |  30 +++
 frame/frame.ldn           | 188 +++++++++++++---
 frame/frame_test.ldn      | 109 ++++++++--
 roadmap/register/SR-95.md |  10 +-
 theme/theme.ldn           |   8 +-
 theme/theme_test.ldn      |  11 +-
 widget/field.ldn          |  16 +-
 widget/form_test.ldn      |   5 +-
 widget/picture_test.ldn   | 358 +++++++++++++++++++++++++++++++
 widget/widget.ldn         |  30 +--
 widget/widget_test.ldn    |  36 ++--
 22 files changed, 1811 insertions(+), 120 deletions(-)
```

## What was asked


### R4.10 — A backend-agnostic drawing contract, clipping, damage and strips


Status: complete
Depends on: R3.40
Review: required

Specify in `SPEC.md` and implement the drawing list as a contract that a
CPU rasterizer, a graphics processor and a vector capture (an SVG or PDF
screenshot) can each replay without losing what the frame meant. Text
stays a semantic run, its bytes, face, direction and box, never glyphs
or pixels, so a vector capture keeps selectable text and each platform
shapes it (D-8). Add strokes, lines and outlines with a width, and clips
that nest within a bound and are refused past it. Coordinates are
logical, with one scale per frame, whole or fractional (D-10), applied
by the backend, and rounding to device pixels is the backend's, by a
stated rule. Over the contract, implement clipping of each command to
its clip and the viewport; damage, the bounded set of rectangles where
two frames' lists differ, matched by widget id (D-7), the whole viewport
when the set does not fit; and strip slicing, the commands that touch a
band of rows, in order. The design input's "Layout and appearance" and
"Overflow and truncation" bear on it.
Exit evidence: `SPEC.md` rules and headless tests, passing under
`scripts/refine test`, that pin a list replayed at scales 1, 1.5 and 2
with its text still runs, nested clips and their refusal, damage between
two frames of R3.40's form (a focus move, a typed letter, an unchanged
frame giving none, an overflowing set giving the viewport), and the
strips of a 128 by 64 frame whose commands joined are the frame's.

Done: module `display`: a picture (commands, lettering, viewport, one
rational scale) replayed to a caller's painter in pixels by edges, a
half up; clipping to clip and viewport; strips by device rows; damage
matched per widget, command by command, in caller storage or the whole
viewport; copies. `frame` gives each command its clip, nested eight
deep and refused past it, outlines and lines with a width, and runs
with a direction. `SPEC.md` [0800] to [0860]; D-146 to D-149;
`display_test.ldn` six cases, `picture_test.ldn` three,
`test_clips_nest_within_their_bound`.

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

    python3 scripts/item.py review R4.10 --commit fe9c2f828ebb --by YOU --pass --findings FILE
    python3 scripts/item.py review R4.10 --commit fe9c2f828ebb --by YOU --fail --findings FILE

The findings file may be anywhere; the tool keeps a copy with the item.
The commit named is the one you were briefed on: if the branch has moved
since, the tool refuses the verdict and you review the new head.
Pass only a change you would promote as it stands.  A finding that need
not hold up the promotion is still written down.
