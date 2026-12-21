{
  description = "brittmej's desktop";

  inputs = {
    # Stable channel: this machine is updated remotely, so prefer fewer surprises.
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs";
    # Shared Umbriel + Noctalia desktop and runtime themes (also on fred's
    # machine). Brings Umbriel, Noctalia, the greeter and Luciole, which keep
    # their own unstable nixpkgs pins so noctalia.cachix.org has their builds.
    penumbra.url = "github:alfredricker/penumbra";
    penumbra.inputs.nixpkgs.follows = "nixpkgs";
    # Our shared look: themes, wallpapers (read at runtime) and the Nix side
    # both machines share (keybinds, fonts, icon themes).
    brittfred.url = "github:alfredricker/brittfred-themes";
    # SandHouse desktop app (also on fred's machine).
    sandhouse.url = "github:Rotomodo/sandhouse-nix-flake";
    sandhouse.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      disko,
      ...
    }@inputs:
    let
      username = "brittmej";
    in
    {
      nixosConfigurations.brittmej = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs username; };
        modules = [
          disko.nixosModules.disko
          inputs.penumbra.nixosModules.default
          inputs.brittfred.nixosModules.default
          inputs.sandhouse.nixosModules.default
          ./system/configuration.nix

          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = { inherit inputs username; };
            home-manager.sharedModules = [
              inputs.penumbra.homeModules.default
              inputs.brittfred.homeModules.default
            ];
            home-manager.users.${username} = ./home/home.nix;
          }
        ];
      };
    };
}
