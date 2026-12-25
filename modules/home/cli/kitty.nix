{ pkgs, ... }:
{
  programs.kitty = {
    enable = true;
    font = {
      name = "JetBrainsMono Nerd Font";
      package = pkgs.nerd-fonts.jetbrains-mono;
    };
    enableGitIntegration = true;
    settings = {
      background_opacity = 0.85;
      shell = "nu";
      confirm_os_window_close = 0;
    };
    # Colors rendered by noctalia from its palette (modules/home/desktop/theme);
    # globinclude stays silent while the file does not exist yet
    extraConfig = "globinclude themes/noctalia.conf";
  };
}
