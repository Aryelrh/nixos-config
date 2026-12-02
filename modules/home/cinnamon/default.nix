#===============================================================================
# CINNAMON — ajustes de sesión para macbook-air
#===============================================================================

{ config, pkgs, ... }:

let
  # Cinnamon Spices: mismas versiones que las instaladas a mano
  # (transparent-panels 4.0~20220727, BlurCinnamon 2.8.0).
  # shortcut: fijadas por rev (la GUI no puede actualizarlas), subir rev+hash a mano.
  spicesExtensions = pkgs.fetchgit {
    url = "https://github.com/linuxmint/cinnamon-spices-extensions";
    rev = "000ef126a81a7268d5de0ad9b72084d36cbb1d23";
    sparseCheckout = [
      "transparent-panels@germanfr/files/transparent-panels@germanfr"
      "BlurCinnamon@klangman/files/BlurCinnamon@klangman"
    ];
    hash = "sha256-ubn6txsMU6fY9Nous+rHqpIIEjsqau1m7S8jXkQUXaU=";
  };

  orchideaTheme = pkgs.fetchgit {
    url = "https://github.com/linuxmint/cinnamon-spices-themes";
    rev = "0af9467c26f9ec52806bef2556b13d73af7b9e3f";
    sparseCheckout = [ "Orchidea/files/Orchidea" ];
    hash = "sha256-nZjx6hN391yjBwacH6qo8qpavd7KtFD/dxGFDHrOsjs=";
  };
in
{
  # Temas que Cinnamon referencia en dconf; sin paquete no se ven.
  home.packages = [
    pkgs.mint-l-theme       # Mint-L-Dark-Grey (GTK)
    pkgs.xcursor-pro        # XCursor-Pro-Dark
  ];

  home.file = {
    ".themes/Orchidea".source =
      "${orchideaTheme}/Orchidea/files/Orchidea";

    ".local/share/cinnamon/extensions/transparent-panels@germanfr".source =
      "${spicesExtensions}/transparent-panels@germanfr/files/transparent-panels@germanfr";

    ".local/share/cinnamon/extensions/BlurCinnamon@klangman".source =
      "${spicesExtensions}/BlurCinnamon@klangman/files/BlurCinnamon@klangman";
  };

  dconf.settings = {
    "org/cinnamon" = {
      enabled-extensions = [
        "transparent-panels@germanfr"
        "BlurCinnamon@klangman"
      ];
    };

    "org/cinnamon/theme".name = "Orchidea";

    "org/cinnamon/desktop/interface" = {
      gtk-theme = "Mint-L-Dark-Grey";
      icon-theme = "Papirus";
      cursor-theme = "XCursor-Pro-Dark";
    };

    "org/cinnamon/desktop/keybindings/media-keys" = {
      area-screenshot = [ "<Shift><Alt>s" ];
      area-screenshot-clip = [ "<Shift><Super>s" ];
      terminal = [ "<Super>t" ];
    };

    "org/cinnamon/desktop/keybindings/wm" = {
      close = [ "<Super>q" ];
      toggle-fullscreen = [ "<Super>f" ];
    };
  };

  # Monitor externo Dell E1920H: solo acepta 1024x768 (4:3). Se le presenta un
  # escritorio lógico de 1366x768 (16:9) y la GPU lo comprime a 1024x768; el
  # monitor lo estira de vuelta. La UI queda al 100% y el eje vertical es 1:1,
  # así que es la opción más nítida posible para este monitor.
  home.file.".local/bin/cinnamon-external-monitor" = {
    executable = true;
    text = ''
      #!/bin/sh
      # Espera a que Cinnamon aplique su configuración de pantallas.
      sleep 2
      exec ${pkgs.xorg.xrandr}/bin/xrandr \
        --output DP-1 --mode 1024x768 --scale-from 1366x768
    '';
  };

  xdg.configFile."autostart/cinnamon-external-monitor.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=External monitor 16:9
    Comment=1024x768 estirado a 16:9 con interfaz al 75%
    Exec=${config.home.homeDirectory}/.local/bin/cinnamon-external-monitor
    Terminal=false
    NoDisplay=true
    X-GNOME-Autostart-enabled=true
  '';

  # El Air no tiene tableta Wacom; el daemon solo consume RAM (~28 MB).
  xdg.configFile."autostart/cinnamon-settings-daemon-wacom.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=Wacom daemon (disabled)
    Exec=true
    Hidden=true
  '';
}
