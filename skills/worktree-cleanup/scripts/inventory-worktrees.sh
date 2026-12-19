#!/usr/bin/env bash
# Read-only inventory of every linked git worktree of a repository (steps 2-3).
# Changes nothing: no fetch, no copy, no removal. Run `git fetch` first.
#
# Per worktree it prints: branch, size, commits on no remote, `git cherry`
# against the integration branch (+ lines listed in full), uncommitted and
# untracked files, and every ignored file that is not regenerable and is
# MISSING from the main checkout or DIFFERS from it. Nothing is truncated.
#
# Usage: inventory-worktrees.sh [repo-dir]
# Env:   UPSTREAM     integration branch   (default: origin/HEAD, else origin/main)
#        REGENERABLE  extended regex of ignored paths that may be lost
#                     (keep it in step with cleanup-worktrees.sh)
set -u
REPO=$(git -C "${1:-.}" rev-parse --path-format=absolute --git-common-dir 2>/dev/null) || { echo "FAIL: not a git repository"; exit 1; }
ROOT=$(git -C "$REPO/.." rev-parse --show-toplevel 2>/dev/null || dirname "$REPO")
cd "$ROOT" || exit 1
UPSTREAM=${UPSTREAM:-$(git symbolic-ref -q --short refs/remotes/origin/HEAD || echo origin/main)}
REGENERABLE=${REGENERABLE:-'(^|/)(node_modules|\.venv|venv|__pycache__|\.pytest_cache|\.ruff_cache|\.mypy_cache|htmlcov|\.terraform|\.gradle|\.next|dist|build|target|[^/]*\.egg-info|\.godot)(/|$)|(^|/)(\.DS_Store|\.coverage[^/]*|junit\.xml|coverage\.xml|[^/]*\.tfplan|tfplan|[^/]*\.pyc)$'}

list=$(git worktree list --porcelain | awk '/^worktree /{w=substr($0,10)} /^branch /{b=substr($0,8)} /^detached/{b="(detached)"} /^$/{if(w!="")print w "\t" b; w=""; b=""} END{if(w!="")print w "\t" b}' | tail -n +2)
[ -n "$list" ] || { echo "no linked worktrees"; exit 0; }
echo "main checkout: $ROOT   integration branch: $UPSTREAM"
while IFS=$'\t' read -r wt br; do
  n=${wt##*/}; br=${br#refs/heads/}
  if [ ! -d "$wt" ]; then echo "=== $n ($br): directory gone (prunable)"; continue; fi
  echo "=== $n ($br) size=$(du -sh "$wt" 2>/dev/null | cut -f1)"
  echo "  commits on no remote: $(git -C "$wt" rev-list --count HEAD --not --remotes)"
  ch=$(git -C "$wt" cherry -v "$UPSTREAM" HEAD 2>/dev/null)
  echo "  cherry vs $UPSTREAM: +$(printf '%s\n' "$ch" | command grep -c '^+') -$(printf '%s\n' "$ch" | command grep -c '^-')"
  printf '%s\n' "$ch" | command grep '^+' | sed 's/^/    /'
  echo "  uncommitted / untracked:"
  git -C "$wt" status --porcelain --untracked-files=all | sed 's/^/    /'
  echo "  ignored, not regenerable, not identical in the main checkout:"
  git -C "$wt" ls-files --others --ignored --exclude-standard --directory | command grep -Ev "$REGENERABLE" |
  while IFS= read -r e; do
    if [ -d "$wt/$e" ]; then (cd "$wt" && find "./${e%/}" -type f | sed 's|^\./||') | command grep -Ev "$REGENERABLE"; else echo "$e"; fi
  done | while IFS= read -r f; do
    if [ ! -e "$ROOT/$f" ]; then echo "    MISSING  $f"
    elif ! cmp -s "$wt/$f" "$ROOT/$f"; then echo "    DIFFERS  $f"; fi
  done
done <<< "$list"
