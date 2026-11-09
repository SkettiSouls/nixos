{
  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
  inputs.flake-parts.url = "github:hercules-ci/flake-parts";

  outputs = inputs@{flake-parts, nixpkgs, ... }:
  flake-parts.lib.mkFlake { inherit inputs; } {
    systems = nixpkgs.lib.platforms.all;
    perSystem = { config, pkgs, ... }: {
      packages = {
        default = config.packages.kakoune;
        kakoune = pkgs.callPackage ./package.nix {};
      };
    };
  };
}
