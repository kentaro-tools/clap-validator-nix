{
  lib,
  rustPlatform,
  versionCheckHook,
  src,
  platforms,
}:
rustPlatform.buildRustPackage {
  pname = "clap-validator";
  version = (lib.importTOML "${src}/Cargo.toml").package.version;
  inherit src;

  cargoLock = {
    lockFile = "${src}/Cargo.lock";
    allowBuiltinFetchGit = true;
  };

  # Keep temporary build paths out of Rust panic messages.
  preBuild = ''
    export NIX_RUSTFLAGS="--remap-path-prefix=$NIX_BUILD_TOP=/build"
  '';

  # Integration tests build plug-ins with nested Cargo calls and assume target/debug.
  doCheck = false;

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    description = "Validate CLAP audio plug-ins";
    homepage = "https://github.com/free-audio/clap-validator";
    license = lib.licenses.mit;
    mainProgram = "clap-validator";
    inherit platforms;
  };
}
