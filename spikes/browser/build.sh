#!/bin/sh
# Build the browser trial's core into site/form.wasm, which both forms load.
#
#     spikes/browser/build.sh
#
# landin.package's profile `web`: freestanding wasm32, a release build.
# The module imports nothing and exports its entry, its memory and
# __heap_base.
set -eu
here=$(cd -- "$(dirname -- "$0")" && pwd)
"$here/../../scripts/refine" build --profile web "$here"
cp "$here/.landin/build/web/form" "$here/site/form.wasm"
