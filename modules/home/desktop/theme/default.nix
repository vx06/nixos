# Theming is driven by the noctalia palette
# default: custom "Abyss" palette (abyss.json)
# or one generated from the wallpaper
# shell, kitty, neovim, btop, GTK, Qt and umbriel follow it live.
# CLI tools (bat, yazi, starship, nushell, ...) use kitty's ANSI colors
# TODO: Catppuccin stays for cursors, firefox, vesktop, vscode, anki

#   noctalia msg color-scheme-set wallpaper m3-tonal-spot   # colors follow the wallpaper
#   noctalia msg color-scheme-set custom Abyss              # back to the static palette
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  builtinTemplate =
    path: "${config.programs.noctalia.package}/share/noctalia/assets/templates/${path}";
  qtctSettings = qtct: {
    Appearance = {
      style = "Fusion";
      custom_palette = true;
      color_scheme_path = "${config.xdg.configHome}/${qtct}/colors/noctalia.conf";
    };
  };
in
{
  imports = [
    inputs.catppuccin.homeModules.catppuccin
  ];

  catppuccin = {
    enable = true;
    autoEnable = true;
    cache.enable = false;
    firefox.force = true;
    vesktop.enable = true;
    vscode.profiles.default.enable = true;
    anki.enable = true;
    cursors = {
      enable = config.programs.umbriel.enable;
      accent = "dark";
    };
  }
  # These apps take their colors from noctalia now
  //
    lib.genAttrs
      [
        "kitty"
        "btop"
        "kvantum"
        "bat"
        "yazi"
        "starship"
        "skim"
        "atuin"
        "nushell"
      ]
      (_: {
        enable = false;
      });

  programs.noctalia = {
    customPalettes.Abyss = ./abyss.json;
    settings.theme = {
      mode = "dark";
      source = "custom";
      custom_palette = "Abyss";
      builtin = "Catppuccin";
      community_palette = "Catppuccin Lavender"; # = mocha
      # Only used with source = "wallpaper"
      wallpaper_scheme = "m3-tonal-spot";
      terminal_colors = "standard"; # keep distinct ANSI hues, so syntax highlighting stays readable

      # User templates instead of builtin_ids: the built-in apply scripts edit kitty.conf
      # and umbriel's config.toml, which are read-only home-manager links here.
      templates.user = {
        kitty = {
          input_path = builtinTemplate "kitty/kitty.conf";
          output_path = "$XDG_CONFIG_HOME/kitty/themes/noctalia.conf";
          post_hook = "pkill -USR1 kitty || true"; # reload colors; the process is .kitty-wrapped
        };
        nvim = {
          input_path = "${./nvim.lua}";
          output_path = "$XDG_CONFIG_HOME/nvim/colors/noctalia.lua"; # running nvims watch this
        };
        btop = {
          input_path = builtinTemplate "btop/btop.theme";
          output_path = "$XDG_CONFIG_HOME/btop/themes/noctalia.theme";
          post_hook = "pkill -USR2 -x btop || true";
        };
        gtk3 = {
          input_path = builtinTemplate "gtk/gtk3.css";
          output_path = "$XDG_CONFIG_HOME/gtk-3.0/noctalia.css";
        };
        gtk4 = {
          input_path = builtinTemplate "gtk/gtk4.css";
          output_path = "$XDG_CONFIG_HOME/gtk-4.0/noctalia.css";
        };
        qt = {
          input_path = builtinTemplate "qt/qtct.conf";
          output_path = [
            "$XDG_CONFIG_HOME/qt5ct/colors/noctalia.conf"
            "$XDG_CONFIG_HOME/qt6ct/colors/noctalia.conf"
          ];
        };
        # umbriel watches its includes and reloads on change
        umbriel = {
          input_path = builtinTemplate "umbriel/umbriel.toml";
          output_path = "$XDG_CONFIG_HOME/umbriel/noctalia.toml";
        };
      };
    };
  };

  home.pointerCursor.enable = true;

  gtk = {
    enable = true;
    colorScheme = "dark";
    # adw-gtk3 reads the libadwaita color variables that noctalia.css redefines
    theme = {
      name = "adw-gtk3-dark";
      package = pkgs.adw-gtk3;
    };
    gtk3.extraCss = ''@import url("noctalia.css");'';
    gtk4.extraCss = ''@import url("noctalia.css");'';
  };

  # Fusion style with the palette noctalia renders for qt5ct/qt6ct
  qt = {
    enable = true;
    platformTheme.name = "qtct";
    qt5ctSettings = qtctSettings "qt5ct";
    qt6ctSettings = qtctSettings "qt6ct";
  };

  fonts.fontconfig = {
    enable = true;
  };
}
