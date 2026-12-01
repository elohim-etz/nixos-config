{
  pkgs,
  lib,
  inputs,
  themeColors,
  ...
}: let
  c = themeColors;

  # Luciole needs "#rrggbb"; accept values with or without the "#".
  hex = color:
    if lib.hasPrefix "#" color
    then color
    else "#${color}";

  accent = c.mauve;

  palette = lib.mapAttrs (_: hex) {
    primary = accent;
    on_primary = c.crust;
    primary_container = c.surface1;
    on_primary_container = accent;

    secondary = c.blue;
    on_secondary = c.crust;
    secondary_container = c.surface1;
    on_secondary_container = c.blue;

    tertiary = c.teal;
    on_tertiary = c.crust;
    tertiary_container = c.surface1;
    on_tertiary_container = c.teal;

    error = c.red;
    on_error = c.crust;
    error_container = c.surface1;
    on_error_container = c.red;

    surface = c.base;
    on_surface = c.text;
    on_surface_variant = c.subtext0;
    surface_container_low = c.mantle;
    surface_container = c.surface0;
    surface_container_high = c.surface1;
    surface_container_highest = c.surface2;

    outline_variant = c.surface2;
    shadow = c.crust;
    scrim = "#000000";
    hover = c.surface1;
    on_hover = c.text;
  };
in {
  imports = [inputs.luciole.homeModules.default];

  programs.luciole = {
    enable = true;

    settings = {
      schema_version = 1;

      browser = {
        # Layout
        view_mode = "grid";
        density = "compact";
        show_preview = true;
        preview_width = 360;
        always_show_status_bar = true;
        always_show_tab_bar = false;
        show_folder_in_title = true;
        remember_folder_views = false;

        # Sorting
        sort_by = "name";
        sort_descending = false;
        directories_first = true;
        hidden_last = false;
        show_hidden = false;

        # Behaviour
        activation_mode = "double_click";
        typing_mode = "search";
        drop_action = "menu";
        browse_archives = true;
        switch_to_new_tab = true;
        restore_last_window = false;
        single_window = false;
        terminal_command = "kitty";

        # Safety
        confirm_permanent_deletion = true;
        confirm_drive_removal = true;
        show_permanent_deletion = false;

        # Thumbnails
        thumbnail_policy = "local";
        thumbnail_max_file_mib = 64;
        thumbnail_cache_mib = 512;
        calculate_folder_sizes = true;

        color_scheme = "auto";
        background_opacity = 1.0;
        corner_radius_scale = 1.0;
        reduce_animations = false;
      };
    };
  };

  xdg.configFile."luciole/colors.toml".source =
    (pkgs.formats.toml {}).generate "luciole-colors.toml" {colors = palette;};
}
