#!/usr/bin/env bash
# Get the release/v2 branch the product team wants shipped today.
# Uses the branch from GitHub if your repo has it, otherwise rebuilds it from releases/v2.mbox.
set -euo pipefail
cd "$(dirname "$0")/.."

if git show-ref --verify --quiet refs/heads/release/v2; then
  echo "release/v2 already exists locally"; exit 0
fi
if git ls-remote --exit-code --heads origin release/v2 >/dev/null 2>&1; then
  git fetch -q origin release/v2:release/v2
  echo "fetched release/v2 from origin"; exit 0
fi

# Base v2 on the template as shipped: the last commit that changed what students don't edit.
# Done in a throwaway worktree, so your checkout and uncommitted work are never touched.
base=$(git log -1 --format=%H -- lab services releases)
mbox="$PWD/releases/v2.mbox"
tmp=$(mktemp -d)
git worktree add -q -b release/v2 "$tmp" "$base"
if ! git -C "$tmp" -c user.name="Pragmati Product" -c user.email="product@pragmati.example" am -q --3way "$mbox"; then
  git -C "$tmp" am --abort || true
  git worktree remove --force "$tmp"
  git branch -q -D release/v2
  echo "could not apply releases/v2.mbox on $(git rev-parse --short "$base")" >&2
  exit 1
fi
git worktree remove --force "$tmp"
echo "created release/v2 from releases/v2.mbox (on top of $(git rev-parse --short "$base"))"
git log --oneline -3 release/v2
