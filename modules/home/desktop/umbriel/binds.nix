{
  pkgs,
  lib,
  config,
  ...
}:
let
  brightnessctl = lib.getExe pkgs.brightnessctl;
  noctaliaMsg = "spawn noctalia msg";
  # Same location niri's screenshot-path used
  screenshot = "--save-to-file --copy-to-clipboard --directory ~/Screenshots";

  noRepeat = action: {
    inherit action;
    repeat = false;
  };
  whenLocked = action: {
    inherit action;
    allow_when_locked = true;
  };

  directions = {
    H = "left";
    J = "down";
    K = "up";
    L = "right";
  };
in
{
  programs.umbriel.settings.keybinds =
    lib.optionalAttrs config.programs.noctalia.enable {
      "Mod+Ctrl+Shift+Alt+L" = noRepeat "${noctaliaMsg} session lock";
      "Mod+Space" = noRepeat "${noctaliaMsg} panel-toggle launcher";

      # umbriel has no built-in screenshot action; noctalia provides it
      "Mod+S" = noRepeat "${noctaliaMsg} screenshot-region --no-show-cursor ${screenshot}";
      "Mod+Alt+S" = noRepeat "${noctaliaMsg} screenshot-fullscreen --no-show-cursor ${screenshot}";
      "Mod+Shift+S" = noRepeat "${noctaliaMsg} screenshot-window ${screenshot}";
    }
    // {
      "Mod+T" = noRepeat "spawn kitty";
      "Mod+B" = noRepeat "spawn firefox";
      "Mod+Q" = noRepeat "window-close";
      "Mod+Shift+Q" = noRepeat "window-kill";
      "Mod+C" = "column-center";

      "Mod+R" = "window-cycle-primary-extent";
      "Mod+Ctrl+R" = "window-cycle-primary-extent-back";
      "Mod+Shift+R" = "window-cycle-secondary-extent";

      "Mod+O" = noRepeat "overview-toggle";
      "Mod+Shift+O" = noRepeat "overview-toggle spread";
      "Mod+M" = noRepeat "session-quit";
      "Mod+Ctrl+Shift+M" = noRepeat "session-quit skip-confirmation";
      "Mod+F1" = noRepeat "cheatsheet-toggle";
      # Escape hatch when a game or VM grabs all shortcuts
      "Mod+Shift+Escape" = {
        action = "shortcuts-inhibit-toggle";
        allow_when_inhibited = true;
        repeat = false;
      };

      "Mod+H" = "window-focus-left";
      "Mod+J" = "window-focus-or-workspace-down";
      "Mod+K" = "window-focus-or-workspace-up";
      "Mod+L" = "window-focus-right";
      "Mod+Tab" = "window-focus-last";

      "Mod+Shift+H" = "column-move-left";
      "Mod+Shift+J" = "window-move-or-workspace-down";
      "Mod+Shift+K" = "window-move-or-workspace-up";
      "Mod+Shift+L" = "column-move-right";

      # Stack the window into the neighbouring column, or split it back out
      "Mod+Comma" = "window-consume-or-expel-left";
      "Mod+Period" = "window-consume-or-expel-right";

      # Tab groups
      "Mod+W" = noRepeat "column-toggle-tabbed";
      "Mod+Alt+H" = "column-focus-tab-previous";
      "Mod+Alt+L" = "column-focus-tab-next";

      "Mod+Minus" = "window-modify-primary-extent -0.1";
      "Mod+Plus" = "window-modify-primary-extent +0.1";
      "Mod+Ctrl+Minus" = "window-modify-secondary-extent -0.1";
      "Mod+Ctrl+Plus" = "window-modify-secondary-extent +0.1";

      "Mod+F" = noRepeat "window-toggle-maximize";
      "Mod+Shift+F" = noRepeat "window-toggle-fullscreen";
      "Mod+Ctrl+F" = noRepeat "window-toggle-maximize-to-edges";
      "Mod+Alt+F" = noRepeat "window-toggle-windowed-fullscreen";

      "Mod+V" = noRepeat "window-toggle-floating";
      "Mod+Shift+V" = noRepeat "window-focus-switch-floating";
      "Mod+P" = noRepeat "window-toggle-pinned";

      # Scratchpad (Mod+Space is the launcher)
      "Mod+Ctrl+Space" = "scratchpad-toggle";
      "Mod+Shift+Space" = noRepeat "window-toggle-scratchpad";

      "Mod+Y" = noRepeat "workspace-set-layout toggle";

      # Mouse
      "Mod+WheelUp" = {
        action = "workspace-previous";
        cooldown_ms = 150;
      };
      "Mod+WheelDown" = {
        action = "workspace-next";
        cooldown_ms = 150;
      };
      "Mod+Shift+WheelUp" = "window-focus-left";
      "Mod+Shift+WheelDown" = "window-focus-right";
      "Mod+Ctrl+WheelUp" = "zoom-in";
      "Mod+Ctrl+WheelDown" = "zoom-out";
      "Mod+Ctrl+MouseMiddle" = "zoom-reset";
      "Mod+MouseMiddle" = "layout-scroll-drag";

      XF86AudioMute = whenLocked "spawn wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
      XF86AudioMicMute = whenLocked "spawn wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle";
      XF86AudioRaiseVolume = whenLocked "spawn wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+";
      XF86AudioLowerVolume = whenLocked "spawn wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-";
      XF86MonBrightnessUp = whenLocked "spawn ${brightnessctl} set 5%+";
      XF86MonBrightnessDown = whenLocked "spawn ${brightnessctl} set 5%-";
      XF86AudioPlay = whenLocked "spawn playerctl play-pause";
      XF86AudioPrev = whenLocked "spawn playerctl previous";
      XF86AudioNext = whenLocked "spawn playerctl next";
    }
    // (
      builtins.listToAttrs
      <| lib.mapCartesianProduct (
        { key, cmd }:
        let
          combination =
            {
              output-focus = "Ctrl";
              column-move-to-output = "Shift+Alt";
              workspace-move-to-output = "Shift+Ctrl";
            }
            .${cmd};
        in
        lib.nameValuePair "Mod+${combination}+${key}" "${cmd}-${directions.${key}}"
      )
      <| {
        key = builtins.attrNames directions;
        cmd = [
          "output-focus"
          "column-move-to-output"
          "workspace-move-to-output"
        ];
      }
    )
    // (
      9
      |> builtins.genList (
        i:
        let
          ws = toString (i + 1);
        in
        [
          (lib.nameValuePair "Mod+${ws}" "workspace-switch --index ${ws}")
          (lib.nameValuePair "Mod+Ctrl+${ws}" "column-move-to-workspace --index ${ws}")
          (lib.nameValuePair "Mod+Shift+${ws}" "window-move-to-workspace-silent --index ${ws}")
        ]
      )
      |> lib.flatten
      |> builtins.listToAttrs
    );
}
