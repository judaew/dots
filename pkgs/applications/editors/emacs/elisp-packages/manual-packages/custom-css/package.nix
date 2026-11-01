{
  lib,
  fetchFromGitHub,
  melpaBuild,
  emacs,
  pkg-config,
  gtk3,
}:

melpaBuild {
  pname = "custom-css";
  version = "0-unstable-2026-09-14";

  src = fetchFromGitHub {
    owner = "florommel";
    repo = "custom-css";
    rev = "dd980c8494bc4244eaff11bef3e2e62ca7aef5f2";
    hash = "sha256-FiWdj++QK9Bov9gfe7KQH8wcD0xctaJzYb43/1XhFj0=";
  };

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ gtk3 ];

  env.EMACS_INCLUDE_DIR = "${emacs}/include";

  preBuild = ''
    make
  '';

  files = ''
    (:defaults "custom-css-module.so")
  '';

  meta = {
    description = "Style Emacs's GTK widgets with custom CSS";
    homepage = "https://github.com/florommel/custom-css";
    platforms = lib.platforms.linux;
    license = lib.licenses.gpl3Only;
  };
}
