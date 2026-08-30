# shellcheck shell=bash

wt_die() {
  printf 'wt: %s\n' "$*" >&2
  exit 1
}

wt_info() {
  printf 'wt: %s\n' "$*" >&2
}

wt_repo_root() {
  git rev-parse --show-toplevel 2>/dev/null || wt_die "not inside a git repository"
}

wt_require_repo() {
  git rev-parse --is-inside-work-tree >/dev/null 2>&1 || wt_die "not inside a git worktree"
}

wt_root() {
  local repo_root=${1:?repo root required}
  if [[ -n ${WT_ROOT:-} ]]; then
    printf '%s\n' "${WT_ROOT%/}"
    return
  fi
  printf '%s/%s.worktrees\n' "$(dirname "$repo_root")" "$(basename "$repo_root")"
}

wt_slug() {
  local raw=${1:-}
  [[ -n $raw ]] || wt_die "slug is required"
  [[ $raw =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]] || wt_die "slug must match [A-Za-z0-9][A-Za-z0-9._-]*"
  printf '%s\n' "$raw"
}

wt_branch() {
  local slug=${1:?slug required}
  printf 'eval/%s\n' "$slug"
}

wt_path() {
  local root=${1:?root required}
  local slug=${2:?slug required}
  printf '%s/%s\n' "${root%/}" "$slug"
}

wt_branch_exists() {
  git show-ref --verify --quiet "refs/heads/$1"
}

wt_worktree_exists() {
  local path=${1:?path required}
  git worktree list --porcelain 2>/dev/null | grep -Fqx "worktree $path"
}
