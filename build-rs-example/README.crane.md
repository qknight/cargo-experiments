# crane

seems it calles `cargo build`

```bash
nix build . -L

warning: Git tree '/home/nixos/build_rs_example' is dirty
build_rs_example> Running phase: unpackPhase
build_rs_example> unpacking source archive /nix/store/a6a8fn5f5fc5ipylz545w737ay3kxfdk-source
build_rs_example> source root is source
build_rs_example> Running phase: patchPhase
build_rs_example> Executing configureCargoCommonVars
build_rs_example> decompressing cargo artifacts from /nix/store/5vz9clgim72vzcq2pg98ydrhmaa7m7fv-build_rs_example-deps-0.1.0/target.tar.zst to target
build_rs_example> Running phase: updateAutotoolsGnuConfigScriptsPhase
build_rs_example> Running phase: configurePhase
build_rs_example> will append /build/source/.cargo-home/config.toml with contents of /nix/store/kclmdlm86armw0mwnidwlipfk27g57h6-vendor-cargo-deps/config.toml
build_rs_example> default configurePhase, nothing to do
build_rs_example> Running phase: buildPhase
build_rs_example> +++ command cargo --version
build_rs_example> cargo 1.91.0 (ea2d97820 2025-10-10)
build_rs_example> +++ command cargo build --release --message-format json-render-diagnostics --locked
build_rs_example>    Compiling build_rs_example v0.1.0 (/build/source)
build_rs_example>     Finished `release` profile [optimized] target(s) in 1.91s
build_rs_example> searching for bins/libs to install from cargo build log at cargoBuildLogRAqD.json
build_rs_example> installing /build/source/target/release/build_rs_example in postBuildInstallFromCargoBuildLogOutTempAmB/bin
build_rs_example> searching for bins/libs complete
build_rs_example> Running phase: checkPhase
build_rs_example> +++ command cargo test --release --locked
build_rs_example>    Compiling build_rs_example v0.1.0 (/build/source)
build_rs_example>     Finished `release` profile [optimized] target(s) in 0.31s
build_rs_example>      Running unittests src/main.rs (target/release/deps/build_rs_example-998e60c6d45983d6)
build_rs_example> 
build_rs_example> running 0 tests
build_rs_example> 
build_rs_example> test result: ok. 0 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out; finished in 0.00s
build_rs_example> 
build_rs_example> Running phase: installPhase
build_rs_example> actually installing contents of postBuildInstallFromCargoBuildLogOutTempAmB to /nix/store/grxjv0whq0ix6rf2wld0i52mxyvyr5df-build_rs_example-0.1.0
build_rs_example> stripping references to Rust toolchain
build_rs_example> Rust toolchain at: /nix/store/k90kpbsf6amcvbyb43yxlfkzycpxbj8y-rustc-1.91.1
build_rs_example> stripping Rust toolchain references done
build_rs_example> stripping references to cargoVendorDir from:
build_rs_example> /nix/store/grxjv0whq0ix6rf2wld0i52mxyvyr5df-build_rs_example-0.1.0/bin/build_rs_example
build_rs_example> stripping references done
build_rs_example> Running phase: fixupPhase
build_rs_example> shrinking RPATHs of ELF executables and libraries in /nix/store/grxjv0whq0ix6rf2wld0i52mxyvyr5df-build_rs_example-0.1.0
build_rs_example> shrinking /nix/store/grxjv0whq0ix6rf2wld0i52mxyvyr5df-build_rs_example-0.1.0/bin/build_rs_example
build_rs_example> checking for references to /build/ in /nix/store/grxjv0whq0ix6rf2wld0i52mxyvyr5df-build_rs_example-0.1.0...
build_rs_example> patching script interpreter paths in /nix/store/grxjv0whq0ix6rf2wld0i52mxyvyr5df-build_rs_example-0.1.0
build_rs_example> stripping (with command strip and flags -S -p) in  /nix/store/grxjv0whq0ix6rf2wld0i52mxyvyr5df-build_rs_example-0.1.0/bin
```

## buildPhase

```bash
runHook preBuild

cargo --version

cargoBuildLog=$(mktemp cargoBuildLogXXXX.json)

cargoWithProfile build \
    --message-format json-render-diagnostics \
    --locked \
    >"$cargoBuildLog"

runHook postBuild
```

## installPhase

```bash
runHook preInstall

if [ -n "$postBuildInstallFromCargoBuildLogOut" -a -d "$postBuildInstallFromCargoBuildLogOut" ]; then
    echo "actually installing contents of $postBuildInstallFromCargoBuildLogOut to $out"
    mkdir -p $out
    find "$postBuildInstallFromCargoBuildLogOut" -mindepth 1 -maxdepth 1 | xargs -r mv -t $out
else
    echo '!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
$postBuildInstallFromCargoBuildLogOut is either undefined or does not point to a
valid location! By default `buildPackage` will expect that cargo'\''s output was
captured and the resulting binaries preinstalled in a temporary location to avoid
interference by the check phase.

If you are defining your own custom build step, you have two options:
1. override `installPhaseCommand` with the appropriate installation steps
2. ensure that cargo'\''s build log is captured in a file and point
   $postBuildInstallFromCargoBuildLogOut at it

At a minimum, the latter option can be achieved with a build phase that runs:
     cargoBuildLog=$(mktemp cargoBuildLogXXXX.json)
     cargo build --release --message-format json-render-diagnostics >"$cargoBuildLog"
     postBuildInstallFromCargoBuildLogOut=$(mktemp -d cargoBuildTempOutXXXX)
     installFromCargoBuildLog "$postBuildInstallFromCargoBuildLogOut" "$cargoBuildLog"
!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!'

    false
fi
```