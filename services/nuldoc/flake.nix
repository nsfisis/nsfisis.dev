{
  description = "Static site generator for nsfisis.dev";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    { nixpkgs, flake-utils, ... }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        gems = pkgs.bundlerEnv {
          name = "nuldoc-gems";
          ruby = pkgs.ruby_3_4;
          gemdir = ./.;
        };
      in
      {
        devShells.default = pkgs.mkShell {
          packages = [
            gems
            gems.wrappedRuby
            pkgs.bundix
          ];
        };
      }
    );
}
