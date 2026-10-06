#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
# shellcheck source=../lib/common.sh
. "$ROOT_DIR/lib/common.sh"

failures=0

check_eq() {
  local label=$1 expected=$2 actual=$3
  if [[ $expected == "$actual" ]]; then
    printf 'ok - %s\n' "$label"
  else
    printf 'not ok - %s: expected %q got %q\n' "$label" "$expected" "$actual" >&2
    failures=$((failures + 1))
  fi
}

check_fails() {
  local label=$1
  shift
  if ( "$@" ) >/dev/null 2>&1; then
    printf 'not ok - %s: expected failure\n' "$label" >&2
    failures=$((failures + 1))
  else
    printf 'ok - %s\n' "$label"
  fi
}

check_eq "branch name" "eval/run-42" "$(wt_branch run-42)"
check_eq "worktree path" "/tmp/wt/run-42" "$(wt_path /tmp/wt/ run-42)"
check_eq "slug passthrough" "run_42" "$(wt_slug run_42)"
check_fails "reject empty slug" wt_slug ""
check_fails "reject slash" wt_slug "a/b"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
root_override=$(WT_ROOT=$tmp wt_root /repo)
check_eq "root override" "$tmp" "$root_override"

if ((failures > 0)); then
  printf '%d checks failed\n' "$failures" >&2
  exit 1
fi
printf 'all checks passed\n'
