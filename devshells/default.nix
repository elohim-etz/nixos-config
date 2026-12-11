{pkgs, ...}: let
  common = import ./common.nix {inherit pkgs;};
in
  pkgs.mkShell {
    name = "nixos-config";

    packages = with pkgs;
      [
        # nix development
        just
        alejandra
        statix
        deadnix
        nixd
        nix-update
        cachix
        nh
      ]
      ++ common.packages;

    shellHook = ''
      export DEVSHELL_NAME="nixos-config"
      ${common.shellHook}
    '';
  }
