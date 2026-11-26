{
  description = "Description for the project";

  inputs = {
    flake-parts.url = "github:hercules-ci/flake-parts";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # (1) add zensical-flake input
    zensical-flake.url = "github:applicative-systems/zensical-flake";
  };

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      # (2) import zensical-flake module
      imports = [
        inputs.zensical-flake.flakeModules.default
      ];
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      perSystem =
        { pkgs, ... }:
        {
          packages.default = pkgs.hello;

          # (3) point zensical-flake to your documentation root folder
          documentation.root = ./docs;

          # (4) Build the docs:
          #     `nix build .#documentation`
          #     Run in watch mode for live-editing-rebuilding:
          #     `nix run .#watch-documentation`
        };
    };
}
