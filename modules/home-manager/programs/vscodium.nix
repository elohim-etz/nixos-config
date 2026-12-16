{pkgs, ...}: let
  vscode = import ../../../lib/vscode-config.nix {inherit pkgs;};
in {
  programs.vscodium = {
    enable = true;

    profiles.default = {
      inherit (vscode) extensions;
      userSettings = vscode.settings;
      inherit (vscode) keybindings;
    };
  };
}
