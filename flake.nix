#===============================================================================
# FLAKE — Aryel's NixOS + Home Manager Configuration
#===============================================================================

{
  description = "Aryel unified NixOS + Home Manager config";

  #=============================================================================
  # INPUTS
  #=============================================================================

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    hyprland.url = "github:hyprwm/Hyprland";
    hyprland-plugins = {
      url = "github:hyprwm/hyprland-plugins";
      inputs.hyprland.follows = "hyprland";
    };

    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";
  };

  #=============================================================================
  # OUTPUTS
  #=============================================================================

  outputs = { self, nixpkgs, home-manager, hyprland, hyprland-plugins, ... } @inputs :
  let
    system = "x86_64-linux";
  in {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = { inherit inputs; };
      modules = [
        ./hosts/nixos/thinkbook.nix
        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.extraSpecialArgs = {
            inherit inputs;
            keyboard.layout = "us";
            keyboard.variant = "intl";
          };
          home-manager.users.aryel.imports = [ ./home/aryel/home.nix ];
        }
      ];
    };

    nixosConfigurations.macbook = nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = { inherit inputs; };
      modules = [
        ./hosts/nixos/macbook.nix
        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.extraSpecialArgs = {
            inherit inputs;
            keyboard.layout = "us";
            keyboard.variant = "intl";
          };
          home-manager.users.aryel.imports = [ ./home/aryel/home.nix ];
        }
      ];
    };

    nixosConfigurations.macbook-air = nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = { inherit inputs; };
      modules = [
        ./hosts/nixos/macbook-air.nix
        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.extraSpecialArgs = {
            inherit inputs;
            keyboard.layout = "es-mac"; # español estilo Mac, ver hosts/nixos/es-mac.xkb
            # Teclado inalámbrico externo (receptor CX 2.4G): inglés internacional.
            # El teclado interno conserva es-mac; en Sway un identificador concreto
            # siempre tiene prioridad sobre "type:keyboard".
            keyboard.externalKeyboards = {
              "13652:64009:CX_2.4G_Wireless_Receiver" = {
                layout = "us";
                variant = "intl";
              };
              "13652:64009:CX_2.4G_Wireless_Receiver_Keyboard" = {
                layout = "us";
                variant = "intl";
              };
            };
          };
          home-manager.users.aryel.imports = [
            ./home/aryel/home.nix
            ./modules/home/components/GreenBlackSchema # waybar + fuzzel + kitty + wallpaper (solo macbook-air)
          ];
          # El validador del sandbox no encuentra el layout custom "es-mac"
          # (vive en el xkeyboard-config parcheado de NixOS, disponible solo en runtime)
          home-manager.users.aryel.wayland.windowManager.sway.checkConfig = false;
        }
      ];
    };
  };
}
