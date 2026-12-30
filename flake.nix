{
  description = "A very basic flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    better-fox = {
      url = "github:yokoffing/Betterfox";
      flake = false;
    };
    catppuccin = {
      url = "github:catppuccin/nix";
    };
    nur = {
      url = "github:nix-community/nur";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    subtui = {
      url = "github:MattiaPun/SubTUI";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    microvm = {
      url = "github:microvm-nix/microvm.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko/latest";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # `cachix` branch: latest commit with binaries on noctalia.cachix.org.
    # No nixpkgs follows, or the cached store paths would not match.
    umbriel.url = "github:noctalia-dev/umbriel/cachix";
    # No nixpkgs follows: nixvim is tested against its own pinned nixpkgs
    nixvim.url = "github:nix-community/nixvim";
    elegoo-slicer = {
      url = "github:vx06/ElegooSlicer-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Claude related inputs
    andrej-karpathy-skills = {
      url = "github:multica-ai/andrej-karpathy-skills";
      flake = false;
    };
    avoid-ai-writing = {
      url = "github:conorbronsdon/avoid-ai-writing";
      flake = false;
    };
    caveman = {
      url = "github:JuliusBrussee/caveman";
      flake = false;
    };
    cc-safety-net = {
      url = "github:kenryu42/cc-safety-net";
      flake = false;
    };
    claude-plugins-official = {
      url = "github:anthropics/claude-plugins-official";
      flake = false;
    };
    ponytail = {
      url = "github:DietrichGebert/ponytail";
      flake = false;
    };
    superpowers = {
      url = "github:obra/superpowers";
      flake = false;
    };
    ecc = {
      url = "github:affaan-m/ECC";
      flake = false;
    };
  };

  outputs =
    {
      nixpkgs,
      ...
    }@inputs:
    let
      forEachSystem = f: nixpkgs.lib.genAttrs nixpkgs.lib.systems.flakeExposed f;
    in
    {
      # System configurations by hostname
      nixosConfigurations = {
        "t480" = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          modules = [
            ./hosts/t480
          ];
        };
        "drax" = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          modules = [
            ./hosts/drax
          ];
        };
        "legion" = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          modules = [
            ./hosts/legion
          ];
        };
      };

      # Developer Shells
      devShells = forEachSystem (
        sys:
        let
          pkgs = nixpkgs.legacyPackages.${sys};
        in
        {
          default = pkgs.mkShell {
            name = "config";
            packages = with pkgs; [
              nil
              yaml-language-server
              nix-melt
            ];
          };
        }
      );

      formatter = forEachSystem (sys: nixpkgs.legacyPackages.${sys}.nixfmt-tree);
    };
}
