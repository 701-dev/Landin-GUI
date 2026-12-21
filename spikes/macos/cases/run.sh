#!/bin/sh
# Run each case of what Landin's C boundary, linking and package build
# lacked for the macOS trial, and check that refine still answers as
# recorded: each case is refused with its diagnostic code.  A case that
# starts to build means Landin gained what it lacked; the run then fails
# so that the record is read again.
#
#     spikes/macos/cases/run.sh
set -u
here=$(cd -- "$(dirname -- "$0")" && pwd)
refine="$here/../../../scripts/refine"
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT
failed=0

expect() {
    name=$1 code=$2
    shift 2
    if "$@" > "$out/$name.log" 2>&1; then
        echo "CHANGED $name: built; it was refused with $code"
        failed=1
    elif grep -q "\[$code\]" "$out/$name.log"; then
        echo "as recorded $name: refused with $code"
    else
        echo "CHANGED $name: refused, but not with $code:"
        sed -n 1,6p "$out/$name.log"
        failed=1
    fi
}

expect framework L0509 "$refine" compile "$here/framework.ldn" -o "$out/framework"
# The datum's declaration does not parse, and refine fmt --check over the
# repository would stop at it, so it is kept as .refused and compiled from
# a copy.
cp "$here/data_symbol.refused" "$out/data_symbol.ldn"
expect data_symbol L0103 "$refine" compile "$out/data_symbol.ldn" -o "$out/data_symbol"
expect msgsend_signatures L0347 "$refine" compile "$here/msgsend_signatures.ldn" -o "$out/msgsend"
expect zero_address L0335 "$refine" compile "$here/zero_address.ldn" -o "$out/zero"
expect package_framework L0702 "$refine" build "$here/package_framework"
exit $failed
