{ pkgs, ... }:
{
  imports = [
    ./vesktop.nix
  ];

  home.packages = with pkgs; [
    signal-desktop
    mumble
  ];

}
