# Review: R2.20

You review R2.20 and change nothing: no edit, no commit, no push.  You
did not write it, and its author's reasoning is not evidence; the tree is.

- Worktree: /home/jan/src/Landin-GUI-r2-20, branch r2-20 at bca120054d257e4b6cf8ab8876e09bb11b86346d
- The change: `git diff main...bca120054d257e4b6cf8ab8876e09bb11b86346d`
- The author's journal and report: /home/jan/src/Landin-GUI/.git/items/R2.20

## Diff summary

```text
ROADMAP.md                                        |  12 +-
 docs/decisions.md                                 |   1 +
 docs/decisions/D-36.md                            |  38 +
 roadmap/inputs/2026-12-21-browser-forms.md        | 105 +++
 roadmap/questions/Q-32.md                         |  44 ++
 roadmap/questions/Q-33.md                         |  43 ++
 roadmap/register.md                               |   3 +
 roadmap/register/SR-34.md                         |  22 +
 spikes/README.md                                  |  13 +
 spikes/browser/.gitignore                         |   2 +
 spikes/browser/README.md                          |  25 +
 spikes/browser/build.sh                           |  12 +
 spikes/browser/check.mjs                          | 293 ++++++++
 spikes/browser/check.sh                           |  14 +
 spikes/browser/core/form.ldn                      | 267 +++++++
 spikes/browser/evidence/canvas-button-focused.png | Bin 0 -> 4362 bytes
 spikes/browser/evidence/canvas-field-focused.png  | Bin 0 -> 4337 bytes
 spikes/browser/evidence/dom-button-focused.png    | Bin 0 -> 4375 bytes
 spikes/browser/evidence/dom-field-focused.png     | Bin 0 -> 4376 bytes
 spikes/browser/evidence/results.json              | 827 ++++++++++++++++++++++
 spikes/browser/landin.package                     |  11 +
 spikes/browser/serve.sh                           |   7 +
 spikes/browser/site/canvas.html                   |  28 +
 spikes/browser/site/canvas.js                     | 107 +++
 spikes/browser/site/dom.html                      |  25 +
 spikes/browser/site/dom.js                        |  57 ++
 spikes/browser/site/form.js                       | 165 +++++
 27 files changed, 2120 insertions(+), 1 deletion(-)
```

## What was asked


### R2.20 — Drawing, text and accessibility in the browser


Status: complete
Depends on: R1.20

Compare two ways to run in the browser on one small form: a button, a
text field and a label with right-to-left text. In the first the library
draws on a canvas, a hidden parallel tree of elements carries
accessibility, and a real input element lies over the focused field. In
the second each widget is an element and the browser draws it. Judge
each on a screen reader's reading of the form, an input method composing
in the field, measuring text and placing a caret in mixed-direction
text, how much of the drawing list (D-14) it can share with other
targets, and the size of what is loaded.
Exit evidence: both forms under `spikes/browser/` with the commands that
build and serve them, an input with the comparison and how each point
was checked, and a decision naming the way the library takes.

Done: `spikes/browser/` holds both forms over one Landin core for
freestanding wasm32, its own package so the library's build skips it,
with `build.sh`, `serve.sh` and `check.sh`, which drives both in headless
Chromium 158 into `evidence/results.json`. The input
`roadmap/inputs/2026-12-21-browser-forms.md` compares them: in Chromium's
tree role, name, value and focus agree, as do composition and carets; canvas
prefixes misplace the caret in Hebrew; the elements way paints none of
the drawing list. D-36 takes the canvas way. Q-32 asks for wasm32
imports, Q-33 and SR-34 hold the real reader.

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

    python3 scripts/item.py review R2.20 --commit bca120054d25 --by YOU --pass --findings FILE
    python3 scripts/item.py review R2.20 --commit bca120054d25 --by YOU --fail --findings FILE

The findings file may be anywhere; the tool keeps a copy with the item.
The commit named is the one you were briefed on: if the branch has moved
since, the tool refuses the verdict and you review the new head.
Pass only a change you would promote as it stands.  A finding that need
not hold up the promotion is still written down.
