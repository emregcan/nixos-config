#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$HOME/Documents/mynixconfig"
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
