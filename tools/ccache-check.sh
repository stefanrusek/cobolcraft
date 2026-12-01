#!/bin/sh
# What ccache does for this build (CC-0093; tools/package.mk, CC_CCACHE). Needs ccache on PATH.
#
# usage: sh tools/ccache-check.sh [OTHER-WORKTREE]
#
# Builds the shim and proto libraries (proto: COBOL through cobc, shim: C) into scratch build trees under build/ccache-check/,
# with ccache's counters zeroed before each step, and prints the hits and misses of each step:
#   1 cold      a first build (misses, unless the cache already holds these compiles)
#   2 again     the same sources into a second, empty build tree of this worktree: every compile should hit
#               (the generated C is the same from run to run)
#   3 coverage  a coverage build (COVERAGE=1) into a third tree, then 4 coverage-again into a fourth: the second should hit
#   5 worktree  with OTHER-WORKTREE (a worktree at another path with the same sources), its build into its own
#               build/ccache-check/: should hit (CCACHE_BASEDIR, relative C file names)
# The scratch trees stay for inspection; `rm -rf build/ccache-check` (and the other worktree's) removes them.
set -e
if ! command -v ccache >/dev/null 2>&1; then
    echo "ccache-check: ccache is not on PATH (brew install ccache)"
    exit 2
fi
here=$(cd "$(dirname "$0")/.." && pwd)
other=${1:-}
jobs=${JOBS:-7}

step() {
    label=$1
    repo=$2
    tree=$3
    shift 3
    rm -rf "$repo/build/ccache-check/$tree"
    ccache -z >/dev/null
    for pkg in shim formats proto; do
        make -s -j"$jobs" -C "$repo/$pkg" lib BUILD="$repo/build/ccache-check/$tree" CC_CCACHE=1 "$@" >/dev/null
    done
    stats=$(ccache --print-stats | awk -F'\t' '$1 == "direct_cache_hit" || $1 == "preprocessed_cache_hit" || $1 == "cache_miss" { printf "%s=%s ", $1, $2 }')
    echo "$label: $stats"
}

step "1 cold" "$here" one
step "2 again" "$here" two
step "3 coverage" "$here" cov1 COVERAGE=1
step "4 coverage-again" "$here" cov2 COVERAGE=1
if [ -n "$other" ]; then
    step "5 worktree" "$(cd "$other" && pwd)" one
fi
