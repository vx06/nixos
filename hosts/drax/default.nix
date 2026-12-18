{
  inputs,
  pkgs,
  lib,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
    ../common
    ../../modules/nixos
    ../../modules/nixos/hardware/nvidia.nix
    ../../modules/nixos/gaming
    ../../modules/nixos/tools/wireshark.nix
    inputs.home-manager.nixosModules.home-manager
  ];

  networking.hostName = "drax";
  networking.networkmanager.enable = true;
  networking.networkmanager.plugins = with pkgs; [
    networkmanager-openvpn
  ];

  # simplex chat
  networking.firewall.allowedTCPPorts = [ 35000 ];

  boot.loader.grub = {
    enable = true;
    device = "/dev/nvme0n1";
  };
  boot.kernelPackages = pkgs.linuxPackages_zen;
  boot.plymouth.enable = true;

  # TODO: check out bootvine after reinstall
  #  fonts.packages = lib.optional (
  #        with config.services; bootvine.enable && kmscon.enable
  #      ) pkgs.nerd-fonts.jetbrains-mono;
  #
  #      services = {
  #        bootvine.enable = true;
  #
  #        # NOTE: Changing the palette here affects bootvine too
  #        kmscon = {
  #          enable = true;
  #          useXkbConfig = true;
  #          config = {
  #            hwaccel = config.hardware.graphics.enable;
  #            libseat = true;
  #            font-name = "JetBrainsMono Nerd Font Mono";
  #          };
  #        };
  #      };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    users.vx.imports = [
      ../../modules/home
      ../../modules/home/apps
      ../../modules/home/art
      ../../modules/home/cli
      ../../modules/home/communication
      ../../modules/home/desktop
      ../../modules/home/gaming
      ../../modules/home/media
      ../../modules/home/productivity
      ../../modules/home/secrets/sops.nix
      ./home.nix
    ];
    startAsUserService = true;
    overwriteBackup = true;
    backupFileExtension = "hm-backup";
    extraSpecialArgs = {
      inherit inputs;
    };
  };

  system.stateVersion = "26.05";
}
