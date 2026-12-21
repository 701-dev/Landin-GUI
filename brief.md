# Brief: R2.10

You carry R2.10 from here to its report.  Read AGENTS.md, then
the change skill (.agents/skills/change/SKILL.md); this brief is the rest
of what you need, and nothing in another conversation is.

- Worktree: /Users/jan/src/Landin-GUI-r2-10  (work only here)
- Branch: r2-10, from bca120054d257e4b6cf8ab8876e09bb11b86346d
  Check first: `git merge-base HEAD bca120054d257e4b6cf8ab8876e09bb11b86346d` prints that commit.
- Reserved numbers: decisions D-56 to D-65, rows SR-54 to SR-63, questions Q-52 to Q-61;
  `python3 scripts/next_id.py` gives them out.
- Running beside you: nothing.  Coordinate shared ground with its owner.
- State and journal: /Users/jan/src/Landin-GUI/.git/items/R2.10
  `python3 scripts/item.py resume R2.10` after any reopen;
  `python3 scripts/item.py note R2.10 TEXT` for every decision and finding as you make it.

## Models

Set the model and effort on every subagent, stream or agent you start;
never let one inherit yours by default.  `python3 scripts/item.py model
ROLE` says what a role runs on here, and `item.py model` lists the roles.
Raise effort one step, never past the cap, only when a result at the
default was wrong or shallow, and say so in your report.

## The work

### R2.10 — A window on macOS, driven from Landin


Status: active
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

## How it ends

Check it with the exact tests for what it touches, close it by the
checklist in docs/process.md, commit it complete on its branch, then
gate it (`item.py gate`), promote it (`item.py promote`) and finish it (`item.py finish`).
End with one message in the report form (.agents/skills/change/report.md),
and write the same text to /Users/jan/src/Landin-GUI/.git/items/R2.10/report.md before you
finish the item (finish keeps that directory under items/done/): whoever
runs the roadmap may be a later session than the one that started you, and
reads it there.  That file is yours alone to write.
A decision that is the maintainer's is a question file, never only a line
in the report: carry on with its default and with everything its answer
cannot change.
