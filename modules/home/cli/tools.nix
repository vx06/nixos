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
    bat.enable = true;
    btop.enable = true;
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
