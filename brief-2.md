# Roadmap manager, generation 2

You run the roadmap of this clone and do no item work.  Read the roadmap-manager skill
(.agents/skills/roadmap-manager/SKILL.md) first.  Everything you know is below and on disk;
nothing from an earlier generation's conversation reaches you.  Verify before you act on it:
read the hash, the run and the clock rather than trusting this text.

Main checkout: /home/jan/src/Landin-GUI
Manager state: /home/jan/src/Landin-GUI/.git/manager
Hand over after 40 events (`manager.py event TEXT` counts them); 0 so far.

## Handoff from generation 1

RUNNING:
  None. All items in phases R1 and R2 are complete and promoted; all item agents (R2.20, r1-gate-and-answers, R2.10 on mac) have been archived.

NEXT:
  1. Run `scripts/py scripts/manager.py brief` first (no session hook on this harness).
  2. Report to Jan that R2.10 landed on `main` and `origin/main` at `57015f533bac` (2026-12-21T17:33Z), D-56 decides "Landin alone, through the Objective-C runtime, no shim in C or Objective-C", and `R2 gate` is claimed — completing phase R2. Highlight the two new questions in Jan's inbox: Q-52 (unlock `mac` and run `spikes/macos/check.sh` for pointer/IME/AX, or accept those three unchecked) and Q-53 (request to Landin for framework linking, C data imports, and L0335 fix), plus SR-54 (`scripts/refine` silently picked Homebrew 0.2.13 from PATH; brew was upgraded to 0.2.15 on `mac`).
  3. Clear the "Report phase R2 completion" line from `ledger.md` once sent, then wait on disk (`scripts/py scripts/manager.py wait --forever`) and for Jan's answers / next phase (no R3 exists in `ROADMAP.md` yet).

OWED:
  - Report phase R2 completion (R2.10 at `57015f533bac`, D-56, R2 gate claimed, Q-52, Q-53, SR-54) to Jan, and note that no R3 is in `ROADMAP.md` yet.
  - Note: R2.10 posted Q-52 and Q-53 directly to Jan's inbox from `mac`; if Jan answers them in conversation instead of editing files, record their verbatim words through a small `--work` item.

WATCH:
  - Host (`epycmicro`, NixOS): `python3` and `refine` are not on PATH; run `scripts/py X` wherever a document writes `python3 X`, and `scripts/refine` for `refine`.
  - Host (`mac`): Landin-GUI is cloned at `/Users/jan/src/Landin-GUI` (per `aq-55`); `mac` has no tracked `process.local.toml`, so specify `codex/gpt-6.3-astra` at `medium` `full-access` for reviewers there.
  - Models: `scripts/py scripts/item.py model ROLE` (item agents: `claude/claude-opus-5-5` medium `bypassPermissions`; reviewers: `codex/gpt-6.3-astra` medium `full-access`; never above `high` effort). Always check the new agent's `cwd` right after `create_agent`.
  - Commit identity: default git identity only, no `Co-Authored-By` or assistant/model attribution lines. Tell every agent you brief.
  - Never create a release, change a version, change repository visibility, or force-push. Requests to Landin's roadmap go to Jan, not directly to Landin.
  - Q-1 (batches or not) remains open with default "each item gates alone".

NOT VERIFIED:
  - R2.10's gate note (`git notes --ref=gate show 57015f533bac`) and gate log (`.git/items/done/R2.10/runs/gate-57015f533bac-3.log`) live in `mac`'s local git repository and were not pushed to `origin`, so they were not read directly on `epycmicro` (reported by R2.10's agent on `mac`, alongside three review rounds by `codex/gpt-6.3-astra`: fail, pass, pass). `origin/main` at `57015f533bac` and all 33 files (including `D-56.md`, `2026-12-21-macos-window.md`, `Q-52.md`, `Q-53.md`, `SR-54.md`, and `Claimed: 2026-12-21` under `### R2 gate`) were verified locally after fast-forward pull.

## Ledger

# Ledger

What the session that runs the roadmap must know and no tool already
records.  Edit it in place and keep it short: `manager.py` holds it to a
line budget.  What `item.py status` says is not repeated here.

## Agents

(none running)

## Order

- Each item gates alone (Q-1 default).
- Phase R1 (R1.10, R1.20) and phase R2 (R2.10, R2.20) are complete; both gates are claimed.
- No phase R3 is defined in `ROADMAP.md` yet; awaiting maintainer direction / next phase.

## Owed

- Report phase R2 completion (R2.10 at `57015f533bac`, D-56, R2 gate claimed, open questions Q-52 and Q-53) to Jan.

## What is running (`item.py status`)

nothing is running in this clone
promotion token: free
the roadmap has no item ready to start

## Reports not yet read (`manager.py read NAME` once you have acted on one)

none

## Open questions

| Question | Asked | Default until answered | What waits on the answer |
| --- | --- | --- | --- |
| [Q-1](questions/Q-1.md): Does the project start with batches, or with each item gating alone? | Asked by the template on 2026-12-09. | the project starts with each item gating alone, as `process.toml` ships. | nothing. |
| [Q-52](questions/Q-52.md): Shall R2.10 wait for an unlocked session on mac to check the pointer, Japanese input and the button's reading, or close with those three marked unchecked? | Asked by R2.10 on 2026-12-21. | everything that does not need the unlocked session is finished, committed and reviewed; the trial's input marks the three parts as not checked on a locked s ... | nothing. If the session is unlocked before the item closes, the three parts are checked and recorded. |
| [Q-53](questions/Q-53.md): Should Landin be asked to link macOS frameworks, import C data by name, and fix L0335 on a mutable value written before use? | Asked by R2.10 on 2026-12-21. | the trial's workarounds, kept to `spikes/macos/`: `dlopen` and `dlsym` for frameworks and their data, addresses in struct fields. No macOS layer is written ... | nothing in R2. The first item that puts a widget on macOS takes whatever Landin then offers. |
