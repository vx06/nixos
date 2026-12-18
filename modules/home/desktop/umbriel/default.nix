{
  config,
  inputs,
  lib,
  ...
}:
let
  cursor = config.home.pointerCursor;
  palette =
    (lib.importJSON "${config.catppuccin.sources.palette}/palette.json")
    .${config.catppuccin.flavor}.colors;
in
{
  imports = [
    inputs.umbriel.homeModules.default
    ./binds.nix
  ];

  programs.umbriel = {
    enable = true;
    settings = {
      # noctalia starts through its systemd service, so no autostart needed
      general.show_cheatsheet = false;

      environment.ELECTRON_OZONE_PLATFORM_HINT = "auto";

      appearance = {
        border_width = 1;
        corner_radius = 8;
        shadow.softness = 20;
      };

      colors.border = {
        focused = palette.overlay2.hex;
        unfocused = palette.crust.hex;
      };

      layout.extent_presets = [
        0.33333
        0.5
      ];

      input = {
        middle_click_paste = false;
        keyboard = {
          layout = "de";
          options = "caps:escape";
        };
        touchpad.natural_scroll = true;
        cursor = lib.optionalAttrs cursor.enable {
          theme = cursor.name;
          size = cursor.size;
        };
      };

      window_rule = [
        {
          match.app_id = "^firefox$";
          default_maximize = true;
        }
        {
          match.title = "^(Picture-in-Picture|Picture in picture)$";
          default_floating = true;
          default_maximize = false;
          default_position = {
            x = 20;
            y = 20;
            anchor = "bottom_right";
          };
        }
        {
          match.app_id = "^kitty$";
          default_scrolling_extent = 0.5;
        }
        # Floating rules from umbriel's packaged config, which these settings replace
        {
          match.app_id = "^dev.noctalia.Noctalia$";
          default_floating = true;
          default_floating_size_px = {
            width = 1020;
            height = 900;
          };
        }
        {
          match.app_id = "^dev.noctalia.UmbrielSharePicker$";
          default_floating = true;
          default_floating_size_px = {
            width = 800;
            height = 600;
          };
        }
        {
          match.app_id = "^dev.noctalia.UmbrielShortcuts$";
          default_floating = true;
          default_floating_size_px = {
            width = 940;
            height = 640;
          };
        }
      ];

      layer_rule = [
        {
          match.namespace = "^noctalia-notification$";
          block_capture = true;
        }
        # Blur behind noctalia's glass panels
        {
          match.namespace = "^noctalia-(bar-[^\"]+|notification|dock|panel|attached-panel|osd|desktop-widget-[^\"]*)$";
          blur = true;
          blur_ignore_alpha = 0.4;
          blur_popups = true;
        }
        {
          match.namespace = "^noctalia-(notification|dock|panel|attached-panel|osd)$";
          blur_optimized = false;
        }
      ];
    };
  };
}
