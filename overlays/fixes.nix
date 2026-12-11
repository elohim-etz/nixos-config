final: prev: let
  serverVersion = "v4.23.0";

  serverJs = final.fetchurl {
    url = "https://dl.strem.io/server/${serverVersion}/desktop/server.js";
    hash = "sha256-Cmnf2sbgiEW6w8M/6Jwl8UyMKZ2PK7J0RXZJWmDcQ+g=";
  };
in {
  # Backport NixOS/nixpkgs#600519 until it is merged upstream.
  stremio-linux-shell = prev.stremio-linux-shell.overrideAttrs (finalAttrs: old: {
    version = "1.3.1";

    src = final.fetchFromGitHub {
      owner = "Stremio";
      repo = "stremio-linux-shell";
      tag = "v${finalAttrs.version}";
      hash = "sha256-Yl1drUvBNkW8Wrqf222Mt+IX+ID56pxAmTOJLOEibXk=";
    };

    # Rust deps must be re-vendored when src changes
    cargoDeps = final.rustPlatform.fetchCargoVendor {
      inherit (finalAttrs) pname version src;
      hash = "sha256-YeC1yrYQNnpIQt5iKX+Vr83BBY9Ff1TQ50AlchALqwY=";
    };

    patches = [
      (final.fetchpatch {
        name = "stremio-linux-shell-1.3.1-out-path.patch";
        url = "https://raw.githubusercontent.com/3x0dio/nixpkgs/9c0d2054531ef425ba906aa119091035f94528c6/pkgs/by-name/st/stremio-linux-shell/out-path.patch";
        hash = "sha256-8lORbhejLZrgqcma7pjvAGoyouJEivd4Ys0W65Pldqs=";
      })
    ];

    # Use a pinned server.js instead of downloading it during the build
    postPatch =
      (old.postPatch or "")
      + ''
        cp ${serverJs} data/server.js
        mkdir -p target/server
        cp ${serverJs} target/server/server.js
        echo ${serverVersion} > target/server/server.version
      '';

    # Fixes "GStreamer element appsink not found"
    buildInputs =
      (old.buildInputs or [])
      ++ (with final.gst_all_1; [
        gst-plugins-base
        gst-plugins-good
        gst-plugins-bad
        gst-libav
      ]);
  });
}
