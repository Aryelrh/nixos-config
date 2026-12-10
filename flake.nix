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

  outputs = { nixpkgs, home-manager, ... } @ inputs:
  let
    system = "x86_64-linux";

    mkHost = host: extraHomeModules: nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = { inherit inputs; };
      modules = [
        (./hosts/nixos + "/${host}.nix")
        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.extraSpecialArgs = { inherit inputs; };
          home-manager.users.aryel.imports =
            [ ./home/aryel/home.nix ] ++ extraHomeModules;
        }
      ];
    };
  in {
    nixosConfigurations = {
      nixos = mkHost "thinkbook" [];
      macbook = mkHost "macbook" [];
      macbook-air = mkHost "macbook-air" [ ./modules/home/cinnamon ];
      probook = mkHost "probook" [ ./modules/home/cinnamon ];
    };
  };
}
