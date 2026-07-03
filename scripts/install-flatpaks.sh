#!/usr/bin/env bash
set -euo pipefail

# Install the Flatpak applications used across my machines.
# This is the executable source for Flatpak installation; flatpak_apps.md
# is kept only as human-readable documentation.

FLATHUB_URL="https://dl.flathub.org/repo/flathub.flatpakrepo"

APPS=(
  org.blender.Blender
  org.gimp.GIMP
  org.godotengine.Godot
  com.transmissionbt.Transmission
  org.inkscape.Inkscape
  it.fabiodistasio.AntaresSQL
  org.mozilla.Thunderbird
  org.onlyoffice.desktopeditors
  net.cozic.joplin_desktop
  org.freecad.FreeCAD
  com.github.tchx84.Flatseal
)

echo "==> Ensuring Flathub remote is configured"
flatpak remote-add --if-not-exists flathub "$FLATHUB_URL"

echo "==> Installing Flatpak applications from Flathub"
# A single install call is idempotent: already-installed apps are left as-is.
flatpak install flathub -y "${APPS[@]}"

echo "==> Flatpak installation complete"
