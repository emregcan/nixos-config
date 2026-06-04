# mynixconfig

Personal NixOS desktop configuration and setup notes.

This repository contains my personal NixOS configuration for my desktop machine, `Aegis`. It is intended to make a fresh NixOS desktop installation reproducible with a small set of files and manual post-install steps.

## Repository contents

```text
mynixconfig/
├── aegis.nix
├── flatpak_apps.md
├── LICENSE
└── README.md
```

## Files

### `aegis.nix`

Main NixOS configuration for my desktop computer named `Aegis`.

On a target system, this file is intended to be copied as:

```bash
sudo cp aegis.nix /etc/nixos/configuration.nix
```

The generated `/etc/nixos/hardware-configuration.nix` file should remain machine-specific and should not be replaced by this repository.

### `flatpak_apps.md`

Manual Flatpak application installation list.

This file contains the Flatpak commands used after the base NixOS configuration is applied. Flatpak applications are installed manually instead of being installed directly from the NixOS configuration.

## Usage

Start with a fresh NixOS installation.

Keep the generated hardware configuration:

```bash
sudo nixos-generate-config
```

Clone this repository:

```bash
git clone https://git.parametron.io/emreg/mynixconfig.git
cd mynixconfig
```

Copy the Aegis configuration:

```bash
sudo cp aegis.nix /etc/nixos/configuration.nix
```

Apply the NixOS configuration:

```bash
sudo nixos-rebuild switch
```

Reboot the system:

```bash
reboot
```

After reboot, install the Flatpak applications manually using the commands in:

```text
flatpak_apps.md
```

## Notes

This is a personal desktop configuration. It is shared as a reference and may not be suitable for other machines.

Before applying it to another system, review the configuration carefully, especially:

- user account settings
    
- hostname
    
- desktop environment settings
    
- enabled services
    
- installed packages
    
- Flatpak application list
    

Do not replace a machine's generated `hardware-configuration.nix` with a file from another system.

## License

This repository is licensed under the MIT License.

The configuration and scripts are provided as-is, without warranty. Use them at your own risk.