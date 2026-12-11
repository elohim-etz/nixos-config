{pkgs, ...}: let
  common = import ./common.nix {inherit pkgs;};
in
  pkgs.mkShell {
    name = "rust";

    packages = with pkgs;
      [
        # Rust toolchain
        rustc
        cargo
        rustfmt
        clippy
        rust-analyzer

        # Native build tools for crates with C/C++ dependencies
        gcc
        gnumake
        cmake
        pkg-config
      ]
      ++ common.packages;

    # Make Rust standard-library sources available to rust-analyzer.
    RUST_SRC_PATH = "${pkgs.rustPlatform.rustLibSrc}";
    RUST_BACKTRACE = "1";

    shellHook = ''
      export DEVSHELL_NAME="rust"
      ${common.shellHook}

      echo "rustc:  $(rustc --version)"
      echo "cargo:  $(cargo --version)"
    '';
  }
