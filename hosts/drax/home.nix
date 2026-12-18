_: {
  # umbriel monitor config overwrite
  programs.umbriel.settings.output = {
    DP-1 = {
      mode = "1920x1080@165";
      position = [
        1080
        420
      ];
      focus_at_startup = true;
    };
    HDMI-A-1 = {
      mode = "1920x1080@60";
      transform = "90";
      position = [
        0
        0
      ];
    };
  };
  # X11 games enumerate resolutions from the primary monitor
  programs.umbriel.settings.general.xwayland_primary_output = "DP-1";

  programs.noctalia.settings.bar.default.monitor = {
    dp1 = {
      match = "DP-1";
      enabled = true;
    };
    hdmi-a-1 = {
      match = "HDMI-A-1";
      enabled = false;
    };
  };
}
