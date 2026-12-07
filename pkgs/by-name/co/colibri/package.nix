{
  lib,
  stdenv,
  fetchFromGitHub,
  makeWrapper,
  gnumake,
  python3,
  symlinkJoin,
  autoAddDriverRunpath,
  nix-update-script,
  cudaSupport ? false,
  cudaPackages ? {},
  cudaArch ? "portable",
  arch ?
    if stdenv.hostPlatform.isx86_64
    then "x86-64-v3"
    else "armv8-a",
}: let
  inherit (lib) getLib getOutput optionals optionalString;

  # CUDA imposes an upper bound on the host compiler version; keep the C and
  # CUDA parts on the same (supported) toolchain.
  effectiveStdenv =
    if cudaSupport
    then cudaPackages.backendStdenv
    else stdenv;

  # The launcher, GGUF importer and OpenAI server need no third-party Python
  # packages. Optional Pillow / NumPy support and the separate converters
  # (torch/safetensors) stay out of the runtime closure.
  pythonEnv = python3;

  # The Makefile links against $(CUDA_HOME)/lib64, while nixpkgs installs the
  # redistributables under lib/. Merge the headers and libraries the build
  # needs into one root and provide the lib64 alias.
  cudaHome = symlinkJoin {
    name = "colibri-cuda-home";
    paths = optionals cudaSupport [
      cudaPackages.cuda_cudart
      (getOutput "include" cudaPackages.cuda_profiler_api)
      (getOutput "include" cudaPackages.libcublas)
      (getLib cudaPackages.libcublas)
    ];
    postBuild = optionalString cudaSupport ''
      ln -sfn lib $out/lib64
    '';
  };

  makeFlags =
    [
      "ARCH=${arch}"
    ]
    ++ optionals cudaSupport [
      "CUDA=1"
      "CUDA_HOME=${cudaHome}"
      "NVCC=${lib.getExe cudaPackages.cuda_nvcc}"
      "CUDA_ARCH=${cudaArch}"
    ];

  installFlags = [
    "PREFIX="
    "BINDIR=/bin"
    "LIBEXECDIR=/lib/colibri"
  ];

  version = "2.4.0";
in
  effectiveStdenv.mkDerivation (finalAttrs: {
    pname = "colibri";
    inherit version;

    src = fetchFromGitHub {
      owner = "JustVugg";
      repo = "colibri";
      rev = "v${finalAttrs.version}";
      hash = "sha256-DJG9UouIycgVE+InYvqu7Iy8EdG6JTQH7Frel+wCrw4=";
    };

    # CUDA 12.9 declares these glibc additions noexcept; upstream's shim
    # otherwise clears __THROW and creates a conflicting glibc declaration.
    postPatch = optionalString cudaSupport ''
      substituteInPlace c/glibc_c23_math_compat.h \
        --replace-fail '#define __THROW' '#define __THROW noexcept(true)'
    '';

    strictDeps = true;

    nativeBuildInputs =
      [
        gnumake
        makeWrapper
      ]
      ++ optionals cudaSupport [
        cudaPackages.cuda_nvcc
        autoAddDriverRunpath
      ];

    buildInputs =
      [
        pythonEnv
        (getLib effectiveStdenv.cc.cc)
      ]
      ++ optionals cudaSupport [
        cudaPackages.cuda_cudart
        (getOutput "include" cudaPackages.cuda_profiler_api)
        (getLib cudaPackages.libcublas)
        (getOutput "include" cudaPackages.libcublas)
      ];

    # The engine RPATH points at the lib64 -> lib alias above. Keep patchelf from
    # deciding that the alias is not a real library directory and dropping it.
    dontShrinkRpath = cudaSupport;

    preBuild = optionalString cudaSupport ''
      # nvcc does not read NIX_CFLAGS_COMPILE. Point it at the merged CUDA root
      # (cuda_runtime.h from cudart, cublas*.h from cuBLAS).
      export NVCC_PREPEND_FLAGS="-I${cudaHome}/include ''${NVCC_PREPEND_FLAGS:-}"
    '';

    buildPhase = ''
      runHook preBuild
      # DESTDIR is expanded by this shell, not passed through make: a literal
      # `$out` would be treated as the make variable `$o` and install into `ut`.
      make -C c install ${lib.escapeShellArgs makeFlags} \
        ${lib.escapeShellArgs installFlags} \
        DESTDIR="$out"
      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall

      # `make install` puts the launcher in $out/bin and the engines in
      # $out/lib/colibri. The launcher resolves the engines relative to its own
      # directory, so move it beside them and use $out/bin/coli for the wrapper.
      mv $out/bin/coli $out/lib/colibri/coli
      ln -s ../lib/colibri/colibri $out/bin/colibri

      makeWrapper ${pythonEnv}/bin/python $out/bin/coli \
        --add-flags "$out/lib/colibri/coli" \
        --set PYTHONPATH "$out/lib/colibri:${pythonEnv}/${python3.sitePackages}" \
        --set PYTHONDONTWRITEBYTECODE 1

      runHook postInstall
    '';

    # The upstream C test suite is not hermetic (timing/io_uring), so validate
    # the installed layout and the Python import surface instead.
    doCheck = false;
    doInstallCheck = true;
    installCheckPhase = ''
      runHook preInstallCheck
      export PYTHONDONTWRITEBYTECODE=1

      test -x $out/lib/colibri/colibri
      test -x $out/lib/colibri/olmoe
      test -x $out/lib/colibri/qwen36
      test -f $out/lib/colibri/tools/iq3xxs_grid.json
      ${optionalString cudaSupport ''
        test -x $out/lib/colibri/deepseek_v4
      ''}
      $out/bin/coli --version
      PYTHONPATH=$out/lib/colibri ${pythonEnv}/bin/python -c 'import openai_server'

      runHook postInstallCheck
    '';

    passthru.updateScript = nix-update-script {};

    meta = with lib; {
      description = "Run large MoE models in pure C, with experts streamed from disk";
      homepage = "https://github.com/JustVugg/colibri";
      license = licenses.asl20;
      platforms = platforms.linux;
      mainProgram = "coli";
    };
  })
