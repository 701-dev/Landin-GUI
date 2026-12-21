RESULT: done
  Module `frame` now exists in `dev701/gui`. It runs the frame's lifecycle over bounded storage the caller supplies, with `SPEC.md` [0100]–[0230] and decisions D-96 to D-99. Commit a6fa36e is on main and on origin.

EVIDENCE:
  - Gate passed on a6fa36e (tree edb3ca09ecb7). It ran check.py, the script tests, fmt --check, build and the full `refine test`: 15 cases in frame, 6 in ident. Log: .git/items/R3.10/runs/gate-a6fa36e216db-2.log. The pass is recorded as a gate note on a6fa36e.
  - `frame/frame_test.ldn` pins each part of the exit evidence:
    - the lifecycle with no loop: test_a_frame_without_a_loop
    - refusal when storage is full: test_a_full_store_refuses, test_full_lists_refuse
    - retirement: test_retirement_after_linger, test_retirement_with_no_linger
    - the snapshot surviving the arena's reset: test_the_snapshot_survives_the_arena
    - parent and position kept for focus repair: test_positions_stand_until_the_frame_finishes, test_a_returning_sibling_is_told_apart
  - Review (codex/gpt-6.3-astra, medium) took three rounds:
    - 4a66303 failed on 4 findings, fixed in 175c8a0.
    - 175c8a0 failed on 1 finding, fixed in a6fa36e.
    - a6fa36e passed.
    The findings files are kept in the item's state.
  - D-13 is now pinned by the frame tests.

NOT DONE:
  - Focus movement and repair themselves are not built: this item keeps the data, R3.20 does the rest.
  - Drawing commands are only filled and outlined rectangles. There is no text command and no theme.
  - Change notifications, announcements and dropping stale accessibility actions are not built. SR-94 holds them.
  - Capture is not cancelled when its widget disappears: there are no pointer semantics yet.
  - Tested on Linux x86-64 only.

STATE:
  - State directory: .git/items/R3.10 (journal, reviews, gate logs, this report).
  - The worktree is removed by `item.py finish`. This agent can be archived.

FRICTION:
  - SR-95: L0301 says "not a function" when a local hides a function of the same name, without naming the local.
  - Also met in Landin: `begin` is a keyword; `(a, b) = call` is refused, only `:=` takes a result apart; a call's result must be bound before it can be selected from or indexed.
  - The review launcher is empty in process.toml, so `review --launch` only prints the brief.

NEEDS MAINTAINER:
  nothing
