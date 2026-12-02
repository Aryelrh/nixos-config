#===============================================================================
# CINNAMON — ajustes de sesión para macbook-air
#===============================================================================

{ config, pkgs, ... }:

{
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
}
