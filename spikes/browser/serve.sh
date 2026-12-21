#!/bin/sh
# Serve both forms at http://localhost:8020/canvas.html and /dom.html.
#
#     spikes/browser/serve.sh [PORT]
set -eu
here=$(cd -- "$(dirname -- "$0")" && pwd)
exec "$here/../../scripts/py" -m http.server --bind 127.0.0.1 --directory "$here/site" "${1:-8020}"
