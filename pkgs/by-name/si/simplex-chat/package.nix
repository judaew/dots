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
  version = "7.1.7";

  src = fetchurl {
    url = "https://github.com/simplex-chat/simplex-chat/releases/download/v${finalAttrs.version}/simplex-chat-ubuntu-24_04-x86_64";
    hash = "sha256-gyZ80arQ6r32K0MdlqdzK6bxQEfmT07at61JYy9uyyc=";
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
    runHook postInstall
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    HOME="$(mktemp -d)" "$out/bin/simplex-chat" --version
    runHook postInstallCheck
  '';

  meta = {
    description = "SimpleX Chat CLI";
    homepage = "https://simplex.chat";
    changelog = "https://github.com/simplex-chat/simplex-chat/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.agpl3Only;
    mainProgram = "simplex-chat";
    maintainers = [ lib.maintainers.judaew ];
    platforms = [ "x86_64-linux" ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
})
