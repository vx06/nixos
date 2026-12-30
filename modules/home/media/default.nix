{ pkgs, inputs, ... }:
{
  home.packages = with pkgs; [
    jellyfin-desktop
    feishin
    inputs.subtui.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  programs = {
    mpv.enable = true;
    cava.enable = true;
  };
}
