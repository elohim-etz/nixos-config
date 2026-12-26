{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  jq,
  wrapGAppsHook3,
  cairo,
  glib,
  glib-networking,
  gtk3,
  libx11,
  libxcb,
  libxkbcommon,
  openssl,
  sqlite,
  curl,
  vulkan-loader,
  wayland,
  webkitgtk_4_1,
}: let
  version = "1.151.0.5";

  # Published Linux archive hashes from the upstream release metadata.
  supportedSystems = {
    "x86_64-linux" = {
      arch = "x64";
      hash = "sha256:f8e2db834aff73436fda7116a53b5c308b80310004fe53dca269244ce1873a43";
    };
    "aarch64-linux" = {
      arch = "arm64";
      hash = "sha256:170a2eaebd65049ee42bdd34840a79ed6caf28f0086e87577139d5532951089e";
    };
  };

  target = supportedSystems.${stdenv.hostPlatform.system} or (throw "rscode is only available on x86_64-linux and aarch64-linux");
in
  stdenv.mkDerivation {
    pname = "rscode";
    inherit version;

    src = fetchurl {
      url = "https://github.com/rokartur/rscode/releases/download/v${version}/RSCode-${version}-linux-${target.arch}.tar.gz";
      inherit (target) hash;
    };

    nativeBuildInputs = [
      autoPatchelfHook
      jq
      wrapGAppsHook3
    ];

    buildInputs = [
      cairo
      glib
      glib-networking
      gtk3
      libx11
      libxcb
      libxkbcommon
      openssl
      sqlite
      stdenv.cc.cc.lib
      webkitgtk_4_1
    ];

    runtimeDependencies = [
      vulkan-loader
      wayland
    ];

    dontStrip = true;
    dontWrapGApps = true;

    # Disable upstream's self-updater; Nix owns the installed version.
    postPatch = ''
      jq 'del(.updateUrl)' resources/app/product.json > product.json.new
      mv product.json.new resources/app/product.json
    '';

    installPhase = ''
      runHook preInstall
      mkdir --parents $out/bin $out/lib
      cp --recursive . $out/lib/rscode
      ln --symbolic $out/lib/rscode/bin/rscode $out/bin/rscode
      install -D --mode=644 com.rokartur.rscode.desktop --target-directory=$out/share/applications
      install -D --mode=644 rscode.png --target-directory=$out/share/icons/hicolor/512x512/apps
      runHook postInstall
    '';

    postFixup = ''
      wrapGApp $out/lib/rscode/rscode --suffix PATH : ${lib.makeBinPath [curl]}
    '';

    meta = {
      description = "VS Code, rebuilt in Rust";
      homepage = "https://github.com/rokartur/rscode";
      license = lib.licenses.asl20;
      mainProgram = "rscode";
      platforms = builtins.attrNames supportedSystems;
      sourceProvenance = [lib.sourceTypes.binaryNativeCode];
    };
  }
