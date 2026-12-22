# AGENTS.md

Guidance for coding agents working in this repository. `CLAUDE.md` is a
symlink to this file, so every harness reads the same text; edit this one.
`check.py` holds it to a byte budget: move detail to its maintained
reference when it grows.

Read [the loop](docs/process.md#the-loop) before implementation work and
[closing an item](docs/process.md#closing-an-item) before declaring one
complete. The [change skill](.agents/skills/change/SKILL.md) puts the
steps in order, and `scripts/item.py` runs the mechanical ones and keeps
an item's state on disk for a reopened session. These rules apply whether
or not a skill is selected.

## Repository state

Landin GUI is a library for graphical user interfaces written in Landin,
for targets from a 128 by 64 monochrome panel to desktops and the
browser. It has begun and is not usable: the package `dev701/gui` builds
and holds seven modules with their tests: `ident`, widget identity,
`frame`, the frame's lifecycle over bounded caller storage, with focus
and navigation by keys or an encoder, `layout`, `measure`, the caller's
text measure, `theme`, the tokens, `widget`, a label, a button, a
check box and a text field, headless, and `display`, the drawing list
as backends replay it. There is no window.
[docs/capabilities.md](docs/capabilities.md)
lists what works, and [handoff.md](handoff.md) gives the design. The
compiler is Landin's `refine`, 0.2.15 or later; `handoff.md` says where
to get it on a host that lacks it.

## Commands

```sh
scripts/py check.py                      # python3, or the pinned environment's where the host has none
python3 check.py                         # every document invariant
python3 check.py --generate              # rewrite the generated pages
python3 -m unittest discover -s scripts/tests
python3 scripts/item.py status           # what is running, and the current item
python3 scripts/item.py resume ITEM      # where an item stands, after any reopen
python3 scripts/next_id.py --help        # decision, row and question numbers
python3 scripts/manager.py brief         # the roadmap manager's starting context
python3 scripts/item.py review ITEM      # what a reviewer of the item is asked
python3 scripts/remote.py list           # SSH peers configured in process.local.toml
python3 scripts/template.py update       # merge the template's later changes
```

The product, from the worktree's root. `scripts/refine` is `refine`, or
the one `flake.nix` pins where the host has none (D-16):

```sh
scripts/refine build                     # check every module of the package
scripts/refine test                      # run every module's tests
scripts/refine test ident --filter root  # one module's tests whose names contain `root`
scripts/refine fmt --check .             # the lint: every source in the one layout
scripts/refine fmt ident                 # rewrite a module's sources in it
```

The gate runs `process.toml`'s commands: `check.py`, the script tests and
the three product commands, each through its wrapper.

## Sources of truth

Use the repository's documents in this order:

1. `SPEC.md` decides what the product does.
2. `docs/decisions/` holds every rule that was a choice, with the
   alternative and what pins it. Read the decision before reviving an
   idea it rejected; supersede it with a new one rather than editing it.
3. `ROADMAP.md` is the sole authority for open work, with the register
   under `roadmap/register/`, the maintainer's open decisions under
   `roadmap/questions/` and the inputs under `roadmap/inputs/`. Do not
   create a parallel TODO list anywhere, and cite an item, row or question
   only there.
4. `handoff.md` gives the design principles that are not reversed without
   new evidence.
5. `docs/capabilities.md` is the derived inventory of what the product
   does today; edit the entry a change affects rather than appending.
6. `check.py` holds the cheap textual invariants across all of them.
   Extend it, with a control, when a new one can be checked mechanically.

## Working rules

- Work only in your item's worktree, on its branch. At the start, check
  that `pwd` and the branch are the brief's and that
  `git merge-base HEAD BASE` prints the brief's base.
- Batch independent reads and searches in one step. Run the exact tests
  for what you changed, in one invocation; say of every run what its scope
  was. No complete local suite is required before a commit: the gate
  runs it once on the candidate.
- Never pipe a check through a filter that hides its failure status, and
  never wait in a `sleep` loop. A command that may outlast the session
  runs detached with a log and a result file.
- Write a decision or a finding into the journal as you make it,
  `python3 scripts/item.py note ITEM TEXT`.
- After any documentation edit run `python3 check.py`, then read the
  prose against what it describes: the check is mechanical.
- Take numbers from `python3 scripts/next_id.py`, never by looking at the
  directory.
- Set the model and effort on every subagent or agent you start, by its
  role: `python3 scripts/item.py model ROLE`. Never let one inherit yours.
- Do not touch another session's branch, worktree or resources; an idle
  session has not released them.
- Do not change a version or release designation, and do not publish,
  without the maintainer's explicit word.

## Questions do not stop the work

A decision that is the maintainer's is a question file
(`python3 scripts/next_id.py --question --file --asked-by ITEM`), never
only a line in a report. State the default you take, carry on with it and
with everything the answer cannot change. A stated default is not
approval for an action that needs the answer.

## Friction is a finding

Record what a newcomer could not have guessed, a workaround, an unhelpful
refusal, having to read source to use a tool, or documentation that
disagrees with a tool. Fix it in the item and name it in the commit, or,
when it outlives the item, file a `usability` row
(`python3 scripts/next_id.py --row --file`) and name the row in your
report. [The register and friction](docs/process.md#the-register-and-friction)
says more.

## Ending

End with one message in [the report form](.agents/skills/change/report.md):
what exists and where, the evidence a reader can check, what was not done
or not run, where the state is, friction, and last what needs the
maintainer.

## Design constraints

- The widget tree is rebuilt every frame; nothing in it is kept by
  address, and every widget has an id (D-6, D-7). No retained widget
  objects, no callbacks.
- The library owns no loop (D-13) and a frame's output is a list of
  drawing commands (D-14). Every feature runs without a window in a
  test.
- Text is the platform's where it has a text system (D-8). Do not write
  a shaper or a font rasterizer.
- No widget without a role, a name and full use by keys alone (D-9,
  D-11).
- Widgets are drawn by the library from theme tokens; native parts only
  where the platform imposes them (D-10).
- Storage comes from the caller and is bounded. What does not fit is
  refused.
- The package stays outside Landin and opens windows through Landin's
  window provider (D-12). What Landin lacks is reported to the
  maintainer, not worked around in silence.
- Code is Landin as released. Write in today's language.
