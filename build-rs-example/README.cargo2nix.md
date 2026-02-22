# cargo2nix

cargo2nix prepares an environment to then call `cargo build` with. this means onc call builds all 3 steps.

## checking internals

```bash
[nix-shell:~/build_rs_example/cargo2nix]$ nix build . --dry-run
warning: Git tree '/home/nixos/build_rs_example' is dirty
this derivation will be built:
/nix/store/wb5s0lzz18mpd1mp3v0ynra236jg6lng-crate-build_rs_example-0.1.0.drv

[nix-shell:~/build_rs_example/cargo2nix]$ nix show-derivation /nix/store/wb5s0lzz18mpd1mp3v0ynra236jg6lng-crate-build_rs_example-0.1.0.drv
...

from here i extracted runCargo and setBuildEnv and piped it through openai:
```

```bash
[nixos@nixos:~/build_rs_example/cargo2nix]$ nix build . -L
warning: Git tree '/home/nixos/build_rs_example' is dirty
evaluation warning: `fenix.overlay` is deprecated; use 'fenix.overlays.default' instead
crate-build_rs_example> unpacking sources
crate-build_rs_example> unpacking source archive /nix/store/zk4p55vv6a4f4q29m8v2lyn4wp0dclgi-cargo2nix
crate-build_rs_example> source root is cargo2nix
crate-build_rs_example> patching sources
crate-build_rs_example> updateAutotoolsGnuConfigScriptsPhase
crate-build_rs_example> configuring
crate-build_rs_example> building
crate-build_rs_example>    Compiling build_rs_example v0.1.0 (/build/cargo2nix)
crate-build_rs_example>     Finished release [optimized] target(s) in 1.00s
crate-build_rs_example> installing
crate-build_rs_example> post-installation fixup
crate-build_rs_example> shrinking RPATHs of ELF executables and libraries in /nix/store/icd5afla6wxvsh67d8d2vhz1mqk31v06-crate-build_rs_example-0.1.0-bin
crate-build_rs_example> shrinking /nix/store/icd5afla6wxvsh67d8d2vhz1mqk31v06-crate-build_rs_example-0.1.0-bin/bin/build_rs_example
crate-build_rs_example> checking for references to /build/ in /nix/store/icd5afla6wxvsh67d8d2vhz1mqk31v06-crate-build_rs_example-0.1.0-bin...
crate-build_rs_example> patching script interpreter paths in /nix/store/icd5afla6wxvsh67d8d2vhz1mqk31v06-crate-build_rs_example-0.1.0-bin
crate-build_rs_example> stripping (with command strip and flags -S -p) in  /nix/store/icd5afla6wxvsh67d8d2vhz1mqk31v06-crate-build_rs_example-0.1.0-bin/bin
crate-build_rs_example> shrinking RPATHs of ELF executables and libraries in /nix/store/fbky3arxxjyipwvn93b9m2g4zb5yj1sx-crate-build_rs_example-0.1.0
crate-build_rs_example> shrinking /nix/store/fbky3arxxjyipwvn93b9m2g4zb5yj1sx-crate-build_rs_example-0.1.0/bin/build_rs_example
crate-build_rs_example> checking for references to /build/ in /nix/store/fbky3arxxjyipwvn93b9m2g4zb5yj1sx-crate-build_rs_example-0.1.0...
crate-build_rs_example> patching script interpreter paths in /nix/store/fbky3arxxjyipwvn93b9m2g4zb5yj1sx-crate-build_rs_example-0.1.0
crate-build_rs_example> stripping (with command strip and flags -S -p) in  /nix/store/fbky3arxxjyipwvn93b9m2g4zb5yj1sx-crate-build_rs_example-0.1.0/lib /nix/store/fbky3arxxjyipwvn93b9m2g4zb5yj1sx-crate-build_rs_example-0.1.0/bin
```

## runCargo

```bash
(
  set -euo pipefail
  if (( NIX_DEBUG >= 1 )); then
    set -x
  fi
  env \
    "CC_x86_64-unknown-linux-gnu"="/nix/store/90h6k8ylkgn81k10190v5c9ldyjpzgl9-gcc-wrapper-12.3.0/bin/cc" \
    "CXX_x86_64-unknown-linux-gnu"="/nix/store/90h6k8ylkgn81k10190v5c9ldyjpzgl9-gcc-wrapper-12.3.0/bin/c++" \
    "CC_x86_64-unknown-linux-gnu"="/nix/store/90h6k8ylkgn81k10190v5c9ldyjpzgl9-gcc-wrapper-12.3.0/bin/cc" \
    "CXX_x86_64-unknown-linux-gnu"="/nix/store/90h6k8ylkgn81k10190v5c9ldyjpzgl9-gcc-wrapper-12.3.0/bin/c++" \
    ${depKeys:+\"${depKeys[@]}\"} \
    /nix/store/4pfbq0cq90gjqckrcgp861a64gcf3vjl-rust-minimal-1.75.0/bin/cargo build $CARGO_VERBOSE --release --target x86_64-unknown-linux-gnu  \
   --no-default-features \
   \
  --message-format json-diagnostic-rendered-ansi | tee .cargo-build-output \
  1> >(jq 'select(.message != null) .message.rendered' -r)
)
```
## setBuildEnv

```bash
CARGO_BUILD_INCREMENTAL=0  #builds inside nix sandbox use nix caching, not cargo target caching
MINOR_RUSTC_VERSION="$(
/nix/store/4pfbq0cq90gjqckrcgp861a64gcf3vjl-rust-minimal-1.75.0/bin/rustc --version | cut -d . -f 2
)"

if (( MINOR_RUSTC_VERSION < 41 )); then
  isProcMacro="$(
    remarshal -if toml -of json "${manifest_dir}Cargo.original.toml" \
    | jq -r 'if .lib."proc-macro" or .lib."proc_macro" then "1" else "" end' \
  )"
fi

crateName="$(
  remarshal -if toml -of json "${manifest_dir}Cargo.original.toml" \
  | jq -r 'if .lib."name" then .lib."name" else "build_rs_example" end' \
)"

. /nix/store/jhcmapqsp8nbx3jj3nyjasba1bygchck-mkcrate-utils.sh

export CARGO_VERBOSE=`cargoVerbosityLevel $NIX_DEBUG`
export NIX_RUST_METADATA=`extractHash $out`
export CARGO_HOME=`pwd`/.cargo

mkdir -p deps build_deps
linkFlags=(`makeExternCrateFlags $dependencies $devDependencies | sort -u`)
buildLinkFlags=(`makeExternCrateFlags $buildDependencies | sort -u`)
linkExternCrateToDeps `realpath deps` $dependencies $devDependencies
linkExternCrateToDeps `realpath build_deps` $buildDependencies

export NIX_RUST_LINK_FLAGS="${linkFlags[@]} -L dependency=$(realpath deps) $extraRustcLinkFlags"
export NIX_RUST_BUILD_FLAGS="${buildLinkFlags[@]} -L dependency=$(realpath build_deps) $extraRustcBuildFlags"
export RUSTC=/nix/store/am06dcrv9dfja8al0xvpgpihrqdgljgh-rustc/bin/rustc
export CLIPPY_DRIVER=/nix/store/j4qxi7acddgj1pzc5i7hpvri1f902w9f-clippy-driver/bin/clippy-driver
export RUSTDOC=/nix/store/mhk6y25f4rkx3cfbbdx97gww1acgg87q-rustdoc/bin/rustdoc

readarray -t depKeys <<< `loadDepKeys $dependencies`

if (( NIX_DEBUG >= 1 )); then
  echo $NIX_RUST_LINK_FLAGS
  echo $NIX_RUST_BUILD_FLAGS
  for key in ${depKeys[@]}; do
    echo $key
  done
fi
```