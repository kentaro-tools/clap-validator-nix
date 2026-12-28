{
  lib,
  stdenvNoCC,
  fetchurl,
  unzip,
  autoPatchelfHook,
  libgcc,
  versionCheckHook,
  sources,
}:
let
  inherit (stdenvNoCC) hostPlatform;
  inherit (sources.${hostPlatform.system}) asset sha256;
  version = builtins.head (lib.splitString "-" (lib.removePrefix "clap-validator-" asset));
in
stdenvNoCC.mkDerivation {
  pname = "clap-validator";
  inherit version;

  src = fetchurl {
    url = "https://github.com/free-audio/clap-validator/releases/download/${version}/${asset}";
    inherit sha256;
  };

  nativeBuildInputs = [ unzip ] ++ lib.optional hostPlatform.isLinux autoPatchelfHook;
  buildInputs = lib.optional hostPlatform.isLinux libgcc;
  dontBuild = true;
  dontFixup = hostPlatform.isDarwin;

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
    platforms = builtins.attrNames sources;
  };
}
