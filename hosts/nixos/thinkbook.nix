#===============================================================================
# THINKBOOK — Lenovo ThinkBook (hostname: nixos)
#===============================================================================

{ pkgs, inputs, ... }:

{
  imports = [
    ./hardware-configuration-thinkbook.nix
    ../../modules/nixos/common.nix
    ../../modules/nixos/gnome.nix
    ../../modules/nixos/nintendo-switch.nix
  ];

  #=============================================================================
  # BOOT & KERNEL
  #=============================================================================

  boot.kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-bore-x86_64-v3;

  nix.settings.substituters = [ "https://attic.xuyh0120.win/lantian" ];
  nix.settings.trusted-public-keys = [ "lantian:EeAUQ+W+6r7EtwnmYjeVwx5kOGEBpjlBfPlzGlTNvHc=" ];

  boot.kernelParams = [
    "i915.enable_psr=1"        # Panel Self Refresh — battery
    "i915.enable_fbc=1"        # Framebuffer compression
    "i915.enable_dc=1"         # Deep display power states
    "nvme.noacpi=1"            # NVMe ACPI conflict workaround
    "pcie_aspm=force"          # Aggressive PCIe power saving
    "mitigations=off"
    "nowatchdog"
    "split_lock_detect=off"
    "transparent_hugepage=madvise"
  ];

  #=============================================================================
  # NETWORKING
  #=============================================================================

  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  #=============================================================================
  # OVERLAYS
  #=============================================================================

  nixpkgs.overlays = [
    inputs.nix-cachyos-kernel.overlays.pinned
  ];

  # Discord RPC — Flatpak rich presence
  system.activationScripts.flatpak-discord-rpc = ''
    ${pkgs.flatpak}/bin/flatpak override --filesystem=xdg-run/discord-ipc-* || true
    ${pkgs.flatpak}/bin/flatpak override --filesystem=xdg-run/app/com.discordapp.Discord:create || true
  '';

  #=============================================================================
  # POWER & KEYRING
  #=============================================================================

  services.power-profiles-daemon.enable = true;

  security.pam.services.greetd.enableGnomeKeyring = true;
  security.pam.services.sddm.enableGnomeKeyring = true;

  programs.git = {
    enable = true;
    config = {
      credential.helper = "/run/current-system/sw/bin/git-credential-libsecret";
    };
  };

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
  hardware.steam-hardware.enable = true;

  programs.steam = {
    enable = true;
    extraCompatPackages = with pkgs; [
      proton-ge-bin
    ];
  };

  #=============================================================================
  # USER
  #=============================================================================

  users.users.aryel = {
    isNormalUser = true;
    description = "aryel";
    extraGroups = [ "networkmanager" "wheel" "audio" "video" "docker" "plugdev" ];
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
    gitFull
    wget
    fastfetch
    acpi
    unzip
    unrar
    p7zip
    lazyspotify
    gnome-keyring
    libsecret
    brave
    power-profiles-daemon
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

  services.printing = {
    enable = true;
    drivers = [ pkgs.epson-escpr2 ];
  };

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
