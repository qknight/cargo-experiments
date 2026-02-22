{
  inputs = {
    flake-utils.url = "github:numtide/flake-utils";
    nixpkgs.url = "github:NixOS/nixpkgs/25.11";
    crate2nix.url = "github:nix-community/crate2nix";
  };
  outputs =
  { self, nixpkgs, flake-utils, crate2nix} @ inputs:
    flake-utils.lib.eachDefaultSystem
      (system:
        let
          pkgs = import nixpkgs {
            inherit system;
            overlays = [];
          };
          crate2nix' = pkgs.callPackage (import "${crate2nix}/tools.nix") {};
          cargoNix = crate2nix'.appliedCargoNix {
            name = "build_rs_example";
            src = ./.;
          };
        in
        with pkgs;
        rec {
          packages = {
            default = cargoNix.rootCrate.build;
          };
        }
      );
}
