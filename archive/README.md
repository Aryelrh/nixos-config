# Archive

Módulos retirados del árbol activo porque ningún host los importa:

- `home/sway` — configuración de Sway (Home Manager).
- `home/hyprland` — configuración de Hyprland (Home Manager).
- `home/gnome` — ajustes GNOME de Home Manager.
- `home/nvim` — configuración Lua de Neovim (no estaba cableada a Home Manager).
- `home/components` — temas GreenBlack/WhiteBlack, waybar, wallpapers.

Se conservan como referencia. Para reactivar uno, impórtalo desde el host o
desde `home/aryel/home.nix` y añade los inputs que necesite (por ejemplo
`hyprland` y `hyprland-plugins` para `home/hyprland`).
