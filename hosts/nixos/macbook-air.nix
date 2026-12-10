#===============================================================================
# MACBOOK AIR — MacBook Air 2015
#===============================================================================

{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration-macbook-air.nix
    ../../modules/nixos/common.nix
    ../../modules/nixos/cinnamon.nix
    ../../modules/nixos/nintendo-switch.nix
  ];

  #=============================================================================
  # BOOT & KERNEL
  #=============================================================================

  boot.kernelPackages = pkgs.linuxPackages_zen;

  boot.kernelParams = [
    "i915.enable_psr=1"        # Panel Self Refresh — battery
    "i915.enable_fbc=1"        # Framebuffer compression
    "i915.enable_dc=1"         # Deep display power states
    "pcie_aspm=force"          # Aggressive PCIe power saving
  ];

  #=============================================================================
  # WIFI — Broadcom BCM4360 (out-of-tree broadcom_sta)
  #=============================================================================

  boot.initrd.kernelModules = [ "wl" ];
  boot.extraModulePackages = [ config.boot.kernelPackages.broadcom_sta ];
  boot.blacklistedKernelModules = [ "b43" "ssb" "brcmfmac" "brcmsmac" "bcma" ];

  nixpkgs.config.permittedInsecurePackages = [
    "broadcom-sta-6.30.223.271-63-7.3.4"
    "broadcom-sta-6.30.223.271-59-7.0.12"
  ];

  #=============================================================================
  # FIRMWARE
  #=============================================================================

  hardware.enableRedistributableFirmware = true;

  # Webcam FaceTime HD (Broadcom 1570): driver + firmware/calibration from macOS.
  hardware.facetimehd = {
    enable = true;
    withCalibration = true;
  };

  #=============================================================================
  # NETWORKING
  #=============================================================================

  networking.hostName = "macbook-air";
  networking.networkmanager.enable = true;

  #=============================================================================
  # OVERLAYS
  #=============================================================================

  nixpkgs.overlays = [
    (final: prev: {
      # facetimehd 0.7.0.2 usa strncpy(), eliminado de los headers del kernel
      # desde 6.10 (implicit declaration = error). strscpy() es equivalente en
      # este uso: copia la cadena y garantiza el NUL final.
      linuxPackages_zen = prev.linuxPackages_zen.extend (lfinal: lprev: {
        facetimehd = lprev.facetimehd.overrideAttrs (old: {
          postPatch = (old.postPatch or "") + ''
            substituteInPlace fthd_v4l2.c \
              --replace-fail 'strncpy(fmt->description, desc, sizeof(fmt->description));' \
                             'strscpy(fmt->description, desc, sizeof(fmt->description));'
          '';
        });
      });
    })
  ];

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
  # INTERNAL SD READER — recuperación tras suspender
  #=============================================================================

  # El lector SD interno es un dispositivo USB (05ac:8406). Al reanudar de S3
  # el firmware lo desconecta y el kernel no lo reenumera; se rehabilita solo
  # ese puerto USB 3.0 para forzar la re-enumeración.
  powerManagement.resumeCommands = ''
    reader_present=0
    for dev in /sys/bus/usb/devices/*; do
      if [ -f "$dev/idVendor" ] \
         && [ "$(${pkgs.coreutils}/bin/cat "$dev/idVendor")" = "05ac" ] \
         && [ "$(${pkgs.coreutils}/bin/cat "$dev/idProduct")" = "8406" ]; then
        reader_present=1
      fi
    done

    if [ "$reader_present" -eq 0 ]; then
      usb3_port=""
      for root in /sys/bus/usb/devices/usb*; do
        case "$(${pkgs.coreutils}/bin/cat "$root/speed" 2>/dev/null)" in
          5000|10000|20000) ;;
          *) continue ;;
        esac
        name=''${root##*/}
        bus=$(${pkgs.coreutils}/bin/cat "$root/busnum")
        port="$root/$bus-0:1.0/$name-port3"
        if [ -e "$port/disable" ]; then
          usb3_port="$port"
          break
        fi
      done

      if [ -n "$usb3_port" ] && [ -w "$usb3_port/disable" ]; then
        echo 1 > "$usb3_port/disable" || true
        ${pkgs.coreutils}/bin/sleep 1
        echo 0 > "$usb3_port/disable" || true
        echo "lector SD interno: puerto re-habilitado tras reanudar"
      fi
    fi
  '';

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
  # UDEV — teclado retroiluminado
  #=============================================================================

  services.udev.extraRules = ''
    # Keyboard backlight (MacBook Air) — escritura para el grupo "users"
    # (sysfs sMC::kbd_backlight está controlado por el driver applesmc)
    KERNEL=="smc::kbd_backlight", SUBSYSTEM=="leds", ACTION=="add|change", \
      RUN+="${pkgs.coreutils}/bin/chgrp users /sys/class/leds/smc::kbd_backlight/brightness", \
      RUN+="${pkgs.coreutils}/bin/chmod g+w /sys/class/leds/smc::kbd_backlight/brightness"
  '';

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
