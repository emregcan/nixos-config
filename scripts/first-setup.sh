#!/usr/bin/env bash
set -euo pipefail

# One-time first-install setup for a fresh NixOS machine.
#
# This is NOT the day-to-day deploy script. For later configuration
# updates use scripts/deploy-current-host.sh instead.
#
# Usage:
#   ./scripts/first-setup.sh <hostname>
#
# Steps:
#   1. Validate the requested host config exists.
#   2. Install <hostname>.nix -> /etc/nixos/configuration.nix.
#   3. Run nixos-rebuild switch.
#   4. Install Flatpak applications.
#   5. Apply GNOME one-time user defaults.
#   6. Install and enable the user-level Work Git sync systemd timer.

# Resolve the repository directory from the script location, not the CWD.
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"

usage() {
  echo "Usage: $0 <hostname>" >&2
}

if [[ $# -ne 1 ]]; then
  usage
  exit 1
fi

HOSTNAME_ARG="$1"
HOST_CONFIG="$REPO_DIR/${HOSTNAME_ARG}.nix"
TARGET_CONFIG="/etc/nixos/configuration.nix"

if [[ ! -f "$HOST_CONFIG" ]]; then
  echo "ERROR: missing host config for '$HOSTNAME_ARG': $HOST_CONFIG" >&2
  exit 1
fi

echo "==> First setup for host '$HOSTNAME_ARG'"

echo "==> Installing $HOST_CONFIG -> $TARGET_CONFIG"
sudo install -m 0644 "$HOST_CONFIG" "$TARGET_CONFIG"

echo "==> Running nixos-rebuild switch"
sudo nixos-rebuild switch

echo "==> Installing Flatpak applications"
"$SCRIPT_DIR/install-flatpaks.sh"

echo "==> Applying GNOME user defaults"
"$SCRIPT_DIR/apply-gnome-defaults.sh" "$HOSTNAME_ARG"

echo "==> Installing user-level Work Git sync job"
install_work_git_sync() {
  local bin_dir="$HOME/.local/bin"
  local unit_dir="$HOME/.config/systemd/user"
  local installed_script="$bin_dir/sync-work-git-repos.sh"

  mkdir -p "$bin_dir" "$unit_dir"

echo "==> Ensuring Work directory exists"
mkdir -p "$HOME/Documents/Work"

  install -m 0755 "$SCRIPT_DIR/sync-work-git-repos.sh" "$installed_script"

  cat > "$unit_dir/work-git-sync.service" <<'EOF'
[Unit]
Description=Fetch and fast-forward Git repositories under Documents/Work

[Service]
Type=oneshot
Environment=WORK_ROOT=%h/Documents/Work
ExecStart=%h/.local/bin/sync-work-git-repos.sh
EOF

  cat > "$unit_dir/work-git-sync.timer" <<'EOF'
[Unit]
Description=Run Work Git repository sync after login

[Timer]
OnStartupSec=30s
Unit=work-git-sync.service

[Install]
WantedBy=timers.target
EOF

  systemctl --user daemon-reload
  systemctl --user enable --now work-git-sync.timer
}
install_work_git_sync

echo "==> First setup complete for host '$HOSTNAME_ARG'"
