To build documentation in your project with just plain nix flakes, use the
`zensical` package that `zensical-flake` provides.

Example:

```nix
{
  description = "A very basic flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    zensical-flake.url = "github:applicative-systems/zensical-flake";
  };

  outputs = { self, nixpkgs, zensical-flake }:
    let
      system = "x86_64-linux"; # Change this to your system

      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      # Build documentation as package output
      packages.${system}.default = pkgs.runCommand "documentation" {} ''
        cp -r --no-preserve=mode ${./docs}/* .
        ${zensical-flake.packages.${system}.zensical}/bin/zensical build --strict
        mv site $out
      '';

      # Developer Shell with zensical and all the markdown extensions
      devShells.${system}.default = pkgs.mkShell {
        buildInputs = [
          zensical-flake.packages.${system}.zensical
        ];
      };

    };
}
```
