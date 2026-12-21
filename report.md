RESULT: done
  roadmap/inputs/2026-12-21-literature-design-input.md is on main at aec9ac6: the 14 literature sources distilled into a non-binding design input that stands without docs/literature/.

EVIDENCE:
  - Commit aec9ac6 (one file, 467 lines), fast-forwarded to main by `item.py promote`.
  - Gate passed on aec9ac62870f, log /home/jan/src/Landin-GUI/.git/items/literature-design-input/runs/gate-aec9ac62870f-1.log (complete gate: check.py, script tests, refine fmt/build/test).
  - `scripts/py check.py`: every check passed, before commit.
  - Citations read against the local files: WCAG 2.2 SC 1.4.3, 1.4.4, 1.4.10, 1.4.11, 2.3.1, 2.4.11-2.4.13, 2.5.2, 2.5.7, 2.5.8; WCAG2ICT (Group Note 11 Dec 2025, informative); APG button, checkbox, radio group, tooltip, alert dialog, keyboard-interface (disabled focusability); Haiku HIG dated 9-1-2006.
  - Covers every brief point: owner/profile labels, tokens per profile, 1-bit state table, lifecycle, panel keys, time/wake, IME/BiDi, a11y budget, application guidance apart, cuts, future references.

NOT DONE:
  - ISO 9241 and Apple HIG clause numbers not re-read: no PDF text tool on epycmicro; each is marked "unverified" in the input.
  - No independent review: `item.py review` says none is required for this change.
  - No item cites the input yet; that is for the items that decide from it.

STATE:
  /home/jan/src/Landin-GUI/.git/items/literature-design-input (journal, gate log, this report). Branch literature-design-input merged; can be archived.

FRICTION:
  - The brief named role `reviewer`; `item.py model` knows it as `review`.
  - No pdftotext/mutool on the host, so ISO/Apple PDFs cannot be checked by an agent here.

NEEDS MAINTAINER:
  nothing
