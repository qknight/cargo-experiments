# generated from target.nix.handlebars using cargo (manual edits won't be persistent)
{ pkgs, build_rs_example-0_1_0-bin-d469499e9944fe93 }:

pkgs.writeShellScriptBin "create-symlinks" ''
  rm -f target/debug/build_rs_example
  ln -s ${build_rs_example-0_1_0-bin-d469499e9944fe93}/bin/build_rs_example target/debug/
''