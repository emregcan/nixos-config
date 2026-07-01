#!/usr/bin/env bash
set -euo pipefail

# Normal day-to-day deploy for the current machine.
#
# Detects the current hostname, deploys the matching <hostname>.nix to
# /etc/nixos/configuration.nix, rebuilds, and optionally commits.
#
# For a fresh install use scripts/first-setup.sh instead.
#
# Usage:
#   ./scripts/deploy-current-host.sh
#   ./scripts/deploy-current-host.sh "feat(nixos): update lotus configuration"

# Resolve the repository directory from the script location, not the CWD.
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
HOSTNAME="$(hostname -s)"
HOST_CONFIG="$REPO_DIR/${HOSTNAME}.nix"
TARGET_CONFIG="/etc/nixos/configuration.nix"

cd "$REPO_DIR"

if [[ ! -f "$HOST_CONFIG" ]]; then
  echo "Missing host config for hostname '$HOSTNAME': $HOST_CONFIG"
  exit 1
fi

echo "Deploying $HOST_CONFIG -> $TARGET_CONFIG"
sudo install -m 0644 "$HOST_CONFIG" "$TARGET_CONFIG"

echo "Running nixos-rebuild switch"
sudo nixos-rebuild switch

echo "Git status:"
git status --short

if [[ -n "${1:-}" ]]; then
  git add .
  git commit -m "$1"
else
  echo "No commit message provided; skipping commit."
fi
