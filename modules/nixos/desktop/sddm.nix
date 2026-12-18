_: {
  services.xserver.enable = true;

  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };

  # Session-level, not compositor-level: niri's module used to enable it implicitly
  services.gnome.gnome-keyring.enable = true;
}
