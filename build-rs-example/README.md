# motivation

This is a minimal example 

This repos featues a cargo project with a:

* build.rs (which generates rust code: foobar.rs)
* src/main.rs (this includes the foobar.rs and executes it)

After compiling and running, one sees something like:

    ./result/bin/build_rs_example 
    1111hi from foobar.rs

In particular we look at OUT_DIR which is used in two compiles:

* build_script_run (build.rs) execution
* compile of (src/main.rs)

The code is copied from the coreutils program but is a concept shared in many projects.

# build.rs

'cargo build', the legacy/official backend to build rust programs splits 
the build of this example crate into 3 program invocations, each having
an individual set of environment variables:

1. build the build.rs into build_script_build binary
2. execution of build_script_build
3. build of build_rs_example (src/main.rs)

so we end up with **3 distinct steps** to build the binary.

# nix abstractions

This project is compiled by 4 different nix abstractions:

* cargo2nix            0.12.0
* crate2nix            0.14.1
* crane                0.23.0
* naersk               8d97452673640eb7fabe428e8b6a425bc355008b (Jan 2026)

Each directory contains a flake and you can simply run:

    nix build .

A special role has the cargo (nix-backend) because it wants to be as close to cargo legacy as possible

* https://github.com/nixcloud/cargo (libnix branch, 0.89 rustc)

# build.rs problems

A key problem is that if we also split the build in 3 phases the nix guarantee
of a 'clean build' becomes really hard.

## implementation details results

* [cargo2nix](README.cargo2nix.md)
* [crate2nix](README.crate2nix.md)
* [crane](README.crane.md)
* [naersk](README.naersk.md)

# results

* 3 of the 4 implementations outsource this problem by calling `cargo build` and 
* only `crate2nix` builds build.rs into build_script_build but runs it inside the same mkDerivation (in the configurePhase) and later uses it (in the buildPhase)
