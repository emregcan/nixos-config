# NixOS Config

Personal flake-based NixOS configurations and first-setup scripts.

This repository is intended to live directly at `/etc/nixos/`. All NixOS commands run directly against `/etc/nixos` with `sudo`; there is no file-copying deploy script.

## Repository layout

```text
/etc/nixos/
├── flake.nix
├── flake.lock
├── hosts/
│   ├── aegis/
│   │   ├── configuration.nix
│   │   └── hardware-configuration.nix
│   └── lotus/
│       ├── configuration.nix
│       └── hardware-configuration.nix
├── scripts/
│   ├── first-setup.sh
│   ├── install-flatpaks.sh
│   ├── apply-gnome-defaults.sh
│   └── sync-work-git-repos.sh
├── .gitignore
├── LICENSE
└── README.md
```

## Day-to-day usage

Edit files directly under `/etc/nixos/` (with `sudo`) and rebuild using the flake:

```bash
# Auto-detects host from current hostname
sudo nixos-rebuild switch --flake /etc/nixos

# Or specify the host explicitly
sudo nixos-rebuild switch --flake /etc/nixos#aegis
sudo nixos-rebuild switch --flake /etc/nixos#lotus
```

Update flake inputs (`flake.lock`):

```bash
sudo nix flake update --flake /etc/nixos
```

## First setup (fresh install)

Used **once** after a fresh NixOS install. Run it as your **normal user** (not with `sudo`); only `nixos-rebuild` inside the script invokes `sudo`.

1. Generate the machine's hardware configuration and place it in the host directory:

   ```bash
   sudo nixos-generate-config
   sudo cp /etc/nixos/hardware-configuration.nix /etc/nixos/hosts/<hostname>/hardware-configuration.nix
   sudo git -C /etc/nixos add hosts/<hostname>/hardware-configuration.nix
   ```

2. Run first setup:

   ```bash
   /etc/nixos/scripts/first-setup.sh lotus
   /etc/nixos/scripts/first-setup.sh aegis
   ```

The script:

1. Verifies it is not run as root.
2. Validates that `hosts/<hostname>/configuration.nix` and `hosts/<hostname>/hardware-configuration.nix` exist and that `hardware-configuration.nix` is tracked by Git.
3. Runs `sudo nixos-rebuild switch --flake /etc/nixos#<hostname>`.
4. Runs Flatpak installation via `scripts/install-flatpaks.sh`.
5. Applies GNOME one-time user defaults via `scripts/apply-gnome-defaults.sh <hostname>`.
6. Installs `~/.local/bin/sync-work-git-repos.sh` and the user-level `work-git-sync.service` / `work-git-sync.timer`.
7. Enables the Git sync timer so it runs shortly after login.

First setup never makes Git commits.

## Hardware configuration

Because Nix flakes only include Git-tracked files, each host's generated `hardware-configuration.nix` is stored at:

```text
hosts/<hostname>/hardware-configuration.nix
```

It is generated once during initial installation with `sudo nixos-generate-config` and committed unchanged for that specific host. Do **not** overwrite one machine's `hardware-configuration.nix` with another machine's file.

## Flatpak

Flatpak installation is handled by `scripts/install-flatpaks.sh`. It adds Flathub (if missing) and installs the applications. It is invoked automatically by `first-setup.sh`, and can also be run on its own.

## GNOME user defaults

GNOME one-time user defaults are handled by:

```bash
./scripts/apply-gnome-defaults.sh <hostname>
```

It applies the common window button layout and enables the per-host GNOME extensions in the user session. It must **not** be run with `sudo`. Extension packages are installed declaratively through each host's `configuration.nix`.

## Git repository sync

After login, Git repositories under `~/Documents/Work` are fetched and fast-forward pulled through a user-level systemd timer (`work-git-sync.timer` → `work-git-sync.service` → `~/.local/bin/sync-work-git-repos.sh`).

The sync script is deliberately conservative: it never merges, rebases, stashes, switches branches, discards local changes, or auto-resolves conflicts. Activity is logged to:

```text
~/.local/state/nixos-config/work-git-sync.log
```

The root directory defaults to `~/Documents/Work` and can be overridden with `WORK_ROOT`.

## Notes

This is a personal NixOS configuration repository shared as a reference. Before applying it to another system, review the hostname, user account, desktop environment, services, packages, Flatpak list, and hardware configuration.

## License

MIT License. Provided as-is, without warranty.
