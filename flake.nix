{
  description = "NixOS config";
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    helium-flake = {
      url = "github:oxcl/nix-flake-helium-browser";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    bedrock-on-linux = {
      url = "github:Wyze3306/BedrockOnLinux";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-cachyos-kernel = {
      # Pinned to 6.18.68 (already built in the store) so kernel bumps don't
      # trigger a ~35 min local compile. Everything else still updates.
      # To move to a newer kernel later: check the lantian binary cache
      # (configured in modules/system/base.nix) has it, then remove the rev.
      url = "github:xddxdd/nix-cachyos-kernel/2257cdc2ae2709a6eb4f4c1cb00519b80ee6a8b6";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    proton-cachyos = {
      url = "github:Daaboulex/proton-cachyos-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    better-firefox-bar = {
      # Local checkout: edits to ~/better-firefox-bar go live on the
      # next rebuild switch; no push + lock bump needed to test them.
      url = "path:/home/tobyn/better-firefox-bar";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  outputs = { nixpkgs, home-manager, helium-flake, spicetify-nix, agenix, bedrock-on-linux, nix-cachyos-kernel, proton-cachyos, better-firefox-bar, ... }:
  let
    system = "x86_64-linux";

    # Modules shared by every host; host-specific modules are appended per host.
    commonModules = [
      helium-flake.nixosModules.default
      agenix.nixosModules.default
      home-manager.nixosModules.home-manager
      better-firefox-bar.nixosModules.default
      {
        programs.better-firefox-bar = {
          enable = true;
          # CSS theme is managed from dotfiles/firefox (see home.nix),
          # not from the better-firefox-bar theme, to avoid two owners.
          theme = false;
        };
      }
      {
        home-manager = {
          useGlobalPkgs = true;
          useUserPackages = true;
          backupFileExtension = "backup";
          extraSpecialArgs = { inherit spicetify-nix; };
          users.tobyn = import ./home.nix;
        };
      }
    ];

    mkHost = hostModules: nixpkgs.lib.nixosSystem {
      inherit system;
      modules = commonModules ++ hostModules;
    };
  in {
    nixosConfigurations.nixos = mkHost [
      ./hosts/nixos/default.nix
      {
        nixpkgs.overlays = [
          nix-cachyos-kernel.overlays.pinned
          (final: prev: {
            bedrock-on-linux = bedrock-on-linux.packages.x86_64-linux.default;
          })
          proton-cachyos.overlays.default
        ];
      }
    ];

    nixosConfigurations.laptop = mkHost [
      ./hosts/laptop/default.nix
    ];
  };
}
