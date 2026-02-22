{
  inputs = {
    cargo2nix.url = "github:cargo2nix/cargo2nix/release-0.12";
    flake-utils.follows = "cargo2nix/flake-utils";
    nixpkgs.follows = "cargo2nix/nixpkgs";
  };
  outputs =
  { self, nixpkgs, flake-utils, cargo2nix} @ inputs:
    flake-utils.lib.eachDefaultSystem
      (system:
        let
          pkgs = import nixpkgs {
            inherit system;
            overlays = [
              cargo2nix.overlays.default
            ];
          };
          rustPkgs = pkgs.rustBuilder.makePackageSet {
            rustVersion = "1.75.0";
            packageFun = import ./Cargo.nix;
          };
          project_root = inputs.project_root or builtins.toPath "./.";
        in
        with pkgs;
        rec {
          packages = rec {
              build_rs_example = (rustPkgs.workspace.build_rs_example {});
              default = build_rs_example;
          };
          devShells.default = mkShell {
            buildInputs = [];
          };
        }
      );
}
