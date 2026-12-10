# NixOS Config

Configuración unificada de NixOS + Home Manager para cuatro equipos.

## Hosts

| Atributo flake | Hostname | Equipo | Escritorio |
|---|---|---|---|
| `.#nixos` | `nixos` | Lenovo ThinkBook | GNOME |
| `.#macbook` | `macbook` | MacBook Pro 2019 (T2) | GNOME |
| `.#macbook-air` | `macbook-air` | MacBook Air 2015 | Cinnamon |
| `.#probook` | `probook` | HP ProBook | Cinnamon |

## Estructura

```
flake.nix                 entrada y definición de hosts
hosts/nixos/              configuración y hardware de cada equipo
home/aryel/home.nix       configuración de usuario (Home Manager)
modules/nixos/            módulos compartidos del sistema
modules/home/             módulos compartidos de Home Manager
pkgs/                     paquetes locales
docs/                     notas y comandos de referencia
archive/                  módulos retirados (sway, hyprland, temas)
```

Lo común a todos los hosts vive en `modules/nixos/common.nix`. Los escritorios
compartidos viven en `modules/nixos/gnome.nix` y `modules/nixos/cinnamon.nix`.

## Uso

Reconstruir el equipo actual (ThinkBook):

```sh
sudo nixos-rebuild switch --flake .#nixos
```

Para otro equipo, cambia el atributo (`.#macbook`, `.#macbook-air`, `.#probook`).
Home Manager está integrado en la configuración de NixOS.

Verificar que un host evalúa:

```sh
nix eval .#nixosConfigurations.nixos.config.system.stateVersion
```

## Documentación

- `docs/display-commands.md` — habilitar/deshabilitar monitores en Hyprland y Sway.
- `docs/docker-ip-fix.md` — limpieza de bridges/IPs de Docker.
