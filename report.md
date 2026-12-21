RESULT: done
  R2.20 is on main at bca1200: both browser forms under spikes/browser/, the input roadmap/inputs/2026-12-21-browser-forms.md, and D-36, which takes the canvas way.

EVIDENCE:
  Gate passed on bca120054d25: runs/gate-bca120054d25-3.log (earlier passes on 693948f and 2808676).
  Review passed at bca1200 by codex-gpt-6.3-astra (medium), on the third round; rounds 1 and 2 failed and were fixed (commits 2808676, bca1200).
  spikes/browser/check.sh drives both forms in headless Chromium 158 into evidence/results.json; it passed four runs in a row, and the reviewer reproduced it three times.
  Chromium's tree gives the same role, name, value and focus in both forms. Composition (にほ→日本) and carets agree too. Canvas prefix widths misplace the caret at offsets 5–8, inside the Hebrew run. The canvas way paints 9 of 9 commands, the elements way 0. Loaded: 21,380 bytes (8,305 gzip) against 19,529 (7,628).

NOT DONE:
  No real screen reader or system input method ran. Orca under Xvfb saw no application, because Chromium didn't register on AT-SPI here. See Q-33 and SR-34.
  Only Chromium was tested, and a field scrolling wider than its box was not tried.
  Two non-blocking review notes are left as they are: the keys-only run doesn't assert the active element or the value, and "span named by aria-labelledby" in Q-33 and SR-34 has the relation reversed.

STATE:
  /home/jan/src/Landin-GUI/.git/items/R2.20. I can be archived after finish.

FRICTION:
  Freestanding wasm32 refuses every extern(c) and exports only landin_main, so the core returns a mailbox address instead (Q-32).
  A spike without its own landin.package gets read by the library's refine build as one of its own modules. spikes/README.md now says so, and R2.10's spikes/macos needs the same.
  DevTools key input sent before a page's first frame is lost.

NEEDS MAINTAINER:
  Q-32 (roadmap/questions/Q-32.md): ask Landin for wasm32 imports and exports? I recommend option 1. Default: keep the mailbox inside spikes/. Waiting on it: the library's browser layer.
  Q-33 (roadmap/questions/Q-33.md): may the trial close on Chromium's evidence, with SR-34 holding the real reader? I recommend option 1. The default allowed promotion once the review passed; if your answer is option 2, a real reader and input method then have to be run on both forms. The reviewer favours option 2.
