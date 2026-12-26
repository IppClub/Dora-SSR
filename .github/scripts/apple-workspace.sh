#!/usr/bin/env bash
# Source this in one build step. Only its disposable worktree is removed.
# Keep the test checkout and setup tools outside it for the next architecture.
set -euo pipefail
: "${RUNNER_TEMP:?}" "${GITHUB_WORKSPACE:?}" "${GITHUB_SHA:?}" "${GITHUB_ACTION:?}"
apple_tree=$(mktemp -d "$RUNNER_TEMP/dora-apple.XXXXXXXX")
git -C "$GITHUB_WORKSPACE" worktree add --quiet --detach "$apple_tree" "$GITHUB_SHA"

finish_apple_build() {
  local status=$?
  cd "$GITHUB_WORKSPACE"
  if [[ $status != 0 && -d "$apple_tree/build/godot-component" ]]; then
    local logs="$GITHUB_WORKSPACE/build/apple-logs/$GITHUB_ACTION"
    mkdir -p "$logs"
    rsync -a --include='*/' --include=build.log --include=link.log --exclude='*' \
      "$apple_tree/build/godot-component/" "$logs/"
  fi
  git worktree remove --force "$apple_tree"
  exit "$status"
}
trap finish_apple_build EXIT
cd "$apple_tree"
