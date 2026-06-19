# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  # Laptop hardware / firmware
  hardware.enableRedistributableFirmware = true;

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  # Laptop power / thermal management
  services.thermald.enable = true;
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 5;
  boot.loader.efi.canTouchEfiVariables = true;

  # Automatic Nix garbage collection.
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 28d";
  };

  networking.hostName = "lotus"; # Define your hostname.

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Europe/Istanbul";

  # Select internationalisation properties.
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

  # Enable the X11 windowing system.
  services.xserver.enable = true;

  # Enable the GNOME Desktop Environment.
  services.desktopManager.gnome.enable = true;
  services.displayManager.gdm.enable = true;

  # Auto-login after LUKS unlock.
  services.displayManager.autoLogin = {
    enable = true;
    user = "emreg";
  };

  programs.dconf.enable = true;

  programs.dconf.profiles.user.databases = [
    {
      settings = {
        "org/gnome/shell" = {
          enabled-extensions = [
            "dash-to-dock@micxgx.gmail.com"
            "clipboard-history@alexsaveau.dev"
          ];
        };

        "org/gnome/desktop/wm/preferences" = {
          button-layout = ":minimize,maximize,close";
        };
      };
    }
  ];

  # Remove unused GNOME default applications from the installed desktop profile.
  # Keep core GNOME tools such as Settings, Files, Console, Calculator,
  # System Monitor, Disk Utility, document viewer, and image viewer available.
  environment.gnome.excludePackages = with pkgs; [
    epiphany      # GNOME Web
    geary         # Mail
    gnome-maps
    gnome-music
    gnome-tour
    gnome-contacts
    gnome-connections
    simple-scan
  ];

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "tr";
    variant = "";
  };

  # Configure console keymap
  console.keyMap = "trq";

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."emreg" = {
    isNormalUser = true;
    description = "emreg";
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
  };

  # Install Firefox through NixOS.
  programs.firefox.enable = true;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # Enable flakes
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # Tailscale
  services.tailscale.enable = true;

  # Flatpak support
  services.flatpak.enable = true;

  environment.systemPackages = with pkgs; [
  # Core CLI
  git
  git-lfs
  tree
  wget
  curl
  unzip
  ripgrep
  fd
  pciutils
  usbutils

  # Editors
  nano
  zed-editor

  # Development
  python314
  go_1_26
  gcc

  # CAD
  freecad

  # GNOME extensions
  gnomeExtensions.dash-to-dock
  gnomeExtensions.clipboard-history

  ];

  # Enable nix-ld for prebuilt dynamically linked Linux binaries.
  # This helps external tools and editor plugins that expect a standard
  # Linux dynamic linker path instead of NixOS store-based linking.
  programs.nix-ld.enable = true;

  programs.nix-ld.libraries = with pkgs; [
    stdenv.cc.cc
    zlib
    openssl
    glib
    nss
    nspr
    dbus
    libxkbcommon
    freetype
    fontconfig
    libx11
    libxext
    libxi
    libxrender
    libxtst
    libxcb
    alsa-lib
  ];

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.05"; # Did you read the comment?

}
