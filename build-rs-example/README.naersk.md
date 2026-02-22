# naersk

seems it calls `cargo build`

```bash
[nixos@nixos:~/build_rs_example/naersk]$ nix build . -L 
warning: Git tree '/home/nixos/build_rs_example' is dirty
build_rs_example> Running phase: unpackPhase
build_rs_example> unpacking source archive /nix/store/nkkazgi1dydmzvj130xf0aq8ilwmj80h-source
build_rs_example> source root is source
build_rs_example> Running phase: patchPhase
build_rs_example> Running phase: updateAutotoolsGnuConfigScriptsPhase
build_rs_example> Running phase: configurePhase
build_rs_example> [naersk] cargo_version (read): 1.91.0 (ea2d97820 2025-10-10)
build_rs_example> [naersk] cargo_message_format (set): json-diagnostic-rendered-ansi
build_rs_example> [naersk] cargo_release: --release
build_rs_example> [naersk] cargo_options:
build_rs_example> [naersk] cargo_build_options: $cargo_release -j "$NIX_BUILD_CORES" --message-format=$cargo_message_format
build_rs_example> [naersk] cargo_test_options: $cargo_release -j "$NIX_BUILD_CORES" -vv
build_rs_example> [naersk] RUST_TEST_THREADS: 8
build_rs_example> [naersk] cargo_bins_jq_filter: select(.reason == "compiler-artifact" and .executable != null and .profile.test == false)
build_rs_example> [naersk] cargo_build_output_json (created): /build/tmp.Q820DfrlRV
build_rs_example> [naersk] RUSTFLAGS:
build_rs_example> [naersk] CARGO_BUILD_RUSTFLAGS:
build_rs_example> [naersk] CARGO_BUILD_RUSTFLAGS (updated):  --remap-path-prefix /nix/store/nqfnfxjzsk4ng5f5s88df0pc195xml4y-crates-io-dependencies=/sources --remap-path-prefix /nix/store/5kpp7689ipfg6f9dzbjpvxdqyd460kac-git-dependencies=/sources
build_rs_example> [naersk] pre-installing dep /nix/store/nr9hvwgygw78kjv2bkbkqslg9crk77c2-build_rs_example-deps-0.1.0
build_rs_example> Running phase: buildPhase
build_rs_example> cargo build $cargo_release -j "$NIX_BUILD_CORES" --message-format=$cargo_message_format
build_rs_example>    Compiling build_rs_example v0.1.0 (/build/source)
build_rs_example>     Finished `release` profile [optimized] target(s) in 0.47s
build_rs_example> Running phase: installPhase
build_rs_example> [naersk] Using file /build/tmp.Q820DfrlRV to retrieve build (executable) products
build_rs_example> [naersk] found executable build_rs_example -> /nix/store/svyhnip634891r8f1b42yp88idjb39n7-build_rs_example-0.1.0/bin/build_rs_example
build_rs_example> Running phase: fixupPhase
build_rs_example> shrinking RPATHs of ELF executables and libraries in /nix/store/svyhnip634891r8f1b42yp88idjb39n7-build_rs_example-0.1.0
build_rs_example> shrinking /nix/store/svyhnip634891r8f1b42yp88idjb39n7-build_rs_example-0.1.0/bin/build_rs_example
build_rs_example> checking for references to /build/ in /nix/store/svyhnip634891r8f1b42yp88idjb39n7-build_rs_example-0.1.0...
build_rs_example> patching script interpreter paths in /nix/store/svyhnip634891r8f1b42yp88idjb39n7-build_rs_example-0.1.0
build_rs_example> stripping (with command strip and flags -S -p) in  /nix/store/svyhnip634891r8f1b42yp88idjb39n7-build_rs_example-0.1.0/bin
```

### buildPhase

```bash
runHook preBuild

export SOURCE_DATE_EPOCH=1

cargo_ec=0

logRun cargo $cargo_options build $cargo_build_options >> $cargo_build_output_json || cargo_ec="$?"

if [ "$cargo_ec" -ne "0" ]; then
  # We allow non-json output (with jq -R, try, catch) as tests might also produce output
  # See: https://github.com/nix-community/naersk/issues/353
  cat "$cargo_build_output_json" | jq -cMrR '
    . as $line
    | try (fromjson | select(.message.rendered != null) | .message.rendered) catch $line
  '
  log "cargo returned with exit code $cargo_ec, exiting"
  exit "$cargo_ec"
fi

runHook postBuild
```

### configurePhase

```bash
unHook preConfigure

export SOURCE_DATE_EPOCH=1

logRun() {
  >&2 echo "$@"
  eval "$@"
}

log() {
  >&2 echo "[naersk]" "$@"
}

cargo_build_output_json=$(mktemp)
cargo_version=$(cargo --version | grep -oP 'cargo \K.*')

# Use colored diagnostics if supported
if ! [[ "$cargo_version" < "1.38" ]]; then
  cargo_message_format="json-diagnostic-rendered-ansi"
else
  cargo_message_format="json"
fi

# Limit test threads to NIX_BUILD_CORES by default
export RUST_TEST_THREADS="${RUST_TEST_THREADS:-$NIX_BUILD_CORES}"

# Logging various build variables for debugging
log "cargo_version (read): $cargo_version"
log "cargo_message_format (set): $cargo_message_format"
log "cargo_release: $cargo_release"
log "cargo_options: $cargo_options"
log "cargo_build_options: $cargo_build_options"
log "cargo_test_options: $cargo_test_options"
log "RUST_TEST_THREADS: $RUST_TEST_THREADS"
log "cargo_bins_jq_filter: $cargo_bins_jq_filter"
log "cargo_build_output_json (created): $cargo_build_output_json"
log "RUSTFLAGS: $RUSTFLAGS"
log "CARGO_BUILD_RUSTFLAGS: $CARGO_BUILD_RUSTFLAGS"

# Handle Rust source path remapping for reproducibility
if [ -n "$RUSTFLAGS" ]; then
  RUSTFLAGS="$RUSTFLAGS --remap-path-prefix $cratesio_sources=/sources"
  RUSTFLAGS="$RUSTFLAGS --remap-path-prefix $git_sources=/sources"
  log "RUSTFLAGS (updated): $RUSTFLAGS"
else
  if [ -z "$CARGO_BUILD_RUSTFLAGS" ]; then
    export CARGO_BUILD_RUSTFLAGS=""
  fi
  CARGO_BUILD_RUSTFLAGS="$CARGO_BUILD_RUSTFLAGS --remap-path-prefix $cratesio_sources=/sources"
  CARGO_BUILD_RUSTFLAGS="$CARGO_BUILD_RUSTFLAGS --remap-path-prefix $git_sources=/sources"
  log "CARGO_BUILD_RUSTFLAGS (updated): $CARGO_BUILD_RUSTFLAGS"
fi

mkdir -p target

# Touch all source files to make them recent
find . -type f -exec touch {} +

# Pre-install build artifacts from dependencies if present
for dep in $builtDependencies; do
  log "pre-installing dep $dep"
  if [ -d "$dep/target" ]; then
    rsync -rl --no-perms --no-owner --no-group --chmod=+w --executability $dep/target/ target
  fi
  if [ -f "$dep/target.tar.zst" ]; then
    /nix/store/4i4q6abxjxnwf4j0ksc2zcb7byaxnrxi-zstd-1.5.7-bin/bin/zstd -d "$dep/target.tar.zst" --stdout | tar -x
  fi
  if [ -d "$dep/target" ]; then
    chmod +w -R target
  fi
done

export CARGO_HOME=${CARGO_HOME:-$PWD/.cargo-home}
mkdir -p $CARGO_HOME

cp "$cargoconfig" $CARGO_HOME/config.toml
# Symlink for backwards compatibility
ln -s ./config.toml $CARGO_HOME/config

runHook postConfigure
```

### installPhase

```bash
runHook preInstall

export SOURCE_DATE_EPOCH=1

mkdir -p $out/bin

if [ -f "$cargo_build_output_json" ]; then
  log "Using file $cargo_build_output_json to retrieve build (executable) products"
  while IFS= read -r to_copy; do
    bin_path=$(jq -cMr '.executable' <<<"$to_copy")
    bin_name="$(basename "$bin_path")"
    log "found executable $bin_name -> $out/bin/$bin_name"
    cp "$bin_path" "$out/bin/$bin_name"
  done < <(jq -cMr "$cargo_bins_jq_filter" <"$cargo_build_output_json")
else
  log "$cargo_build_output_json: file wasn't written, using less reliable copying method"
  find target -type f -executable \
    -not -name '*.so' -a -not -name '*.dylib' \
    -exec cp {} $out/bin \;
fi

runHook postInstall
```
