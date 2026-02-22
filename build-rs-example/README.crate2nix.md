# crate2nix

seems that the build.rs is used (compiled) into `build_script_build` during configurePhase



```bash
[nix-shell:~/build_rs_example/crate2nix]$ nix build . -L
warning: Git tree '/home/nixos/build_rs_example' is dirty
rust_build_rs_example> Running phase: unpackPhase
rust_build_rs_example> unpacking source archive /nix/store/650nq5az6z9c1x5mh4s8m43zwy282bfk-source
rust_build_rs_example> source root is source
rust_build_rs_example> Running phase: patchPhase
rust_build_rs_example> Running phase: updateAutotoolsGnuConfigScriptsPhase
rust_build_rs_example> Running phase: configurePhase
rust_build_rs_example> Running cd .
rust_build_rs_example> Building build.rs (build_rs_example)
rust_build_rs_example> Running rustc --crate-name build_script_build build.rs --crate-type bin -C opt-level=3 -C codegen-units=1 --edition 2021 --cfg feature="default" --out-dir target/build/build_rs_example --emit=dep-info,link -L dependency=target/buildDeps --cap-lints allow --color always
rust_build_rs_example> Running phase: buildPhase
rust_build_rs_example> Building build_rs_example (src/main.rs)
rust_build_rs_example> Running rustc --crate-name build_rs_example src/main.rs --crate-type bin -C opt-level=3 -C codegen-units=1 --remap-path-prefix=/build=/ --cfg feature="default" --edition 2021 -C linker=/nix/store/vr15iyyykg9zai6fpgvhcgyw7gckl78w-gcc-wrapper-14.3.0/bin/cc --out-dir target/bin -L dependency=target/deps --cap-lints allow -L /build/source/target/build/build_rs_example.out --color always
rust_build_rs_example> Running phase: installPhase
rust_build_rs_example> Running phase: fixupPhase
rust_build_rs_example> shrinking RPATHs of ELF executables and libraries in /nix/store/af5l1sgkdh7ag7rch5cmqhd3fc0jm84c-rust_build_rs_example-0.1.0
rust_build_rs_example> shrinking /nix/store/af5l1sgkdh7ag7rch5cmqhd3fc0jm84c-rust_build_rs_example-0.1.0/bin/build_rs_example
rust_build_rs_example> checking for references to /build/ in /nix/store/af5l1sgkdh7ag7rch5cmqhd3fc0jm84c-rust_build_rs_example-0.1.0...
rust_build_rs_example> patching script interpreter paths in /nix/store/af5l1sgkdh7ag7rch5cmqhd3fc0jm84c-rust_build_rs_example-0.1.0
rust_build_rs_example> stripping (with command strip and flags -S -p) in  /nix/store/af5l1sgkdh7ag7rch5cmqhd3fc0jm84c-rust_build_rs_example-0.1.0/bin
rust_build_rs_example> shrinking RPATHs of ELF executables and libraries in /nix/store/18vapgr2d2337qww6diy9vfyc8a505gx-rust_build_rs_example-0.1.0-lib
rust_build_rs_example> shrinking /nix/store/18vapgr2d2337qww6diy9vfyc8a505gx-rust_build_rs_example-0.1.0-lib/lib/build_rs_example/build_script_build
rust_build_rs_example> checking for references to /build/ in /nix/store/18vapgr2d2337qww6diy9vfyc8a505gx-rust_build_rs_example-0.1.0-lib...
rust_build_rs_example> patching script interpreter paths in /nix/store/18vapgr2d2337qww6diy9vfyc8a505gx-rust_build_rs_example-0.1.0-lib
rust_build_rs_example> stripping (with command strip and flags -S -p) in  /nix/store/18vapgr2d2337qww6diy9vfyc8a505gx-rust_build_rs_example-0.1.0-lib/lib
```

```bash
[nix-shell:~/build_rs_example/crate2nix]$ nix build . -L --dry-run
warning: Git tree '/home/nixos/build_rs_example' is dirty
build_rs_example-crate2nix> Running phase: unpackPhase
build_rs_example-crate2nix> unpacking source archive /nix/store/v5c8nlqfnnmbxd485vcnicn6znhwk00n-crate2nix
build_rs_example-crate2nix> source root is crate2nix
build_rs_example-crate2nix> Running phase: buildPhase
build_rs_example-crate2nix> +++ crate2nix generate -f ./Cargo.toml -o Cargo-generated.nix -h /nix/store/dwvdwandk5b1471dwdyqhzzgrbi5z9ar-build_rs_example-crate2nix/crate-hashes.json
build_rs_example-crate2nix> Generated Cargo-generated.nix successfully.
this derivation will be built:
  /nix/store/hh15d9cjbn40cnq9f9q4rxkqfc6mkw0h-rust_build_rs_example-0.1.0.drv
```

```bash
nix show-derivation --pretty /nix/store/hh15d9cjbn40cnq9f9q4rxkqfc6mkw0h-rust_build_rs_example-0.1.0.drv
...
```

## configurePhase

```bash
echo_colored() {
  local echo_args="";
  while [[ "x$1" =~ ^x- ]]; do
    echo_args+=" $1"
    shift
  done

  local start_escape="$(printf '\033[0;1;32m')"
  local reset="$(printf '\033[0m')"
  echo $echo_args $start_escape"$@"$reset

}

echo_error() {
  local echo_args="";
  while [[ "x$1" =~ ^x- ]]; do
    echo_args+=" $1"
    shift
  done

  local start_escape="$(printf '\033[0;1;31m')"
  local reset="$(printf '\033[0m')"
  echo $echo_args $start_escape"$@"$reset

}

noisily() {
  echo_colored -n "Running "
  echo $@

  $@
}

source /nix/store/g1s6vwma4kjpqhqvjw17627w5w9mmw51-lib.sh

noisily cd "."



runHook preConfigure

symlink_dependency() {
  # $1 is the nix-store path of a dependency
  # $2 is the target path
  i=$1
  ln -s -f $i/lib/*.rlib $2 #*/
  ln -s -f $i/lib/*.so $i/lib/*.dylib $2 #*/
  if [ -e $i/env ]; then
      source $i/env
  fi
}

# The following steps set up the dependencies of the crate. Two
# kinds of dependencies are distinguished: build dependencies
# (used by the build script) and crate dependencies. For each
# dependency we have to:
#
# - Make its Rust library available to rustc. This is done by
#   symlinking all library dependencies into a directory that
#   can be provided to rustc.
# - Accumulate linking flags. These flags are largely used for
#   linking native libraries.
#
# The crate link flags are added to the `link` and `link.final`
# files. The `link` file is used for linkage in the current
# crate. The `link.final` file will be copied to the output and can
# be used by downstream crates to get the linker flags of this
# crate.

mkdir -p target/{deps,lib,build,buildDeps}
chmod uga+w target -R
echo  > target/link
echo  > target/link.final

# Prepare crate dependencies
for i in ; do
  symlink_dependency $i target/deps
  if [ -e "$i/lib/link" ]; then
    cat $i/lib/link >> target/link
    cat $i/lib/link >> target/link.final
  fi
done

# Prepare crate build dependencies that are used for the build script.
for i in ; do
  symlink_dependency $i target/buildDeps
  if [ -e "$i/lib/link" ]; then
    cat $i/lib/link >> target/link.build
  fi
done

# Remove duplicate linker flags from the build dependencies.
if [[ -e target/link.build ]]; then
  sort -uo target/link.build target/link.build
fi

# Remove duplicate linker flags from the dependencies.
sort -uo target/link target/link
tr '\n' ' ' < target/link > target/link_

# Remove duplicate linker flags from the that are written
# to the derivation's output.
sort -uo target/link.final target/link.final

EXTRA_BUILD=""
BUILD_OUT_DIR=""

# Set up Cargo Environment variables: https://doc.rust-lang.org/cargo/reference/environment-variables.html
export CARGO_PKG_NAME=build_rs_example
export CARGO_PKG_VERSION=0.1.0
export CARGO_PKG_AUTHORS=""
export CARGO_PKG_DESCRIPTION=""

export CARGO_CFG_TARGET_ARCH=x86_64
export CARGO_CFG_TARGET_OS=linux
export CARGO_CFG_TARGET_FAMILY="unix"
export CARGO_CFG_UNIX=1
export CARGO_CFG_TARGET_ENV="gnu"
export CARGO_CFG_TARGET_ENDIAN=little
export CARGO_CFG_TARGET_POINTER_WIDTH=64
export CARGO_CFG_TARGET_VENDOR=unknown

export CARGO_MANIFEST_DIR=$(pwd)
export CARGO_MANIFEST_LINKS=
export DEBUG=""
export OPT_LEVEL="3"
export TARGET="x86_64-unknown-linux-gnu"
export HOST="x86_64-unknown-linux-gnu"
export PROFILE=release
export OUT_DIR=$(pwd)/target/build/build_rs_example.out
export CARGO_PKG_VERSION_MAJOR=0
export CARGO_PKG_VERSION_MINOR=1
export CARGO_PKG_VERSION_PATCH=0
export CARGO_PKG_VERSION_PRE=""
export CARGO_PKG_HOMEPAGE=""
export CARGO_PKG_LICENSE=""
export CARGO_PKG_LICENSE_FILE=""
export CARGO_PKG_README=""
export CARGO_PKG_REPOSITORY=""
export CARGO_PKG_RUST_VERSION=""
export NUM_JOBS=$NIX_BUILD_CORES
export RUSTC="rustc"
export RUSTDOC="rustdoc"

BUILD=""
if [[ ! -z "" ]] ; then
   BUILD=
elif [[ -e "build.rs" ]]; then
   BUILD="build.rs"
fi

# Compile and run the build script, when available.
if [[ ! -z "$BUILD" ]] ; then
   echo_build_heading "$BUILD" build_rs_example
   mkdir -p target/build/build_rs_example
   EXTRA_BUILD_FLAGS=""
   if [ -e target/link.build ]; then
     EXTRA_BUILD_FLAGS="$EXTRA_BUILD_FLAGS $(tr '\n' ' ' < target/link.build)"
   fi
   noisily rustc --crate-name build_script_build $BUILD --crate-type bin -C opt-level=3 -C codegen-units=1 --edition 2021 \
     --cfg feature=\"default\" --out-dir target/build/build_rs_example --emit=dep-info,link \
     -L dependency=target/buildDeps  --cap-lints allow $EXTRA_BUILD_FLAGS --color always

   mkdir -p target/build/build_rs_example.out
   export RUST_BACKTRACE=1
   BUILD_OUT_DIR="-L $OUT_DIR"
   mkdir -p $OUT_DIR

   (
     # Features should be set as environment variable for build scripts:
     # https://doc.rust-lang.org/cargo/reference/environment-variables.html#environment-variables-cargo-sets-for-build-scripts
     for feature in DEFAULT; do
       export CARGO_FEATURE_$feature=1
     done

     target/build/build_rs_example/build_script_build | tee target/build/build_rs_example.opt
   )

   set +e
   # We want to support the new prefix invocation syntax which uses two colons
   # See https://doc.rust-lang.org/cargo/reference/build-scripts.html#outputs-of-the-build-script

   EXTRA_BUILD=$(sed -n "s/^cargo::\{0,1\}rustc-flags=\(.*\)/\1/p" target/build/build_rs_example.opt | tr '\n' ' ' | sort -u)
   EXTRA_FEATURES=$(sed -n "s/^cargo::\{0,1\}rustc-cfg=\(.*\)/--cfg \1/p" target/build/build_rs_example.opt | tr '\n' ' ')
   EXTRA_LINK_ARGS=$(sed -n "s/^cargo::\{0,1\}rustc-link-arg=\(.*\)/-C link-arg=\1/p" target/build/build_rs_example.opt | tr '\n' ' ')
   EXTRA_LINK_ARGS_BINS=$(sed -n "s/^cargo::\{0,1\}rustc-link-arg-bins=\(.*\)/-C link-arg=\1/p" target/build/build_rs_example.opt | tr '\n' ' ')
   EXTRA_LINK_ARGS_LIB=$(sed -n "s/^cargo::\{0,1\}rustc-link-arg-lib=\(.*\)/-C link-arg=\1/p" target/build/build_rs_example.opt | tr '\n' ' ')
   EXTRA_LINK_LIBS=$(sed -n "s/^cargo::\{0,1\}rustc-link-lib=\(.*\)/\1/p" target/build/build_rs_example.opt | tr '\n' ' ')
   EXTRA_LINK_SEARCH=$(sed -n "s/^cargo::\{0,1\}rustc-link-search=\(.*\)/\1/p" target/build/build_rs_example.opt | tr '\n' ' ' | sort -u)


   # We want to read part of every line that has cargo:rustc-env= prefix and
   # export it as environment variables. This turns out tricky if the lines
   # have spaces: we can't wrap the command in double quotes as that captures
   # all the lines in single output. We can't use while read loop because
   # exporting from inside of it doesn't make it to the outside scope. We
   # can't use xargs as export is a built-in and does not work from it. As a
   # last resort then, we change the IFS so that the for loop does not split
   # on spaces and reset it after we are done. See ticket #199298.
   #
   _OLDIFS="$IFS"
   IFS=$'\n'
   for env in $(sed -n "s/^cargo::\{0,1\}rustc-env=\(.*\)/\1/p" target/build/build_rs_example.opt); do
     export "$env"
   done
   IFS="$_OLDIFS"

   CRATENAME=$(echo build_rs_example | sed -e "s/\(.*\)-sys$/\U\1/" -e "s/-/_/g")
   # SemVer allows version numbers to contain alphanumeric characters and `.+-`
   # which aren't legal bash identifiers.
   # https://semver.org/#backusnaur-form-grammar-for-valid-semver-versions
   CRATEVERSION=$(echo 0.1.0 | sed -e "s/[\.\\+-]/_/g")
   grep -P "^cargo:(?!:?(rustc-|warning=|rerun-if-changed=|rerun-if-env-changed))" target/build/build_rs_example.opt \
     | awk -F= "/^cargo::metadata=/ {  gsub(/-/, \"_\", \$2); print \"export \" toupper(\"DEP_$(echo $CRATENAME)_\" \$2) \"=\" \"\\\"\"\$3\"\\\"\"; next }
                /^cargo:/ { sub(/^cargo::?/, \"\", \$1); gsub(/-/, \"_\", \$1); print \"export \" toupper(\"DEP_$(echo $CRATENAME)_\" \$1) \"=\" \"\\\"\"\$2\"\\\"\"; print \"export \" toupper(\"DEP_$(echo $CRATENAME)_$(echo $CRATEVERSION)_\" \$1) \"=\" \"\\\"\"\$2\"\\\"\"; next }" > target/env
   set -e
fi
runHook postConfigure
```


## buildPhase

```bash
# configure & source common build functions
LIB_RUSTC_OPTS="-C opt-level=3 -C codegen-units=1 --remap-path-prefix=$NIX_BUILD_TOP=/  --cfg feature=\"default\" --edition 2021 -C linker=/nix/store/vr15iyyykg9zai6fpgvhcgyw7gckl78w-gcc-wrapper-14.3.0/bin/cc -C metadata=e169fa3f6d -C extra-filename=-e169fa3f6d --crate-type lib"
BIN_RUSTC_OPTS="-C opt-level=3 -C codegen-units=1 --remap-path-prefix=$NIX_BUILD_TOP=/  --cfg feature=\"default\" --edition 2021 -C linker=/nix/store/vr15iyyykg9zai6fpgvhcgyw7gckl78w-gcc-wrapper-14.3.0/bin/cc"
LIB_EXT=".so"
LIB_PATH=""
LIB_NAME="build_rs_example"

CRATE_NAME='build_rs_example'

setup_link_paths

if [[ -e "$LIB_PATH" ]]; then
   build_lib "$LIB_PATH"

elif [[ -e src/lib.rs ]]; then
   build_lib src/lib.rs

fi

mkdir -p target/bin
BIN_NAME='build_rs_example'
BIN_PATH='src/main.rs'

  build_bin "$BIN_NAME" "$BIN_PATH"

# If crateBin is empty and hasCrateBin is not set then we must try to
# detect some kind of bin target based on some files that might exist.

# Remove object files to avoid "wrong ELF type"
find target -type f -name "*.o" -print0 | xargs -0 rm -f
runHook postBuild
```

## installPhase

```bash
runHook preInstall
# always create $out even if we do not have binaries. We are detecting binary targets during compilation, if those are missing there is no way to only have $lib
mkdir $out
if [[ -s target/env ]]; then
  mkdir -p $lib
  cp target/env $lib/env
fi
if [[ -s target/link.final ]]; then
  mkdir -p $lib/lib
  cp target/link.final $lib/lib/link
fi
if [[ "$(ls -A target/lib)" ]]; then
  mkdir -p $lib/lib
  cp -r target/lib/* $lib/lib #*/
  for library in $lib/lib/*.so $lib/lib/*.dylib; do #*/
    ln -s $library $(echo $library | sed -e "s/-e169fa3f6d//")
  done
fi
if [[ "$(ls -A target/build)" ]]; then # */
  mkdir -p $lib/lib
  cp -r target/build/* $lib/lib # */
fi
if [[ -d target/bin ]]; then
  if [[ "$(ls -A target/bin)" ]]; then
    mkdir -p $out/bin
    cp -rP target/bin/* $out/bin # */
  fi
fi
runHook postInstall
```

