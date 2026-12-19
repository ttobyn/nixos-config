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
      url = "github:xddxdd/nix-cachyos-kernel/release";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    proton-cachyos = {
      url = "github:Daaboulex/proton-cachyos-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    gecko-search-shortcuts = {
      url = "github:ttobyn/gecko-search-shortcuts";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  outputs = { nixpkgs, home-manager, helium-flake, spicetify-nix, agenix, bedrock-on-linux, nix-cachyos-kernel, proton-cachyos, gecko-search-shortcuts, ... }:
  let
    system = "x86_64-linux";

    # Modules shared by every host; host-specific modules are appended per host.
    commonModules = [
      helium-flake.nixosModules.default
      agenix.nixosModules.default
      home-manager.nixosModules.home-manager
      gecko-search-shortcuts.nixosModules.default
      {
        programs.gecko-search-shortcuts = {
          enable = true;
          theme = true;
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
