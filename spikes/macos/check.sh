#!/bin/sh
# Build the macOS trial, run it, drive it and record evidence/results.json.
#
#     spikes/macos/check.sh
#
# Opens a window and takes the focus for about fifteen seconds.  The
# process that runs this needs Accessibility and Screen Recording access
# in System Settings.  It selects the German layout and Apple's Japanese
# input method for a moment, enabling the latter if needed, and puts both
# back as they were.
set -eu
here=$(cd -- "$(dirname -- "$0")" && pwd)
"$here/build.sh"
mkdir -p "$here/.landin/check"
xcrun swiftc -O "$here/check.swift" -o "$here/.landin/check/check"
"$here/.landin/check/check" "$here"
