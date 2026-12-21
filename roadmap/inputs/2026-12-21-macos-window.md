# A window on macOS, driven from Landin

Measured 2026-12-21 on `mac` (macOS 26.6.2, Apple M1 Pro, arm64),
Landin `refine` 0.2.15, Xcode's Swift 6.4.2 for the checker. The first
runs were on a locked screen; the table is from the run on the unlocked
session the maintainer gave (Q-52), where every part worked and
`check.sh` exited 0. Cited by D-56.

## What was built

One Landin program, `spikes/macos/window/`, its own package
(`dev701/macostrial`), about 900 lines with no C or Objective-C. It
links `libobjc` and `dlopen`s AppKit, then makes two classes at run
time: a view whose `drawRect:`, `keyDown:`, `mouseDown:`, the eleven
methods of `NSTextInputClient` and two accessibility methods are
`extern(c)` definitions in Landin, and a subclass of
`NSAccessibilityElement` for the button, which answers its press and its
focus. It opens a 480 by 160 point window and calls `[NSApp run]`; from
then on Landin runs only inside methods AppKit calls. Each frame fills a
software image of 960 by 320 pixels (two per point): the background, a
field, a button, a focus ring and a tile of a known pattern; CoreText
lays out and draws the field's line, `Landin שלום GUI` with any
composition, and the button's label `Send` into the same image; the
image is drawn on the view. Tab moves the focus between the field and
the button, Space or Return presses the button.

`spikes/macos/build.sh` builds it with `refine build`. `check.sh` builds
it and the checker, `check.swift`, which starts the program, sends key
and mouse events addressed to its process alone (`CGEvent.postToPid`),
or through the HID event tap where AppKit delivers none of those, and
then only while the program's window is in front,
selects input sources, reads the accessibility tree through the
`AXUIElement` interface VoiceOver uses, captures the window with
`screencapture -l`, and writes `spikes/macos/evidence/results.json`,
the program's log `program.log`, the first and last frames and the
capture.

## The six parts

| Part | Worked | How it was checked |
|---|---|---|
| AppKit through the runtime, a window while AppKit owns the loop | yes | the program's log after `[NSApp run]`: `drawRect:` called by AppKit; the window listed by `CGWindowListCopyWindowInfo` at its size |
| A software image | yes | the frame dumped from the program's pixels holds the tile exactly (651 of 651 samples); a fresh `screencapture` of the window (exit status 0; 960 by 384, tagged Display P3) holds its checker in 117 of 117 squares and its gradients rising, each channel within 56 levels after colour management (41 on the locked screen's capture, tagged sRGB; the background, 0xdd, is captured as 0xe3) |
| Keys and a pointer | yes | keys: `a` and `s` reached `keyDown:` and were inserted through the input context, Delete reached `deleteBackward:`, Tab moved the focus to the button and back, Space pressed it; the field filled to 255 bytes refused a two-byte `â` whole, took one `a` to exactly 256 and refused the next, and nothing was drawn outside the field; pointer: a click at the button's middle reached `mouseDown:` and pressed it (`via=pointer`), one inside the Hebrew run put the field's index at 9; clicks posted to the process reached nothing, locked or not, and went through the HID tap |
| One line of text with CoreText, with a right-to-left run | yes | `CTLineGetGlyphRuns` gave three runs, ltr 0–7, rtl 7–11, ltr 11–15 (`CTRunGetStatus`); `CTLineGetOffsetForStringIndex` places indexes 8, 9 and 10 at 87.02, 77.42 and 71.67 points, right to left; the line's and the label's ink in the dumped frame (2,133 and 433 dark pixels) |
| Composed text from an input method | yes | the German layout's dead key `^` gave `setMarkedText:` with `^`, then `a` gave `insertText:` with `â`; Apple's Japanese Romaji input method, enabled and selected (status 0 each), gave `setMarkedText:` for `n`, `に`, `にh`, `にほ`, `にほn`, Space converted it to `日本` (selected 0,2) and Return committed `日本` through `insertText:`. A Return posted to the process reached `keyDown:` and the input method took it, but committed nothing until the source was switched away; through the HID tap it commits at once. On the locked screen secure input let the method compose nothing |
| One button with a name for VoiceOver | yes | from another process through `AXUIElement`: one button by role `AXButton` and name `Send`, role description `button`, the action `AXPress`, its frame at the expected origin; `AXPress` pressed it (`via=accessibility`) and left it focused, and Tab moved the focus off it. On the locked screen the interface answered for no window of any process |

`results.json` records `screen_locked` false and the path each click and
the commit took (`click_path`, `japanese_commit_path`, both `hid`). On
the locked screen it had marked the pointer, Japanese and the button as
failed. The input sources were German before and after the run; the Japanese input method, enabled
for the run, was disabled again, as `defaults read` in another process
shows, and each step's status is recorded.

## What Landin lacked

Each has a runnable case under `spikes/macos/cases/`; `cases/run.sh`
checks that `refine` still answers as recorded and fails when a case
starts to build.

- **Linking a framework.** `linker.library("AppKit")` is `-lAppKit` and
  is refused with L0509 (`framework.ldn`); there is no directive for
  `-framework`, and `landin.package` has no statement for a framework
  (`package_framework/`, L0702). The program
  `dlopen`s AppKit and finds twenty-seven functions with `dlsym`.
- **Importing a C datum.** `extern(c)` declares only functions, so a
  framework's constants (`kCTFontAttributeName`, `kCGColorSpaceSRGB`,
  `NSAccessibilityButtonRole`, the dictionary callbacks) cannot be
  declared (`data_symbol.refused`, L0103). The program reads each
  through a pointer made from its `dlsym` address.
- **One symbol, several signatures.** `objc_msgSend` takes each
  message's own arguments; a second declaration of the symbol is refused
  with L0347 (`msgsend_signatures.ldn`). Landin's answer is in the
  language already: the symbol is declared once and a C function type is
  applied to `usize(msg_send)` per signature, twenty of them.
- **A refusal that looks like a defect.** A C function type applied to a
  `mut` module `usize` that starts at 0 and is assigned an address
  before use is refused as a known zero (L0335, `zero_address.ldn`).
  The program keeps addresses in the fields of a `zeroed` struct.

Q-53 puts the requests to the maintainer.

## What this says

Landin's C boundary reached everything the six parts needed: classes
made at run time with Landin methods, `NSRect`, `NSPoint` and `NSRange`
by value as arguments, results and callback parameters, `BOOL` results,
C function values from addresses, Darwin's variadic calls. No part
wanted a shim in C or Objective-C; where Landin lacked something, `dlopen`
and `dlsym` stood in, at the cost of checking every framework symbol when
the program starts instead of when it links. What a shim would still
give is a `@try` round AppKit: an Objective-C exception crossing a
Landin frame is outside what Landin promises, and none was met.

## Found on the way

- C's `open` is variadic. Declared with a fixed `mode` parameter it
  passed the mode in a register where Darwin's arm64 convention puts
  variadic arguments on the stack, and the file was created with mode
  0000; declared with `, ...` it is right. Nothing checks a hand-written
  signature against the header but `refine bindings`.
- An image tagged device RGB and one tagged sRGB were captured with the
  same tone curve; the checker therefore holds the capture to the tile's
  structure within a bound, not to exact levels.
- `NSView`'s accessibility hit test walks subviews, not the children set
  with `setAccessibilityChildren:`; the view overrides
  `accessibilityHitTest:` to find the button.
- Found by review: committing a composition appended byte by byte until
  the field was full, which could cut a character; it is now kept whole
  or refused whole.
- Found on the unlocked run, in the checker: it decoded each chunk of the
  program's output alone, dropping one that ended inside a UTF-8
  character, and split lines as Swift's `String`, for which CR LF is one
  character, so the line after Return's `\r` was lost; it now splits
  bytes. Romaji `n` stays `n` until the next key, so the kana are `にほn`.
  On a Display P3 capture blue leaks into the other channels, so the
  gradients are compared between squares of the same checker colour.
- The Mac was in use during the unlocked runs. An event through the HID
  tap goes to whatever is in front, so before each key or button goes
  down the checker asks whether the program is active and its window
  topmost at the point, at any layer, and otherwise withholds it and
  records why; one that went down is always released. Two runs whose
  window lost the focus withheld theirs and failed. A
  long line drew its caret past the image's row; drawing is now clipped
  to the image and the field's text to the field.
- `refine fmt --check .` over the repository stops at a source that does
  not parse, so the data-symbol case is kept as `.refused`.
- `scripts/refine` took Homebrew's `refine` 0.2.13 from `PATH` without a
  word (SR-54).

## Not checked

VoiceOver itself, as it speaks, did not run: the check reads the tree VoiceOver reads. The
image is drawn at two pixels per point whatever the display's scale; the
window does not resize; the field's caret stays at the end. Why a Return
posted to the process commits nothing was not traced.
