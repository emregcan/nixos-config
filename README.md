# NixOS Config

Personal NixOS configuration files and deployment scripts.

This repository contains my personal NixOS configurations for my machines. The goal is to keep each host configuration versioned in Git, while deploying the correct host file to `/etc/nixos/configuration.nix` before running `nixos-rebuild switch`.

The workflow is split into two flows:

* **First setup** — run once after a fresh NixOS install (`scripts/first-setup.sh`).
* **Normal later deploy** — run for day-to-day config changes (`scripts/deploy-current-host.sh`).

## Repository contents

```text
nixos-config/
├── aegis.nix
├── lotus.nix
├── flatpak_apps.md
├── scripts/
│   ├── first-setup.sh
│   ├── deploy-current-host.sh
│   ├── install-flatpaks.sh
│   ├── apply-gnome-defaults.sh
│   └── sync-work-git-repos.sh
├── .gitignore
├── LICENSE
└── README.md
```

## First setup (fresh install)

Used **once** after a fresh NixOS install. It installs the host config,
rebuilds the system, installs Flatpak apps, applies GNOME one-time user
defaults, and installs the user-level Work Git sync timer.

```bash
./scripts/first-setup.sh lotus
./scripts/first-setup.sh aegis
```

The script:

1. Requires exactly one hostname argument.
2. Validates that `<hostname>.nix` exists in the repository.
3. Installs that host config to `/etc/nixos/configuration.nix`.
4. Runs `sudo nixos-rebuild switch`.
5. Runs Flatpak installation via `scripts/install-flatpaks.sh`.
6. Applies GNOME one-time user defaults via `scripts/apply-gnome-defaults.sh <hostname>`.
7. Installs `~/.local/bin/sync-work-git-repos.sh` and the user-level
   `work-git-sync.service` / `work-git-sync.timer`.
8. Enables the Git sync timer so it runs shortly after login.

First setup never makes Git commits.

## Normal later deploy

Used for later Nix configuration changes, once the system is already
installed and the hostname is already correct.

```bash
./scripts/deploy-current-host.sh
./scripts/deploy-current-host.sh "feat(nixos): update lotus configuration"
```

The script detects the current hostname with `hostname -s`, selects the
matching host configuration, copies it to `/etc/nixos/configuration.nix`,
and runs `sudo nixos-rebuild switch`. If a commit message is provided as
the first argument, it also commits the repository changes.

## Flatpak

Flatpak installation is handled by:

```text
scripts/install-flatpaks.sh
```

This script adds Flathub (if missing) and installs the applications. It is
invoked automatically by `first-setup.sh`, and can also be run on its own.

`flatpak_apps.md` is kept only as human-readable documentation; the
executable source of truth for Flatpak installation is the script.

## GNOME user defaults

GNOME one-time user defaults are handled by:

```text
scripts/apply-gnome-defaults.sh <hostname>
```

It applies the common window button layout and enables the per-host GNOME
extensions in the user session. It must **not** be run with sudo. The GNOME
extension packages themselves are still installed declaratively through the
host Nix files; this script only enables them once for the user.

## Git repository sync

After login, Git repositories under:

```text
~/Documents/Work
```

are fetched and fast-forward pulled through a user-level systemd timer
(`work-git-sync.timer` → `work-git-sync.service` →
`~/.local/bin/sync-work-git-repos.sh`).

The sync script is deliberately conservative. It **never** merges, rebases,
stashes, switches branches, discards local changes, or auto-resolves
conflicts. Repositories that are dirty, detached, without an upstream,
ahead-only, or diverged are skipped after fetch. Activity is logged to:

```text
~/.local/state/nixos-config/work-git-sync.log
```

The root directory defaults to `~/Documents/Work` and can be overridden with
the `WORK_ROOT` environment variable.

## Hostname-based deployment

`deploy-current-host.sh` expects the current hostname to match a Nix file in
the repository.

```text
aegis  -> aegis.nix
lotus  -> lotus.nix
```

If the current hostname does not have a matching file, deployment fails
instead of copying the wrong configuration.

## Configuration model

The repository is the source of truth for editable NixOS configuration files.

```text
~/Documents/nixos-config/<hostname>.nix
        ↓
/etc/nixos/configuration.nix
        ↓
sudo nixos-rebuild switch
```

`/etc/nixos/configuration.nix` is treated as the deployed system copy. Manual
edits should be made in the repository host file instead.

## Hardware configuration warning

`hardware-configuration.nix` must remain machine-generated:

```bash
sudo nixos-generate-config
```

Do **not** replace another machine's generated
`/etc/nixos/hardware-configuration.nix` with a file from this repository.

## Notes

This is a personal NixOS configuration repository. It is shared as a reference
and may not be suitable for other machines.

Before applying it to another system, review the configuration carefully,
especially:

* hostname
* user account settings
* desktop environment settings
* enabled services
* installed packages
* Flatpak application list
* hardware-specific assumptions

## License

This repository is licensed under the MIT License.

The configuration and scripts are provided as-is, without warranty. Use them
at your own risk.
