#!/usr/bin/env bash
set -euo pipefail

# Apply one-time GNOME user-session defaults for a given host.
# This runs in the user session; it must NOT be run with sudo.

usage() {
  echo "Usage: $0 <hostname>" >&2
  echo "  <hostname> must be one of: aegis, lotus" >&2
}

if [[ $# -ne 1 ]]; then
  usage
  exit 1
fi

HOSTNAME_ARG="$1"

# Common GNOME defaults applied on every host.
echo "==> Applying common GNOME defaults"
gsettings set org.gnome.desktop.wm.preferences button-layout ':minimize,maximize,close'

# Per-host GNOME extension UUIDs to enable.
case "$HOSTNAME_ARG" in
  aegis)
    EXTENSIONS=(
      "dash-to-dock@micxgx.gmail.com"
      "tiling-assistant@leleat-on-github"
      "clipboard-history@alexsaveau.dev"
    )
    ;;
  lotus)
    EXTENSIONS=(
      "dash-to-dock@micxgx.gmail.com"
      "clipboard-history@alexsaveau.dev"
    )
    ;;
  *)
    echo "Unknown hostname '$HOSTNAME_ARG'; no GNOME extensions to enable." >&2
    usage
    exit 1
    ;;
esac

echo "==> Enabling GNOME extensions for host '$HOSTNAME_ARG'"

# Snapshot the list of known extensions once for availability checks.
available_extensions="$(gnome-extensions list 2>/dev/null || true)"

for ext in "${EXTENSIONS[@]}"; do
  if ! grep -Fxq "$ext" <<<"$available_extensions"; then
    echo "WARNING: extension '$ext' is not available in 'gnome-extensions list'; skipping." >&2
    continue
  fi

  if gnome-extensions enable "$ext"; then
    echo "  enabled: $ext"
  else
    echo "WARNING: failed to enable extension '$ext'; continuing." >&2
  fi
done

echo "==> GNOME defaults applied for host '$HOSTNAME_ARG'"
