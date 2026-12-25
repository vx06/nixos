{ inputs, ... }:
{
  programs.noctalia = {
    enable = true;
    systemd.enable = true;
    settings = {
      # theme: see ./theme
      bar = {
        default = {
          capsule_group = [
            {
              fill = "surface_container";
              id = "g1";
              members = [
                "cpu"
                "ram"
                "temp"
              ];
              opacity = 1;
              padding = 6;
            }
          ];
          center = [ "workspaces" ];
          end = [
            "redxtech/super-productivity:next-task"
            "jrohland/claudecode:pill"
            "clipboard"
            "andrewdems/vpn-manager:bar"
            "network"
            "bluetooth"
            "volume"
            "brightness"
            "battery"
            "notifications"
            "control-center"
            "session"
          ];
          position = "top";
          margin_edge = 10;
          margin_ends = 5;
          padding = 16;
          capsule = true;
          start = [
            "wallpaper"
            "group:g1"
            "clock"
            "media"
          ];
        };
      };
      shell = {
        offline_mode = false;
        launch_apps_as_systemd_services = true;
        # TODO: enable passwordless auth for greeter sync
        greeter_sync.auto_sync = true;
        polkit_agent = true;
        font_family = "JetBrainsMono NF";
        animation = {
          enabled = true;
          speed = 1.5;
        };
        panel = {
          transparency_mode = "glass";
          launcher_placement = "floating";
          open_near_click_control_center = true;
          open_near_click_launcher = true;
        };
      };
      audio = {
        enable_overdrive = true;
      };
      idle = {
        behavior = {
          lock = {
            action = "lock";
            enabled = true;
            timeout = 300;
          };
          lock-and-suspend = {
            action = "lock_and_suspend";
            enabled = true;
            timeout = 600;
          };
          screen-off = {
            action = "screen_off";
            enabled = true;
            timeout = 450;
          };
        };
        behavior_order = [
          "lock"
          "screen-off"
          "lock-and-suspend"
        ];
      };
      wallpaper = {
        enabled = true;
        default.path = "${inputs.self}/assets/wallpapers/ruins.jpg";
        directory = builtins.path { path = inputs.self + /assets/wallpapers; };
      };
      plugins = {
        enabled = [
          "andrewdems/vpn-manager"
          "redxtech/super-productivity"
          "cleboost/ssh-launcher"
          "jrohland/claudecode"
        ];
        source = [
          {
            name = "official";
            kind = "git";
            location = "https://github.com/noctalia-dev/official-plugins";
            enabled = true;
          }
          {
            name = "community";
            kind = "git";
            location = "https://github.com/noctalia-dev/community-plugins";
            enabled = true;
          }
        ];
      };
      plugin_settings = {
        "redxtech/super-productivity" = {
          auto_start = true;
          rest_token_file = ./superproductivity_token;
        };
        "jrohland/claudecode" = {
          refresh_interval = 3;
          currency = "eur";
          pill_metric = "both";
        };
      };
      location = {
        auto_locate = true;
      };
      weather = {
        enabled = true;
        refresh_minutes = 15;
        unit = "metric";
        effects = true;
      };
    };
  };
}
