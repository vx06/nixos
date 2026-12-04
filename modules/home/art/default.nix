{ pkgs, inputs, ... }:
{
  home.packages = with pkgs; [
    # TODO: flake or own pkg for elegoo slicer
    # https://github.com/NixOS/nixpkgs/issues/513195
    #(orca-slicer.override {
    #  withNvidiaGLWorkaround = true;
    #  glew = glew.override {
    #    enableEGL = false;
    #  };
    #})
    (inputs.elegoo-slicer.packages.${pkgs.stdenv.hostPlatform.system}.default.override { 
      withNvidiaGLWorkaround = true;
    })
    blender
    shotcut
  ];
}
