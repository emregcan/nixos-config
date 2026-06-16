{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];

  # Bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Nix
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  nixpkgs.config.allowUnfree = true;

  # Host / networking
  networking.hostName = "devbox";
  networking.networkmanager.enable = true;

  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "no";
    };
  };

  services.tailscale.enable = true;

  networking.firewall = {
    enable = true;
    allowedTCPPorts = [ 22 ];
    allowedUDPPorts = [ ];
  };

  # Locale / keyboard
  time.timeZone = "Europe/Istanbul";

  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "tr_TR.UTF-8";
    LC_IDENTIFICATION = "tr_TR.UTF-8";
    LC_MEASUREMENT = "tr_TR.UTF-8";
    LC_MONETARY = "tr_TR.UTF-8";
    LC_NAME = "tr_TR.UTF-8";
    LC_NUMERIC = "tr_TR.UTF-8";
    LC_PAPER = "tr_TR.UTF-8";
    LC_TELEPHONE = "tr_TR.UTF-8";
    LC_TIME = "tr_TR.UTF-8";
  };

  console.keyMap = "trq";

  # User
  users.users.emreg = {
    isNormalUser = true;
    description = "emreg";
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
  };

  # Generic Linux binary support
  #
  # Needed for tools installed into ~/.local/bin that are not packaged
  # directly by NixOS, such as Cursor Agent's installer binary.
  programs.nix-ld.enable = true;

  # Add ~/.local/bin to PATH for user-installed CLI tools.
  environment.localBinInPath = true;

  # Default editor
  environment.variables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
  };

  # System packages
  environment.systemPackages = with pkgs; [
    # Languages / runtimes
    python3
    go

    # CAD / Parametron
    freecad

    # AI / editor tooling
    codex
    opencode

    # Core CLI tools
    wget
    git
    neovim
    yazi
    lazygit
    tmux

    # Search / navigation
    ripgrep
    fd
    fzf
    tree

    # Better terminal UX
    eza
    bat
  ];

  # Keep this at the release used for the first install.
  system.stateVersion = "26.05";
}