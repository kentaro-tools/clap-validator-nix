{
  fetchFromGitHub,
  lib,
  rustPlatform,
  stdenv,
  versionCheckHook,
  platforms,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "clap-validator";
  version = "0.4.1";

  src = fetchFromGitHub {
    owner = "free-audio";
    repo = "clap-validator";
    tag = finalAttrs.version;
    hash = "sha256-4GmmZIMRoPUEbsT34iCaOWRhYmhMonF9BXnc/rFQV0M=";
  };

  cargoHash = "sha256-m6VebZM8jVm22Xk8URpHF+UAHOJWYC74Ha3bpFuz1VU=";

  postPatch = ''
    # clack-plugin's doctest references a README missing from the vendored source.
    substituteInPlace "$cargoDepsCopy"/source-git-*/clack-plugin-*/src/lib.rs \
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

  postInstall = ''
    install -Dm644 "$src/LICENSE" "$out/share/licenses/clap-validator/LICENSE"
  '';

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
