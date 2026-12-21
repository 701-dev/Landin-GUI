# Roadmap manager, generation 3

You run the roadmap of this clone and do no item work.  Read the roadmap-manager skill
(.agents/skills/roadmap-manager/SKILL.md) first.  Everything you know is below and on disk;
nothing from an earlier generation's conversation reaches you.  Verify before you act on it:
read the hash, the run and the clock rather than trusting this text.

Main checkout: /home/jan/src/Landin-GUI
Manager state: /home/jan/src/Landin-GUI/.git/manager
Hand over after 40 events (`manager.py event TEXT` counts them); 0 so far.

## Handoff from generation 2

RUNNING:
  None. All items in phases R1, R2, and R3 are complete and promoted; all item agents (R2.10 unlocked follow-up on mac, literature-design-input, add-phase-r3, R3.10, R3.20, R3.30, R3.40) and review agents (Astra, Fable) have been archived.

NEXT:
  1. Run `scripts/py scripts/manager.py brief` first (no session hook on this harness).
  2. Report to Jan that R3.40 landed on `main` and `origin/main` at `4672428edd2d` (2026-12-21T20:42Z gate pass, 9 review rounds by `codex/gpt-6.3-astra`), `Q-112` is closed with his verbatim answer, and `R3 gate` is claimed — completing phase R3 (`dev701/gui` now has 6 modules: `ident`, `frame`, `layout`, `measure`, `theme`, `widget`, with 67 passing product tests including the headless 128x64 panel and desktop host form acceptance test in `widget/form_test.ldn`).
  3. Highlight the Landin compiler friction rows filed during R3 for Jan to pass to Landin when ready: `SR-95` (L0301 shadowing diagnostic), `SR-114` (`refine` 0.2.15 lowering crash on `a | b` of `distinct u32` constants), and `SR-126` (L0304 cross-module constant in module constant), plus `Q-53` (macOS frameworks, C data imports, L0335) already answered.
  4. Clear the "Report phase R3 completion" line from `ledger.md` once sent, then wait for Jan's direction on Phase R4 (no R4 exists in `ROADMAP.md` yet).

OWED:
  - Report phase R3 completion (`4672428edd2d`, R3 gate claimed, 67 tests across 6 modules, Q-112 closed, Landin friction rows SR-95/SR-114/SR-126) to Jan, and ask for direction on Phase R4.

WATCH:
  - Host (`epycmicro`, NixOS): `python3` and `refine` are not on PATH; run `scripts/py X` wherever a document writes `python3 X`, and `scripts/refine` for `refine`.
  - Host (`mac`): Landin-GUI is cloned at `/Users/jan/src/Landin-GUI`; `mac` has no tracked `process.local.toml`, so specify `codex/gpt-6.3-astra` at `medium` `full-access` for reviewers there.
  - Models: `scripts/py scripts/item.py model ROLE` (item agents: `claude/claude-opus-5-5` medium `bypassPermissions`; review role is `review`, NOT `reviewer`: `codex/gpt-6.3-astra` medium `full-access`; Fable: `claude/claude-fable-5-2` low, use `bypassPermissions` with read-only prompt rather than `plan` mode so it does not stall on `ExitPlanMode`). Always check the new agent's `cwd` right after `create_agent`.
  - Async questions: before archiving any child agent that posted an `ask_async` question, call `list_questions` and `take_over_questions` so answers never go undelivered.
  - Literature: `docs/literature/` (git-ignored) holds 14 sources (8 ISO 9241 PDFs, 3 W3C specs, 3 classic HIGs), distilled into `roadmap/inputs/2026-12-21-literature-design-input.md`.
  - Commit identity: default git identity only (`jan@sinnfrei.xyz`), no `Co-Authored-By` or assistant/model attribution lines. Never create a release, change a version, change repository visibility, or force-push. Requests to Landin's roadmap go to Jan, not directly to Landin.
  - `Q-1` (batches or not) remains the only open question, with default "each item gates alone".

NOT VERIFIED:
  - nothing (R3.40 commit `4672428edd2d`, its gate note, `origin/main` match, and worktree removal were all verified locally on `epycmicro` at 2026-12-21T20:43Z).

## Ledger

# Ledger

What the session that runs the roadmap must know and no tool already
records.  Edit it in place and keep it short: `manager.py` holds it to a
line budget.  What `item.py status` says is not repeated here.

## Agents

(none running)

## Order

- Each item gates alone (Q-1 default).
- Phase R1 (R1.10, R1.20), phase R2 (R2.10, R2.20), and phase R3 (R3.10, R3.20, R3.30, R3.40) are complete; all three gates are claimed.
- No phase R4 is defined in `ROADMAP.md` yet; awaiting maintainer direction / next phase.

## Owed

- Report phase R3 completion (R3.40 at `4672428edd2d`, R3 gate claimed, 67 product tests passing across 6 modules, Q-112 closed, Landin friction rows SR-95/SR-114/SR-126) to Jan, and await R4 direction.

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
