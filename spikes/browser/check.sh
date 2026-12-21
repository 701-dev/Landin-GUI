#!/bin/sh
# Build the core and run check.mjs in headless Chromium, both Chromium and
# Node taken from the nixpkgs flake.lock pins, so the run is repeatable.
#
#     spikes/browser/check.sh
#
# Writes evidence/results.json and a capture of each form.
set -eu
here=$(cd -- "$(dirname -- "$0")" && pwd)
root=$(cd -- "$here/../.." && pwd)
"$here/build.sh"
chromium=$(nix build --inputs-from "$root" nixpkgs#chromium --no-link --print-out-paths)
node=$(nix build --inputs-from "$root" nixpkgs#nodejs --no-link --print-out-paths)
exec "$node/bin/node" "$here/check.mjs" "$chromium/bin/chromium"
