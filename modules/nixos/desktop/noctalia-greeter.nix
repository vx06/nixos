{ config, lib, ... }:
let
  inherit (config.services.displayManager) defaultSession;
in
{
  services = {
    displayManager.noctalia-greeter = {
      enable = true;
      # greeter.toml is a read-only store symlink, so the greeter cannot remember the
      # last session. A desktop file name (e.g. "umbriel") is accepted as well as Name=.
      settings.session = lib.mkIf (defaultSession != null) { default = defaultSession; };
    };
    gnome.gnome-keyring.enable = true;
  };
  security.pam.services.greetd.enableGnomeKeyring = true;
}
