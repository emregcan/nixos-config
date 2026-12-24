#!/usr/bin/env bash
set -euo pipefail

# One-time first-install setup for a fresh NixOS machine.
#
# Run this script as your normal user (NOT with sudo). Only nixos-rebuild
# invokes sudo; Flatpak, GNOME defaults, and the user-level systemd timer
# must run in your user session.
#
# For day-to-day configuration updates, use:
#   sudo nixos-rebuild switch --flake /etc/nixos
#
# Usage:
#   ./scripts/first-setup.sh <hostname>
#
# Steps:
#   1. Validate hosts/<hostname>/configuration.nix and
#      hosts/<hostname>/hardware-configuration.nix exist (and are git-tracked).
#   2. Run sudo nixos-rebuild switch --flake <repo>#<hostname>.
#   3. Install Flatpak applications.
#   4. Apply GNOME one-time user defaults.
#   5. Install and enable the user-level Work Git sync systemd timer.

# Resolve the repository directory from the script location, not the CWD.
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"

usage() {
  echo "Usage: $0 <hostname>" >&2
}

if [[ "${EUID:-$(id -u)}" -eq 0 ]]; then
  echo "ERROR: do not run this script with sudo; it invokes sudo only for nixos-rebuild." >&2
  exit 1
fi

if [[ $# -ne 1 ]]; then
  usage
  exit 1
fi

HOSTNAME_ARG="$1"
HOST_DIR="$REPO_DIR/hosts/$HOSTNAME_ARG"
HOST_CONFIG="$HOST_DIR/configuration.nix"
HOST_HARDWARE="$HOST_DIR/hardware-configuration.nix"

if [[ ! -f "$HOST_CONFIG" ]]; then
  echo "ERROR: missing host config for '$HOSTNAME_ARG': $HOST_CONFIG" >&2
  exit 1
fi

if [[ ! -f "$HOST_HARDWARE" ]]; then
  echo "ERROR: missing hardware config for '$HOSTNAME_ARG': $HOST_HARDWARE" >&2
  echo "Generate it on this machine with 'sudo nixos-generate-config' and place it at:" >&2
  echo "  $HOST_HARDWARE" >&2
  echo "Then stage it with 'git add hosts/$HOSTNAME_ARG/hardware-configuration.nix' before running this script." >&2
  exit 1
fi

if ! git -C "$REPO_DIR" ls-files --error-unmatch "hosts/$HOSTNAME_ARG/hardware-configuration.nix" >/dev/null 2>&1; then
  echo "ERROR: $HOST_HARDWARE is not tracked by Git." >&2
  echo "Nix flakes ignore untracked files. Stage it with:" >&2
  echo "  sudo git -C $REPO_DIR add hosts/$HOSTNAME_ARG/hardware-configuration.nix" >&2
  exit 1
fi

echo "==> First setup for host '$HOSTNAME_ARG'"

echo "==> Running nixos-rebuild switch --flake $REPO_DIR#$HOSTNAME_ARG"
sudo nixos-rebuild switch --flake "$REPO_DIR#$HOSTNAME_ARG"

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
