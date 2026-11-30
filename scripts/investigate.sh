#!/usr/bin/env bash
# Usage: investigate.sh <TITLE> <TOPIC> [DESCRIPTION]
# DESCRIPTION becomes the new cmux workspace description (default: the topic).
# When run in a git repository, creates ~/work/investigate-<slug>/ (override with
# STORY_WORK_DIR) holding a git worktree of the current repo on branch
# investigate/<slug>, branched from the fresh default branch, then restarts the
# investigation in a new cmux workspace whose shell and OpenCode both start in that
# worktree. Does nothing when there is no topic, no git repository, no cmux
# workspace, or when already inside a linked worktree or the work folder.
set -euo pipefail

WORK_DIR="${STORY_WORK_DIR:-$HOME/work}"

title="${1:-}"
topic="${2:-}"
description="${3:-}"

if [ -z "$topic" ]; then
  echo "investigate: no topic; continuing without worktree"
  exit 0
fi

toplevel="$(git rev-parse --show-toplevel 2>/dev/null || true)"
if [ -z "$toplevel" ]; then
  echo "investigate: not in a git repository; continuing without worktree"
  exit 0
fi

git_dir="$(git rev-parse --path-format=absolute --absolute-git-dir)"
common_dir="$(git rev-parse --path-format=absolute --git-common-dir)"
if [ "$git_dir" != "$common_dir" ]; then
  echo "investigate: already in a linked worktree; continuing without a new worktree"
  exit 0
fi

mkdir -p "$WORK_DIR" 2>/dev/null || true
work_root="$(cd "$WORK_DIR" 2>/dev/null && pwd -P || echo "$WORK_DIR")"
case "$(pwd -P)/" in
  "$work_root"/*)
    echo "investigate: already inside the work folder; continuing without a new worktree"
    exit 0
    ;;
esac

if [ -z "${CMUX_WORKSPACE_ID:-}" ]; then
  echo "investigate: warning: CMUX_WORKSPACE_ID not set; continuing without worktree" >&2
  exit 0
fi

slugify() {
  printf '%s' "$1" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//' \
    | cut -c1-50 | sed -E 's/-+$//'
}

slug="$(slugify "$title")"
[ -n "$slug" ] || slug="$(slugify "$topic")"
[ -n "$slug" ] || slug="investigation"
branch="investigate/$slug"
ws_title="INVESTIGATE: ${title:-$slug}"
[ -n "$description" ] || description="$(printf '%s' "$topic" | tr '\n' ' ' | cut -c1-140)"

work="$work_root/investigate-$slug"
if ! mkdir -p "$work" 2>/dev/null; then
  echo "investigate: warning: could not create worktree: no work folder $work" >&2
  exit 0
fi
work="$(cd "$work" && pwd -P)"

repo_dir="$work/$(basename "$toplevel")"
# Drop registrations of worktrees whose folder was deleted without `git worktree remove`.
git -C "$toplevel" worktree prune 2>/dev/null || true

if [ ! -d "$repo_dir" ]; then
  if git -C "$toplevel" show-ref --verify --quiet "refs/heads/$branch"; then
    if git -C "$toplevel" worktree list --porcelain | grep -qx "branch refs/heads/$branch"; then
      echo "investigate: warning: branch '$branch' is already checked out in another worktree; skipped worktree" >&2
      exit 0
    fi
    git -C "$toplevel" worktree add "$repo_dir" "$branch" >&2 \
      || { echo "investigate: warning: could not create worktree" >&2; exit 0; }
  else
    base="$(git -C "$toplevel" symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null || echo HEAD)"
    git -C "$toplevel" worktree add --no-track -b "$branch" "$repo_dir" "$base" >&2 \
      || { echo "investigate: warning: could not create worktree" >&2; exit 0; }
  fi
fi

quote="'"
escaped="${topic//$quote/$quote\\$quote$quote}"

if cmux new-workspace --name "$ws_title" --description "$description" --cwd "$repo_dir" --focus true \
     --command "opencode --prompt '/investigate $escaped'" >/dev/null 2>&1; then
  nohup sh -c "sleep 6; cmux close-workspace --workspace '$CMUX_WORKSPACE_ID' --force" >/dev/null 2>&1 &
  disown 2>/dev/null || true
  echo "RELAUNCHED: $ws_title"
  echo "Work:   $work"
  echo "Repo:   $repo_dir"
  echo "Branch: $branch"
  echo "A new cmux workspace started in the worktree and continues /investigate there. This workspace closes in a few seconds."
  exit 0
fi

echo "investigate: warning: could not start a workspace in $repo_dir; continuing in the current directory" >&2
