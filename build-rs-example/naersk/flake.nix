{
  inputs = {
    flake-utils.url = "github:numtide/flake-utils";
    naersk = {
      url = "github:nix-community/naersk?ref=8d97452673640eb7fabe428e8b6a425bc355008b";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };
  outputs = { self, nixpkgs, flake-utils, naersk }@inputs:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs {
          inherit system;
          overlays = [];
        };
        naersk' = pkgs.callPackage naersk { };
        project_root = inputs.project_root or builtins.toPath "./.";
      in with pkgs; rec {
        packages.default = naersk'.buildPackage {
          src = ./.;
          cargoBuildOptions = old: old ++ [ "-vv" ];
        };
        devShells.default = mkShell { };
      });
}
