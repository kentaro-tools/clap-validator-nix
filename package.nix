{
  lib,
  rustPlatform,
  versionCheckHook,
  platforms,
}:
let
  version = "0.4.1";
  rev = "152b9823e992d782c5c1fd33bca0295478b919aa";

  src = fetchGit {
    url = "https://github.com/free-audio/clap-validator";
    ref = "refs/tags/${version}";
    inherit rev;
  };
in
rustPlatform.buildRustPackage {
  pname = "clap-validator";
  inherit version src;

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
