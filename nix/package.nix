# vbump as a Nix package (buildRustPackage, dependencies vendored from the
# checked-in Cargo.lock, id_vstore among them). build.rs compiles src/*.vlt with
# Voltaic as a library, so no voltaic binary is needed here.
{
  lib,
  rustPlatform,
  git,
}: let
  manifest = (lib.importTOML ../Cargo.toml).package;
in
  rustPlatform.buildRustPackage {
    pname = "vbump";
    inherit (manifest) version;

    src = lib.fileset.toSource {
      root = ../.;
      fileset = lib.fileset.unions [
        ../Cargo.toml
        ../Cargo.lock
        ../build.rs
        ../src
      ];
    };

    cargoLock.lockFile = ../Cargo.lock;

    # rusqlite (through id_vstore's db) builds its bundled SQLite: nixpkgs'
    # cargoUseSystemLibs hook would link a system libsqlite3 that is not there.
    dontCargoUseSystemLibs = true;

    doCheck = true;
    # The forge test builds a proposal's commit with git plumbing and pushes it to
    # a bare repository under $TMPDIR; git wants a HOME it can read.
    nativeCheckInputs = [git];
    preCheck = ''
      export HOME="$TMPDIR"
    '';

    meta = {
      inherit (manifest) description;
      homepage = manifest.repository;
      license = lib.licenses.mit;
      mainProgram = "vbump";
      platforms = lib.platforms.linux;
    };
  }
