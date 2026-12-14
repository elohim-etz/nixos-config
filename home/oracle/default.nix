{
  lib,
  pkgs,
  username,
  ...
}: {
  imports = [../naveen/remote.nix];

  home = {
    username = lib.mkForce username;
    homeDirectory = lib.mkForce "/home/${username}";

    # Extra packages only for this server (merged with remote.nix's list)
    packages = with pkgs; [
      dig
      doggo
      tcpdump
      ncdu
      lazydocker
    ];

    shellAliases.hmu = "home-manager switch --flake github:elohim-etz/nixos-config#oracle --refresh --accept-flake-config -b hm-bak";
  };

  # top-level, NOT inside `home`
  programs = {
    git = {
      enable = true;
      settings.user = {
        name = "Naveen";
        email = "133593113+elohim-etz@users.noreply.github.com";
      };
    };
  };

  targets.genericLinux.enable = true; # non-NixOS only
}
