#===============================================================================
# MACBOOK — MacBook Pro 2019 (Intel, T2 chip)
#===============================================================================

{ pkgs, ... }:

{
  imports = [
    ./hardware-configuration-macbook.nix
    ../../modules/nixos/common.nix
    ../../modules/nixos/gnome.nix
  ];

  #=============================================================================
  # BOOT & KERNEL
  #=============================================================================

  boot.kernelPackages = pkgs.linuxPackages_zen;

  boot.kernelParams = [
    "apple_iommu=force"          # Required for T2 audio (apple-bce)
  ];

  #=============================================================================
  # NETWORKING
  #=============================================================================

  networking.hostName = "macbook";
  networking.networkmanager.enable = true;

  #=============================================================================
  # OVERLAYS
  #=============================================================================

  nixpkgs.overlays = [
    (final: prev: {
      lazyspotify = prev.callPackage ../../pkgs/lazyspotify.nix {};
    })
  ];

  #=============================================================================
  # APPLE T2 HARDWARE SUPPORT
  #=============================================================================

  # shortcut: sin soporte T2 (audio/teclado) porque nixos-hardware apple-t2
  # reemplaza el kernel por linux-t2; añadirlo cuando haga falta.
  hardware.enableRedistributableFirmware = true;

  #=============================================================================
  # KEYRING
  #=============================================================================

  security.pam.services.greetd.enableGnomeKeyring = true;
  security.pam.services.sddm.enableGnomeKeyring = true;

  #=============================================================================
  # KEYBOARD
  #=============================================================================

  services.xserver.xkb = {
    layout = "us";
    variant = "intl";
  };

  console.keyMap = "us-acentos";

  #=============================================================================
  # CONTAINERS
  #=============================================================================

  virtualisation.docker = {
    enable = true;
    daemon.settings = {
      bridge = "none";
      iptables = false;
      default-address-pools = [
        { base = "10.200.0.0/16"; size = 24; }
      ];
    };
  };

  #=============================================================================
  # GAMING
  #=============================================================================

  programs.xwayland.enable = true;
  programs.gamescope.enable = true;

  #=============================================================================
  # USER
  #=============================================================================

  users.users.aryel = {
    isNormalUser = true;
    description = "aryel";
    extraGroups = [ "networkmanager" "wheel" "audio" "video" "docker" ];
  };

  #=============================================================================
  # AUDIO & BLUETOOTH
  #=============================================================================

  hardware.bluetooth.enable = true;
  services.blueman.enable = true;

  #=============================================================================
  # MEMORY
  #=============================================================================

  zramSwap = {
    enable = true;
    memoryPercent = 25;
  };

  swapDevices = [
    { device = "/swapfile"; size = 4096; }
  ];

  services.earlyoom = {
    enable = true;
    freeMemThreshold = 5;
    freeSwapThreshold = 10;
  };

  #=============================================================================
  # SYSTEM SERVICES & PACKAGES
  #=============================================================================

  nixpkgs.config.permittedInsecurePackages = [
    "electron-38.8.4"
  ];

  services.seatd.enable = true;
  services.ollama.enable = true;
  programs.nix-ld.enable = true;

  environment.systemPackages = with pkgs; [
    kitty
    adwaita-icon-theme
    git
    wget
    fastfetch
    unzip
    unrar
    p7zip
    lazyspotify
    gnome-keyring
    libsecret
    brave
    ntfs3g
    exfat
    nautilus
    gsettings-desktop-schemas
    gtk3
  ];

  environment.sessionVariables = {
    ELECTRON_OZONE_PLATFORM_HINT = "auto";
  };

  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-color-emoji
    noto-fonts-cjk-sans
    nerd-fonts.jetbrains-mono
  ];

  services.printing.enable = true;

  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  #=============================================================================
  # STATE VERSION
  #=============================================================================

  system.stateVersion = "25.11";
}
