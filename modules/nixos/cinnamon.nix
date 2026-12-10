#===============================================================================
# CINNAMON — desktop stack shared by macbook-air and probook
#===============================================================================

{ lib, ... }:

{
  services.xserver.enable = true;
  services.xserver.desktopManager.cinnamon.enable = true;
  services.cinnamon.apps.enable = false; # solo lo esencial (Nemo incluido)
  services.xserver.displayManager.lightdm.enable = true;
  services.displayManager.defaultSession = "cinnamon";
  services.xserver.enableTearFree = true;

  # Cinnamon habilita servicios que estos equipos no usan.
  services.gnome.evolution-data-server.enable = lib.mkForce false;
  services.gnome.gnome-online-accounts.enable = false;
  services.switcherooControl.enable = false;

  # Cinnamon usa gnome-terminal por defecto; aquí el terminal es kitty.
  services.xserver.desktopManager.cinnamon.extraGSettingsOverrides = ''
    [org.cinnamon.desktop.default-applications.terminal]
    exec='kitty'
  '';
}
