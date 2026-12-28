{
  lib,
  rustPlatform,
  stdenv,
  versionCheckHook,
  platforms,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "clap-validator";
  version = "0.4.1";
  rev = "152b9823e992d782c5c1fd33bca0295478b919aa";

  src = fetchGit {
    url = "https://github.com/free-audio/clap-validator";
    ref = "refs/tags/${finalAttrs.version}";
    inherit (finalAttrs) rev;
  };

  cargoLock = {
    lockFile = "${finalAttrs.src}/Cargo.lock";
    allowBuiltinFetchGit = true;
  };

  postPatch = ''
    # clack-plugin's doctest references a README missing from the vendored source.
    substituteInPlace "$cargoDepsCopy"/clack-plugin-*/src/lib.rs \
      --replace-fail '#[doc = include_str!("../../README.md")]' ""

    # The tests assume target/debug even when Cargo builds with --target.
    substituteInPlace tests/validate.rs \
      --replace-fail 'target/debug/' 'target/${stdenv.hostPlatform.rust.rustcTarget}/debug/'
  '';

  # Remap temporary build paths for reproducible builds.
  preBuild = ''
    export NIX_RUSTFLAGS="--remap-path-prefix=$NIX_BUILD_TOP=/build"
  '';

  # Avoid races when creating macOS plug-in bundles.
  doCheck = true;
  dontUseCargoParallelTests = true;

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    description = "Validate CLAP audio plug-ins";
    homepage = "https://github.com/free-audio/clap-validator";
    license = lib.licenses.mit;
    mainProgram = "clap-validator";
    inherit platforms;
  };
})
