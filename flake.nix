{
  description = "The WORST flake config you will EVER see";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flatpaks.url = "github:gmodena/nix-flatpak/latest";
    # lanzaboote = {
    #   url = "github:nix-community/lanzaboote/v1.0.0";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };
    # luciole = {
    #   url = "github:noctalia-dev/noctalia/luciole";
    # };
    niri = {
      # this has tearing
      # url = "github.com:ItsLiyua/niri-flake"
      url = "github:epireyn/niri-flake";
      # Enable this if you want to use the niri package with tearing
      # inputs.niri-unstable.follows = "niri-package";
    };
    ## we are NOT waiting for this https://github.com/niri-wm/niri/issues/844
    # niri-package = {
    #   url = "github:urayde/niri";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };
    noctalia = {
      url = "github:noctalia-dev/noctalia/cachix";
    };
    # pi-flake = {
    #   url = "github:lukasl-dev/pi.nix";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };
    ppd-dbus-hook = {
      url = "github:GravityShark/ppd-dbus-hook";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rustfava = {
      url = "github:rustledger/rustfava";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix = {
      url = "github:nix-community/stylix/release-25.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    wayland-pipewire-idle-inhibit = {
      url = "github:rafaelrc7/wayland-pipewire-idle-inhibit";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mcsr-nixos = {
      url = "https://git.uku3lig.net/uku/mcsr-nixos/archive/main.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };
  };

  nixConfig = {
    extra-substituters = [
      "https://cache.nixos.org/"
      # "https://llama-cpp.cachix.org"
      "https://niri-epireyn.cachix.org"
      "https://nix-community.cachix.org"
      "https://noctalia.cachix.org"
      # "https://pi.cachix.org"
    ];
    extra-trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      # "llama-cpp.cachix.org-1:H75X+w83wUKTIPSO1KWy9ADUrzThyGs8P5tmAbkWhQc="
      "niri-epireyn.cachix.org-1:tlVyFN7CtsDT+ZcLPS+ekFWeT1X6X4OqvWqbBMyIzFA="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
      # "pi.cachix.org-1:lGeoGJaZ5ZDabuRzkcD5EBTNnDM4HJ1vqeOxlWk1Flk="
    ];
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      ...
    }@inputs:
    let
      username = "gravity";
      system = "x86_64-linux";
      mkNixOSConfig =
        hostname:
        nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          inherit system;
          modules = [
            ./hosts/${hostname}/configuration.nix
            ./nixos
            {
              config.username = username;
              config.networking.hostName = hostname;
            }
          ];
        };
      mkHomeManagerConfig =
        hostname:
        home-manager.lib.homeManagerConfiguration {
          extraSpecialArgs = { inherit inputs; };
          pkgs = nixpkgs.legacyPackages."${system}";
          modules = [
            ./hosts/${hostname}/home.nix
            ./home
            {
              home.username = username;
              home.homeDirectory = "/home/${username}";
            }
          ];
        };

      # NOTE: if you want to define new hosts, you just have to create a new
      # folder in the ./hosts and then just add the appropriate
      # `configuration.nix`, `hardware-configuration.nix` and `home.nix`
      hostsDir = ./hosts;

      hosts = builtins.attrNames (
        nixpkgs.lib.filterAttrs (name: type: type == "directory") (builtins.readDir hostsDir)
      );
    in
    {
      nixosConfigurations = nixpkgs.lib.genAttrs hosts mkNixOSConfig;

      homeConfigurations = nixpkgs.lib.listToAttrs (
        map (host: {
          name = "${username}@${host}";
          value = mkHomeManagerConfig host;
        }) hosts
      );
    };
}
