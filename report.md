RESULT: done
  Q-52 and Q-53 answers recorded; spikes/macos/check.sh passes all seven parts on mac's unlocked session; on main and origin/main at 81abd3b8a4ed (merge of 9c777f3 with origin/main).

EVIDENCE:
  - Took over aq-1 (Q-52) and aq-2 (Q-53); both answers were delivered, so they are cleared from mac's inbox.
  - check.sh, run at 19:47 with the final checker: exit 0, all parts worked (spikes/macos/evidence/results.json, program.log). Pointer: mouseDown: pressed the button (via=pointer) and a click in the field gave index 9. Japanese: marked にほn, Space gave 日本, Return committed 日本. Button: one AXButton "Send" read from another process, AXPress pressed it, focus followed. Clicks and the Return posted to the pid reach nothing on macOS 26, so both went through the HID tap (click_path and japanese_commit_path are hid).
  - check.swift flaws fixed: lines lost on split UTF-8 and on CR LF; the kana test wanted にほん; gradient test on Display P3 (bound 48→64, rises strictly within a checker colour); HID guard.
  - Review: codex/gpt-6.3-astra at medium, full-access, three rounds: FAIL, FAIL, PASS WITH NOTES; every finding fixed (aab6603, 9c777f3).
  - Gate passed on 81abd3b8a4ed (runs/gate-81abd3b8a4ed-2.log). check.py passes.

NOT DONE:
  VoiceOver speaking was not run; the check reads the tree VoiceOver reads. Why a Return posted to the pid doesn't commit was not traced. Nothing was sent to Landin (the maintainer sends Q-53's request).

STATE:
  .git/items/done/r2-10-unlocked-and-answers/ (journal, gate logs). Worktree and branch removed. I can be archived.

FRICTION:
  - The maintainer was using the Mac, so runs lost the focus (two withheld HID events and failed); runs now wait for an idle pause.
  - CGEvent.postToPid doesn't deliver mouse events, or let Kotoeri commit, on macOS 26.6.

NEEDS MAINTAINER:
  Q-53 was answered "ask Landin for all three": sending that request to Landin's roadmap is the maintainer's to do (linker.framework with a manifest statement, C data imports, the L0335 fix).
