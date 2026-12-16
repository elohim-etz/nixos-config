{
  config,
  pkgs,
  ...
}: let
  vscode = import ../../../lib/vscode-config.nix {inherit pkgs;};
in {
  home.packages = [pkgs.rscode];

  home.file = {
    # Keep RSCode's settings and keybindings in sync with VSCodium.
    ".rscode/User/settings.json".text = builtins.toJSON vscode.settings;
    ".rscode/User/keybindings.json".text = builtins.toJSON vscode.keybindings;

    # RSCode can load the same extensions declared for VSCodium.
    ".rscode/extensions".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.vscode-oss/extensions";
  };
}
