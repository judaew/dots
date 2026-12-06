{
  autoPatchelfHook,
  fetchurl,
  gmp,
  lib,
  openssl,
  stdenv,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "simplex-chat";
  version = "7.0.2";

  src = fetchurl {
    url = "https://github.com/simplex-chat/simplex-chat/releases/download/v${finalAttrs.version}/simplex-chat-ubuntu-24_04-x86_64";
    hash = "sha256-iV+xTPqmYtHAlH8vhxFB/IloD+PnC/9kw2bL6eWapPA=";
  };

  nativeBuildInputs = [ autoPatchelfHook ];

  buildInputs = [
    gmp
    openssl
    zlib
  ];

  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    install -Dm0755 "$src" "$out/bin/simplex-chat"
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    HOME="$(mktemp -d)" "$out/bin/simplex-chat" --version
    runHook postInstallCheck
  '';

  meta = {
    description = "";
    homepage = "https://simplex.chat";
    changelog = "https://github.com/simplex-chat/simplex-chat/releases";
    license = lib.licenses.agpl3Only;
    mainProgram = "simplex-chat";
    maintainers = [ ];
    platforms = [ "x86_64-linux" ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
})
