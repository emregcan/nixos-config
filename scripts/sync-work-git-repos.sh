#!/usr/bin/env bash
set -euo pipefail

# Fetch and fast-forward-only pull every Git repository found under
# $WORK_ROOT (default: ~/Documents/Work).
#
# This script is intentionally conservative. It NEVER performs a merge,
# rebase, stash, branch switch, commit, or any operation that could
# discard or rewrite local work. Repositories that are dirty, detached,
# without an upstream, ahead-only, or diverged are fetched and then
# skipped with a clear log message.

WORK_ROOT="${WORK_ROOT:-$HOME/Documents/Work}"

LOG_DIR="$HOME/.local/state/nixos-config"
LOG_FILE="$LOG_DIR/work-git-sync.log"

mkdir -p "$LOG_DIR"

log() {
  # Timestamped message to both stdout and the log file.
  local msg
  msg="[$(date '+%Y-%m-%d %H:%M:%S')] $*"
  echo "$msg" | tee -a "$LOG_FILE"
}

log "=== Work Git sync started (WORK_ROOT=$WORK_ROOT) ==="

if [[ ! -d "$WORK_ROOT" ]]; then
  log "WORK_ROOT '$WORK_ROOT' does not exist; nothing to do."
  log "=== Work Git sync finished ==="
  exit 0
fi

# Discover repositories by locating .git directories, then process their
# parent directories in deterministic sorted order. -prune avoids
# descending into .git internals.
mapfile -t repos < <(
  find "$WORK_ROOT" -type d -name .git -prune -printf '%h\n' 2>/dev/null | sort
)

if [[ ${#repos[@]} -eq 0 ]]; then
  log "No Git repositories found under '$WORK_ROOT'."
  log "=== Work Git sync finished ==="
  exit 0
fi

sync_repo() {
  local repo="$1"
  log "--- Repository: $repo"

  if ! git -C "$repo" fetch --all --prune; then
    log "  WARNING: 'git fetch' failed; skipping."
    return 0
  fi

  # Skip if the worktree has uncommitted changes.
  if [[ -n "$(git -C "$repo" status --porcelain)" ]]; then
    log "  SKIP: uncommitted changes present."
    return 0
  fi

  # Skip if HEAD is detached (no symbolic branch ref).
  local branch
  if ! branch="$(git -C "$repo" symbolic-ref --quiet --short HEAD)"; then
    log "  SKIP: detached HEAD."
    return 0
  fi

  # Skip if the current branch has no configured upstream.
  local upstream
  if ! upstream="$(git -C "$repo" rev-parse --abbrev-ref --symbolic-full-name '@{u}' 2>/dev/null)"; then
    log "  SKIP: branch '$branch' has no upstream."
    return 0
  fi

  local local_sha upstream_sha base_sha
  local_sha="$(git -C "$repo" rev-parse HEAD)"
  upstream_sha="$(git -C "$repo" rev-parse '@{u}')"

  if [[ "$local_sha" == "$upstream_sha" ]]; then
    log "  OK: already up to date with '$upstream'."
    return 0
  fi

  base_sha="$(git -C "$repo" merge-base HEAD '@{u}')"

  if [[ "$local_sha" == "$base_sha" ]]; then
    # Behind upstream; fast-forward is possible.
    if git -C "$repo" pull --ff-only; then
      log "  PULLED: fast-forwarded '$branch' to '$upstream'."
    else
      log "  WARNING: fast-forward pull failed; skipping."
    fi
  elif [[ "$upstream_sha" == "$base_sha" ]]; then
    log "  SKIP: local branch '$branch' is ahead of '$upstream'."
  else
    log "  SKIP: local branch '$branch' and '$upstream' have diverged."
  fi
}

for repo in "${repos[@]}"; do
  # A failure in one repository must not stop the others.
  sync_repo "$repo" || log "  WARNING: unexpected error while processing '$repo'."
done

log "=== Work Git sync finished ==="
exit 0
