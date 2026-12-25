{
  inputs,
  pkgs,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
    ./fluxer
    ../common
    ../../modules/nixos
    ../../modules/nixos/hardware/nvidia.nix
    ../../modules/nixos/gaming
    ../../modules/nixos/tools/wireshark.nix
    inputs.home-manager.nixosModules.home-manager
  ];

  networking = {
    hostName = "drax";
    networkmanager = {
      enable = true;
      plugins = with pkgs; [
        networkmanager-openvpn
      ];
    };
  };

  # Login screen on the main monitor only
  services.displayManager.noctalia-greeter.settings.output.name = "DP-1";

  boot = {
    loader.grub = {
      enable = true;
      device = "/dev/nvme0n1";
    };
    kernelPackages = pkgs.linuxPackages_zen;
    plymouth.enable = true;
  };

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
