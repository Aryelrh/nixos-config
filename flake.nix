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
          home-manager.extraSpecialArgs = { inherit inputs; };
          home-manager.users.aryel.imports = [
            ./home/aryel/home.nix
            ./modules/home/cinnamon
          ];
        }
      ];
    };

    nixosConfigurations.probook = nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = { inherit inputs; };
      modules = [
        ./hosts/nixos/probook.nix
        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.extraSpecialArgs = { inherit inputs; };
          home-manager.users.aryel.imports = [
            ./home/aryel/home.nix
            ./modules/home/cinnamon
          ];
        }
      ];
    };
  };
}
