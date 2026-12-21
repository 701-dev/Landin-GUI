#!/bin/sh
# Build the macOS trial's program into .landin/build/default/window.
#
#     spikes/macos/build.sh
#
# Needs macOS on arm64 and Landin's refine 0.2.15 or later.  The program
# links libobjc and loads AppKit at run time; nothing else is built.
set -eu
here=$(cd -- "$(dirname -- "$0")" && pwd)
"$here/../../scripts/refine" build "$here"
