# The macOS trial

One Landin program, `window/`, that opens a window on macOS while AppKit
owns the loop, with no C or Objective-C of its own:

- `window/runtime.ldn`: the Objective-C runtime over the C boundary
  (`libobjc` is linked), the frameworks loaded with `dlopen`, and a C
  function type per signature of `objc_msgSend`.
- `window/frame.ldn`: the frame, a software image the program fills and
  CoreText draws the line of text into, put on the view in `drawRect:`.
- `window/window.ldn`: the field and focus, and the view's `drawRect:`,
  `keyDown:` and `mouseDown:`.
- `window/input.ldn`: `NSTextInputClient`, through which an input method
  gives the field composed text.
- `window/main.ldn`: the classes made at run time, the window, the
  accessibility element of the button, and `[NSApp run]`.

The program writes one line to standard output for each event, and with
`LG_DUMP=PATH` it writes each frame there as a binary PPM.

```sh
spikes/macos/build.sh        # build .landin/build/default/window
spikes/macos/check.sh        # build, run and drive it; write evidence/
spikes/macos/cases/run.sh    # check what Landin lacked is still refused
```

`check.sh` needs macOS on arm64, Xcode's `swiftc`, an unlocked session,
and Accessibility and Screen Recording access for the process that runs
it. Clicks, and the Return that commits a Japanese composition, go
through the HID event tap when AppKit delivers none posted to the
process, each going down only while the window is in front and always
released; the pointer moves. It
opens the window for about fifteen seconds, selects the German
layout and Apple's Japanese input method for a moment, and puts the
input sources back. `check.swift` writes `evidence/results.json`, the
program's log, the first and last frames, the frame of a full field and a
capture of the window.

`cases/` holds a runnable case for each thing Landin's C boundary,
linking and package build lacked; `cases/data_symbol.refused` is
compiled from a copy because it does not parse. The evidence and the
decision it led to are in `roadmap/inputs/2026-12-21-macos-window.md` and
`docs/decisions/D-56.md`.
