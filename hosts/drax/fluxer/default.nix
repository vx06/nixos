# Fluxer (self-hosted chat) in an isolated MicroVM, reachable from the home network only.
#
#   URL:     https://192.168.178.56 (certificate from Fluxer's own CA)
#   Logs:    journalctl -u microvm@fluxer
#   Console: sudo nix run nixpkgs#socat -- -,rawer,escape=0x1d unix:/var/lib/microvms/fluxer/console.sock
#            (Ctrl+] leaves), then for the first admin: podman exec fluxer fluxerd setup-token
#   Data:    /var/lib/microvms/fluxer/data.img
{ inputs, lib, ... }:
let
  # The router has to keep giving drax this address: it is also Fluxer's domain.
  lan = {
    interface = "enp37s0";
    address = "192.168.178.56";
  };

  tap = "vm-fluxer";
  gateway = "10.99.0.1";
  guest = "10.99.0.2";
  prefixLength = 30;

  ports = {
    tcp = [
      80
      443
      7881 # voice
    ];
    udp = [
      443 # HTTP/3
      7882 # voice
    ];
  };
  forEachPort = f: lib.concatLists (lib.mapAttrsToList (proto: map (f proto)) ports);
in
{
  imports = [ inputs.microvm.nixosModules.host ];

  microvm = {
    host.installCommand = false;
    vms.fluxer.config = {
      imports = [ ./guest.nix ];

      microvm.interfaces = [
        {
          type = "tap";
          id = tap;
          mac = "02:00:00:00:00:01";
        }
      ];

      networking = {
        interfaces.eth0.ipv4.addresses = [
          {
            address = guest;
            inherit prefixLength;
          }
        ];
        defaultGateway = {
          address = gateway;
          interface = "eth0";
        };
        # Public resolver, since the router is off limits for the VM
        nameservers = [
          "9.9.9.9"
          "149.112.112.112"
        ];
        firewall = {
          allowedTCPPorts = ports.tcp;
          allowedUDPPorts = ports.udp;
        };
      };

      virtualisation.oci-containers.containers.fluxer = {
        environment.FLUXER_DOMAIN = lan.address;
        ports = forEachPort (proto: port: "${toString port}:${toString port}/${proto}");
      };
    };
  };

  # Things the microvm host module turns on that a single VM on a tap doesn't need
  hardware.ksm.enable = false;
  security.wrappers.qemu-bridge-helper.enable = false;

  # Cloud Hypervisor already runs unprivileged and with seccomp, this confines the rest
  systemd.services."microvm@fluxer".serviceConfig = {
    MemoryMax = "4G"; # hard limit for guest RAM plus hypervisor
    TimeoutStopSec = 180; # PostgreSQL gets up to 130s to shut down
    UMask = "0077";
    CapabilityBoundingSet = "";
    NoNewPrivileges = true;
    ProtectSystem = "strict";
    ReadWritePaths = [ "/var/lib/microvms/fluxer" ];
    ProtectHome = true;
    PrivateTmp = true;
    DevicePolicy = "closed";
    DeviceAllow = [
      "/dev/kvm rw"
      "/dev/net/tun rw"
    ];
    ProtectClock = true;
    ProtectControlGroups = true;
    ProtectHostname = true;
    ProtectKernelLogs = true;
    ProtectKernelModules = true;
    ProtectKernelTunables = true;
    ProtectProc = "invisible";
    RestrictAddressFamilies = [
      "AF_UNIX"
      "AF_INET"
    ];
    RestrictNamespaces = true;
    RestrictRealtime = true;
    RestrictSUIDSGID = true;
    LockPersonality = true;
    SystemCallArchitectures = "native";
  };

  networking = {
    interfaces.${tap}.ipv4.addresses = [
      {
        address = gateway;
        inherit prefixLength;
      }
    ];
    networkmanager.unmanaged = [ "interface-name:${tap}" ];

    nat = {
      enable = true;
      externalInterface = lan.interface;
      internalInterfaces = [ tap ];
      forwardPorts = forEachPort (
        proto: port: {
          inherit proto;
          sourcePort = port;
          destination = "${guest}:${toString port}";
          loopbackIPs = [ lan.address ]; # so drax itself can open it too
        }
      );
    };

    firewall.filterForward = true;
    nftables = {
      enable = true;
      # Runs before the regular firewall, which would let the VM reach drax's open ports
      tables.fluxer-isolation = {
        family = "inet";
        content = ''
          chain input {
            type filter hook input priority filter - 1; policy accept;
            iifname "${tap}" ct state != { established, related } drop
          }

          chain forward {
            type filter hook forward priority filter - 1; policy accept;
            iifname "${tap}" ct state { established, related } accept
            iifname "${tap}" ip daddr {
              0.0.0.0/8, 10.0.0.0/8, 100.64.0.0/10, 169.254.0.0/16,
              172.16.0.0/12, 192.168.0.0/16, 224.0.0.0/3
            } drop
          }
        '';
      };
    };
  };
}
