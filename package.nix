{
  lib,
  stdenvNoCC,
  fetchurl,
  unzip,
  versionCheckHook,
}:
let
  # Release filenames include the build number and commit as well as the tag.
  asset = "clap-validator-0.4.1-127-g152b982-macos-15-aarch64.zip";
  sha256 = "719a0248ea431718bb7c92c8a0b9a78afa0bb23d692cf452e80973fe8b89282d";
  version = builtins.head (lib.splitString "-" (lib.removePrefix "clap-validator-" asset));
in
stdenvNoCC.mkDerivation {
  pname = "clap-validator";
  inherit version;

  src = fetchurl {
    url = "https://github.com/free-audio/clap-validator/releases/download/${version}/${asset}";
    inherit sha256;
  };

  nativeBuildInputs = [ unzip ];
  dontBuild = true;
  dontFixup = true;

  # The release zip contains a tarball whose name uses an older version.
  unpackPhase = ''
    runHook preUnpack
    unzip -q "$src"
    tar -xzf clap-validator-*.tar.gz
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 clap-validator "$out/bin/clap-validator"
    runHook postInstall
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    description = "Validate CLAP audio plug-ins";
    homepage = "https://github.com/free-audio/clap-validator";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "clap-validator";
    platforms = [ "aarch64-darwin" ];
  };
}
