{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];

  # Hyper-V Generation 2 / UEFI boot
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 5;
  boot.loader.efi.canTouchEfiVariables = true;

  # Hyper-V integration services and drivers
  virtualisation.hypervGuest.enable = true;

  networking.hostName = "nixvm";
  networking.useDHCP = true;

  time.timeZone = "Europe/Istanbul";

  i18n.defaultLocale = "en_US.UTF-8";
  console.keyMap = "trq";

  users.users.emreg = {
    isNormalUser = true;
    description = "Emre";
    extraGroups = [
      "wheel"
    ];
  };

  services.openssh = {
    enable = true;

    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = true;
    };
  };

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 28d";
  };

  environment.systemPackages = with pkgs; [
    git
    git-lfs
    curl
    wget
    nano
    neovim
    tmux
    tree
    ripgrep
    fd
    unzip
  ];
  
  system.stateVersion = "26.05";
}