RESULT: done
  R3.30 is on main at 72925feee390. It adds the modules `layout`, `measure` (the caller's text measure) and `theme` (tokens and the panel's state table), plus eight widget states in `frame`.

EVIDENCE:
  Commits 7726bff (item) and 72925fe (fixes from review 1).
  Gate passed on 72925feee390, tree 4c3604dfc0ef. It ran check.py, the script tests, fmt --check, build, and the full `refine test` (35 cases, 13 of them in the new modules). Log: items/R3.30/runs/gate-72925feee390-1.log
  Review (codex/gpt-6.3-astra, medium): the first verdict failed on 7726bff (i32 overflow traps in arrange, and a press hidden under selection on one bit, plus three minor points). The second verdict passed on 72925fe after the fixes.
  Written: SPEC.md [0400]-[0540]; decisions D-116 to D-120.

NOT DONE:
  Glyph drawing (box, disclosure and marker glyphs, label patterns) is the widgets' job (R3.40); the 1-bit test draws stub glyphs.
  Review's non-blocking note, not fixed: "mirroring twice gives the rectangle back" holds only when the intermediate x fits in i32.
  All tests have run on Linux x86-64 only.

STATE:
  /home/jan/src/Landin-GUI/.git/items/R3.30 (journal, reviews, gate log). This agent can be archived.
  Overlap with R3.20: R3.30 added state flags after `state_checked` in frame/frame.ldn, so R3.20 may need to merge there.

FRICTION:
  SR-114: refine 0.2.15, which is also Landin's latest published release, has an internal defect: a call argument written as `a | b` of two distinct-u32 constants crashes the lowering stage. Workaround: bind the value to a name first. A two-file reproduction is in the row.
  Landin binds multiple results by name, not by position (`(a, b) := f()` needs the result's field names), which the brief's tip did not say.
  `item.py review --launch` does nothing without `review` set in process.local.toml, so I started the reviewer by hand through Paseo.

NEEDS MAINTAINER:
  roadmap/questions/Q-112.md: which selection highlight should the host theme use? Mac OS 8's lavender #CCCCFF is only 1.54:1 against the surface. Recommendation and current default: indigo #3B3B99 under white text. Nothing waits on the answer.
  SR-114: the refine lowering defect, to be passed to Landin.
