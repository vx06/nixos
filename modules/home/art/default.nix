{ pkgs, inputs, ... }:
{
  home.packages = with pkgs; [
    (inputs.elegoo-slicer.packages.${pkgs.stdenv.hostPlatform.system}.default.override {
      withNvidiaGLWorkaround = true;
    })
    blender
    shotcut
  ];
}
