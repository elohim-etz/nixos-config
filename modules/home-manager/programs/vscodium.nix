{pkgs, ...}:
let
  vscode = import ../../../lib/vscode-config.nix {inherit pkgs;};
in {
  programs.vscodium = {
    enable = true;

    profiles.default = {
      extensions = vscode.extensions;
      userSettings = vscode.settings;
      keybindings = vscode.keybindings;
    };
  };
}
