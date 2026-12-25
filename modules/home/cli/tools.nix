{
  pkgs,
  inputs,
  config,
  ...
}:
{
  imports = [
    inputs.nix-index-database.homeModules.default
  ];

  home.packages = with pkgs; [
    tokei
    igrep
    systemctl-tui
    onefetch
    bluetui
    caligula
    tenki
    tarts
    sshs
    proton-vpn
    dust
    charm-freeze
    wthrr
    dive
  ];

  programs = {
    bat = {
      enable = true;
      config.theme = "ansi"; # terminal colors, so it follows the noctalia palette
    };
    btop = {
      enable = true;
      settings = {
        color_theme = "noctalia"; # rendered by noctalia (modules/home/desktop/theme)
        theme_background = false; # keep kitty's translucent background
      };
    };
    fd.enable = true;
    lsd.enable = true;
    skim.enable = true;
    ripgrep.enable = true;
    nh = {
      enable = true;
      clean.enable = true;
      flake = "${config.home.homeDirectory}/config";
    };
    nix-index-database.comma.enable = true;
  };
  services.playerctld.enable = true;
}
