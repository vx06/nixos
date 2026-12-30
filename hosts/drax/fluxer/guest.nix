# The VM itself: read-only store, everything else in RAM except /var/lib/fluxer.
# No SSH, no Nix, no root login. Rebuilding drax replaces it.
{
  lib,
  modulesPath,
  ...
}:
let
  uid = 1000;
  home = "/var/lib/fluxer";
in
{
  imports = [ "${modulesPath}/profiles/minimal.nix" ];

  microvm = {
    hypervisor = "cloud-hypervisor";
    vcpu = 2;
    mem = 3584; # leaves room for the hypervisor below the 4G limit on the host
    balloon = true; # hands unused memory back to drax
    registerClosure = false;
    # ttyS0 goes to the host's journal, hvc0 to a socket only root on drax can open
    cloud-hypervisor.extraArgs = [
      "--console"
      "socket=console.sock"
    ];
    volumes = [
      {
        image = "data.img";
        label = "fluxer-data";
        mountPoint = home;
        size = 20480; # sparse, grows with use
        direct = true; # the guest caches already, don't cache again on drax
      }
    ];
  };

  fileSystems.${home}.options = [
    "nodev"
    "nosuid"
    "noatime"
  ];

  virtualisation.oci-containers = {
    backend = "podman";
    containers.fluxer = {
      # Upgrade: change tag and digest, then rebuild. Verify the digest first:
      # https://docs.fluxer.com/operator/security/#releases
      image = "ghcr.io/fluxerapp/fluxer:2026.1223.200053@sha256:5f88ad8652001f2568f2d43e25e7a209803f01e5ce67602277dbf4d70ea9ab3d";
      podman.user = "fluxer";
      volumes = [ "fluxer-data:/var/lib/fluxer" ];
      extraOptions = [
        "--read-only"
        "--tmpfs=/run/fluxer:mode=1777"
        "--cap-drop=all"
        "--security-opt=no-new-privileges"
        "--sysctl=net.ipv4.ip_unprivileged_port_start=0"
        "--stop-timeout=130"
        "--no-healthcheck" # fluxerd restarts its own parts
      ];
    };
  };

  # Without this, losing power soon after a pull leaves a corrupt image behind
  virtualisation.containers.storage.settings.storage.options.overlay.sync = "filesystem";

  systemd.tmpfiles.rules = [
    "d ${home} 0700 fluxer fluxer"
    "d ${home}/.config 0700 fluxer fluxer"
  ];

  systemd.services.podman-fluxer = {
    # Stop the container before the user session it lives in
    after = [ "user@${toString uid}.service" ];
    # Old releases would fill the volume
    postStart = "podman image prune --all --force || true";
    # Keep trying when the image can't be pulled yet
    unitConfig.StartLimitIntervalSec = 0;
    serviceConfig = {
      Restart = lib.mkForce "always";
      RestartSec = 10;
      TimeoutStopSec = lib.mkForce 150;
    };
  };

  users = {
    mutableUsers = false;
    allowNoPasswordLogin = true;
    groups.fluxer.gid = uid;
    users.fluxer = {
      isNormalUser = true;
      inherit uid home;
      group = "fluxer";
      linger = true;
      subUidRanges = [
        {
          startUid = 100000;
          count = 65536;
        }
      ];
      subGidRanges = [
        {
          startGid = 100000;
          count = 65536;
        }
      ];
    };
  };

  services = {
    getty.autologinUser = "fluxer";
    journald.settings.Journal = {
      Storage = "volatile";
      RuntimeMaxUse = "16M";
      ForwardToConsole = true;
      TTYPath = "/dev/ttyS0";
    };
    # Not needed for one static network and local users
    resolved.enable = false;
    nscd.enable = false;
  };
  system.nssModules = lib.mkForce [ ];

  systemd = {
    # hvc0 is the only login
    targets.getty.wants = lib.mkForce [ "serial-getty@hvc0.service" ];
    services."serial-getty@ttyS0".enable = false;
    oomd.enable = false;
    # Nothing uses the Podman API
    sockets.podman.enable = false;
    user.sockets.podman.enable = false;
  };

  networking = {
    useNetworkd = false;
    useDHCP = false;
    usePredictableInterfaceNames = false;
    enableIPv6 = false;
    nftables.enable = true;
  };

  nix.enable = false;
  security = {
    sudo.enable = false;
    lockKernelModules = true;
    protectKernelImage = true;
  };

  boot = {
    # Loaded up front, because modules are locked after boot
    kernelModules = [
      "overlay"
      "tun"
    ];
    kernel.sysctl = {
      "kernel.dmesg_restrict" = 1;
      "kernel.io_uring_disabled" = 2;
      "kernel.kptr_restrict" = 2;
      "kernel.unprivileged_bpf_disabled" = 1;
      "kernel.yama.ptrace_scope" = 2;
      "net.core.bpf_jit_harden" = 2;
      "net.ipv4.ip_unprivileged_port_start" = 80; # rootless Podman publishes 80 and 443
    };
  };

  system.stateVersion = "26.05";
}
