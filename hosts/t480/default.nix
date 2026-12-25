{ inputs, pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ../common
    ../../modules/nixos/desktop/umbriel.nix
    ../../modules/nixos/desktop/noctalia-greeter.nix
    ../../modules/nixos/hardware/bluetooth.nix
    ../../modules/nixos/hardware/power.nix
    ../../modules/nixos/services/printing.nix
    inputs.home-manager.nixosModules.home-manager
  ];

  # Hostname and networking
  networking = {
    hostName = "t480";
    wireless.enable = true;
    networkmanager = {
      enable = true;
      plugins = with pkgs; [
        networkmanager-openvpn
      ];
    };
  };

  # Bootloader
  boot = {
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };
    kernelPackages = pkgs.linuxPackages_latest;
  };

  # Home Manager system integration
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    users.vx.imports = [
      ../../modules/home
      ../../modules/home/apps
      ../../modules/home/cli
      ../../modules/home/communication
      ../../modules/home/desktop
      ../../modules/home/media
      ../../modules/home/productivity
      ../../modules/home/secrets/sops.nix
    ];
    startAsUserService = true;
    overwriteBackup = true;
    backupFileExtension = "hm-backup";
    extraSpecialArgs = {
      inherit inputs;
    };
  };

  system.stateVersion = "25.11";
}
