{ config, pkgs, lib, ... }:

{
  imports =
    [
      ./hardware-configuration-macbook-air.nix
      ../../modules/nixos/removable-media.nix
    ];

  #=============================================================================
  # BOOT & KERNEL
  #=============================================================================

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages_zen;

  #---------------
  # Kernel parameters — MacBook Air 2015
  #---------------
  boot.kernelParams = [
    "i915.enable_psr=1"        # Panel Self Refresh — battery
    "i915.enable_fbc=1"        # Framebuffer compression
    "i915.enable_dc=1"         # Deep display power states
    "pcie_aspm=force"          # Aggressive PCIe power saving
  ];
  #================================
  # MACBOOK AIR WIFI CONFIG
  #================================

  nixpkgs.config.allowUnfree = true;
  boot.initrd.kernelModules = [ "wl" ];
  boot.extraModulePackages = [ config.boot.kernelPackages.broadcom_sta ];
  boot.blacklistedKernelModules = [ "b43" "ssb" "brcmfmac" "brcmsmac" "bcma" ];
  nixpkgs.config.permittedInsecurePackages = [
    "broadcom-sta-6.30.223.271-63-7.3.4"
#    "broadcom-sta-6.30.223.271-63-7.2.6"
    "broadcom-sta-6.30.223.271-59-7.0.12"
  ];
  #=============================================================================
  # FIRMWARE
  #=============================================================================

  hardware.enableRedistributableFirmware = true;

  #=============================================================================
  # WEBCAM — FaceTime HD (Broadcom 1570, PCI 14e4:1570)
  #=============================================================================

  # Driver out-of-tree (patjak/facetimehd): módulo del kernel + firmware.
  # El firmware y los archivos de calibración se extraen del driver de macOS
  # (unfree) en tiempo de build; withCalibration mejora bastante el color.
  # El módulo se descarga/recarga solo en suspend/resume (lo hace NixOS).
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
  # NIX
  #=============================================================================

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  #--------------------
  # Automatic cleanup
  #--------------------
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };

  nix.settings.auto-optimise-store = true;

  #=============================================================================
  # HOME MANAGER
  #=============================================================================

  home-manager.backupFileExtension = "bak";

  #=============================================================================
  # FLATPAK
  #=============================================================================

  services.flatpak.enable = true;
  systemd.services.flatpak-repo = {
    wantedBy = [ "multi-user.target" ];
    path = [ pkgs.flatpak ];
    script = ''
      flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
    '';
  };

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
  # PODMAN — Replace Docker with Podman
  #=============================================================================

  virtualisation.podman = {
    enable = true;
  };

  #=============================================================================
  # GRAPHICS & 32-BIT
  #=============================================================================

  hardware.graphics.enable32Bit = true;

  #=============================================================================
  # KEYRING & SECRET SERVICE
  #=============================================================================

  # GNOME keyring: provee el Secret Service (org.freedesktop.secrets) que usa
  # git-credential-manager (GitHub). El keyring "login" se desbloquea en el
  # login con la contraseña del usuario via PAM (pam_gnome_keyring), así Git
  # no vuelve a pedir credenciales durante la sesión.
  services.gnome.gnome-keyring.enable = true;
  # dconf must stay enabled: HM's gtk module writes cursor/theme settings
  # through the dconf DBus service during activation
  programs.dconf.enable = true;

  services.power-profiles-daemon.enable = true;

  # Desbloqueo automático del keyring al iniciar sesión
  security.pam.services.login.enableGnomeKeyring = true;
  security.pam.services.lightdm.enableGnomeKeyring = true;

  #=============================================================================
  # TIME / LOCALE / KEYMAP
  #=============================================================================

  time.timeZone = "America/Costa_Rica";

  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "es_CR.UTF-8";
    LC_IDENTIFICATION = "es_CR.UTF-8";
    LC_MEASUREMENT = "es_CR.UTF-8";
    LC_MONETARY = "es_CR.UTF-8";
    LC_NAME = "es_CR.UTF-8";
    LC_NUMERIC = "es_CR.UTF-8";
    LC_PAPER = "es_CR.UTF-8";
    LC_TELEPHONE = "es_CR.UTF-8";
    LC_TIME = "es_CR.UTF-8";
  };

  # Español estilo macOS: @ con Alt+2 y tildes con Alt (Alt+E -> á)
  # Layout custom definido en ./es-mac.xkb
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
  # AUDIO — PipeWire
  #=============================================================================

  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa = {
      enable = true;
      support32Bit = true;
    };
    pulse.enable = true;
    jack.enable = false;
  };

  #=============================================================================
  # BLUETOOTH
  #=============================================================================

  hardware.bluetooth.enable = true;

  #=============================================================================
  # DISK MOUNTING — udisks2 + polkit + gvfs
  #=============================================================================

  # Todo el stack de discos extraíbles (USB, discos externos, SD/microSD,
  # MTP) vive en ../../modules/nixos/removable-media.nix para que las tres
  # máquinas se comporten igual.

  #=============================================================================
  # INTERNAL SD READER — recuperación tras suspender
  #=============================================================================

  # El lector SD interno es un dispositivo USB (05ac:8406) en el puerto 3 del
  # bus USB 3.0. El firmware marca ese puerto como "hardwired": al reanudar de
  # S3 el lector se desconecta y el kernel no lo vuelve a enumerar, así que la
  # ranura queda muerta hasta reiniciar. Al despertar, si el lector ya no está
  # en el bus, deshabilitamos y rehabilitamos SOLO ese puerto para forzar la
  # re-enumeración (no toca teclado, trackpad ni Bluetooth, que van en usb1).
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
  # MEMORY — Zram, Swap, OOM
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
  # UDEV — Nintendo Switch
  #=============================================================================

  services.udev.extraRules = ''
    # Keyboard backlight (MacBook Air) — escritura para el grupo "users"
    # (sysfs sMC::kbd_backlight está controlado por el driver applesmc)
    KERNEL=="smc::kbd_backlight", SUBSYSTEM=="leds", ACTION=="add|change", \
      RUN+="${pkgs.coreutils}/bin/chgrp users /sys/class/leds/smc::kbd_backlight/brightness", \
      RUN+="${pkgs.coreutils}/bin/chmod g+w /sys/class/leds/smc::kbd_backlight/brightness"
    # RCM / APX (payload injection - hekate, TegraRcmGUI, etc.)
    SUBSYSTEM=="usb", ATTRS{idVendor}=="0955", ATTRS{idProduct}=="7321", MODE="0666", GROUP="plugdev"
    # Nintendo Switch estándar (NXDT, GoldLeaf, etc.)
    SUBSYSTEM=="usb", ATTRS{idVendor}=="057e", ATTRS{idProduct}=="3000", MODE="0666", GROUP="plugdev"
    # SysDVR (se presenta como dispositivo Android fastboot)
    SUBSYSTEM=="usb", ATTRS{idVendor}=="18d1", ATTRS{idProduct}=="4ee0", MODE="0666", GROUP="plugdev"
  '';

  users.groups.plugdev = {};

  #=============================================================================
  # USER
  #=============================================================================

  users.users.aryel = {
    isNormalUser = true;
    description = "aryel";
    extraGroups = [ "networkmanager" "wheel" "audio" "video" "plugdev" ];
    packages = with pkgs; [];
  };

  #=============================================================================
  # CINNAMON DESKTOP
  #=============================================================================

  services.xserver.enable = true;
  services.xserver.desktopManager.cinnamon.enable = true;
  services.cinnamon.apps.enable = false; # solo lo esencial (Nemo incluido)
  services.xserver.displayManager.lightdm.enable = true;
  services.displayManager.defaultSession = "cinnamon";
  services.xserver.enableTearFree = true;

  # Cinnamon habilita por defecto servicios que en este equipo no aportan:
  # - Evolution: no hay cuentas ni calendarios configurados (~220 MB).
  # - Online Accounts: no hay cuentas (~37 MB). Si algún día agregas una,
  #   vuelve a poner esta opción en true.
  # - switcheroo-control: el Air no tiene GPU dedicada (~8 MB).
  services.gnome.evolution-data-server.enable = lib.mkForce false;
  services.gnome.gnome-online-accounts.enable = false;
  services.switcherooControl.enable = false;

  # Cinnamon usa gnome-terminal por defecto; aquí el terminal es kitty.
  services.xserver.desktopManager.cinnamon.extraGSettingsOverrides = ''
    [org.cinnamon.desktop.default-applications.terminal]
    exec='kitty'
  '';

  #=============================================================================
  # SYSTEM PACKAGES
  #=============================================================================
  
  services.ratbagd.enable = true;

  environment.systemPackages =
    with pkgs; [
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
      # Lazyspotify replaced by podman-remote or direct spotify client
      # spotify kept as flatpak
      nodejs_22
    ];

  #=============================================================================
  # FONTS
  #=============================================================================

  fonts.packages = with pkgs; [
    jetbrains-mono
  ];

  #=============================================================================
  # LOGIND
  #=============================================================================

  services.logind = {
    settings = {
      Login = {
        HandlePowerKey = "ignore";
      };
    };
  };

  #=============================================================================
  # POLKIT
  #=============================================================================

  security.polkit.enable = true;

  #=============================================================================
  # TERMINAL PROMPT — Starship (flecha + estado git), igual que thinkbook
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
  # STATE VERSION
  #=============================================================================
  services.openssh = {
    enable = true;
  };

  system.stateVersion = "26.05";
}
