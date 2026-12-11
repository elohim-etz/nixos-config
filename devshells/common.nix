{pkgs, ...}: {
  packages = with pkgs; [
    # core cli utilities
    git
    curl
    wget
    ripgrep
    fd
    fzf
    jq
    tree
    unzip
    zip

    # system info
    btop
    fastfetch

    # editor
    neovim
  ];

  shellHook = ''
    fastfetch
    echo ""
    printf "→ Entered devshell: %s\n" "$DEVSHELL_NAME"
  '';
}
