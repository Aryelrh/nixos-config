#===============================================================================
# PROBOOK — HP ProBook
#===============================================================================

{ pkgs, ... }:

{
  imports = [
    ./hardware-configuration-probook.nix
    ../../modules/nixos/common.nix
    ../../modules/nixos/cinnamon.nix
    ../../modules/nixos/nintendo-switch.nix
  ];

  #=============================================================================
  # BOOT & KERNEL
  #=============================================================================

  boot.kernelPackages = pkgs.linuxPackages_zen;

  boot.kernelParams = [
    "pcie_aspm=force"          # Aggressive PCIe power saving
  ];

  #=============================================================================
  # FIRMWARE
  #=============================================================================

  hardware.enableRedistributableFirmware = true;

  #=============================================================================
  # NETWORKING
  #=============================================================================

  networking.hostName = "probook";
  networking.networkmanager.enable = true;

  #=============================================================================
  # CONTAINERS
  #=============================================================================

  virtualisation.podman.enable = true;

  #=============================================================================
  # POWER & KEYRING
  #=============================================================================

  services.power-profiles-daemon.enable = true;

  security.pam.services.lightdm.enableGnomeKeyring = true;

  #=============================================================================
  # KEYBOARD
  #=============================================================================

  # Español estilo macOS: @ con Alt+2 y tildes con Alt (Alt+E -> á)
  services.xserver.xkb = {
    layout = "es-mac";
    extraLayouts.es-mac = {
      description = "Spanish (Mac-style, accents via Alt)";
      languages = [ "spa" ];
      symbolsFile = ./es-mac.xkb;
    };
  };

  console.keyMap = "es";

  #=============================================================================
  # AUDIO & BLUETOOTH
  #=============================================================================

  hardware.bluetooth.enable = true;

  #=============================================================================
  # MEMORY
  #=============================================================================

  zramSwap = {
    enable = true;
    memoryPercent = 20;
  };

  swapDevices = [
    { device = "/swapfile"; size = 2048; }
  ];

  services.earlyoom = {
    enable = true;
    freeMemThreshold = 10;
    freeSwapThreshold = 15;
  };

  # earlyoom ya hace este trabajo con umbrales propios; oomd solo duplicaba.
  systemd.oomd.enable = false;

  #=============================================================================
  # USER
  #=============================================================================

  users.users.aryel = {
    isNormalUser = true;
    description = "aryel";
    extraGroups = [ "networkmanager" "wheel" "audio" "video" "plugdev" ];
  };

  #=============================================================================
  # SYSTEM SERVICES & PACKAGES
  #=============================================================================

  services.ratbagd.enable = true;
  programs.nix-ld.enable = true;

  environment.systemPackages = with pkgs; [
    libratbag
    piper
    ntfs3g
    libmtp
    android-file-transfer
    brave
    git
    podman-compose
    kitty
    adwaita-icon-theme
    wget
    fastfetch
    acpi
    unzip
    unrar
    p7zip
    pavucontrol
    mpv
    cmus
    vlc
    system-config-printer
    dosbox
    gsettings-desktop-schemas
    gnome-screenshot # backend de los shortcuts de captura de Cinnamon
    nodejs_22
  ];

  fonts.packages = with pkgs; [
    jetbrains-mono
  ];

  #=============================================================================
  # SHELL
  #=============================================================================

  programs.starship = {
    enable = true;
    settings = {
      add_newline = false;
      character = {
        success_symbol = "[➜](bold green)";
        error_symbol = "[➜](bold red)";
      };
    };
  };

  services.openssh.enable = true;

  #=============================================================================
  # STATE VERSION
  #=============================================================================

  system.stateVersion = "26.05";
}
