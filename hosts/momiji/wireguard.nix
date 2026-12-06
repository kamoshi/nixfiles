{ config, ... }:
{
  sops = {
    defaultSopsFile = ./sops.yaml;
    age.keyFile = "/var/lib/sops-nix/key.txt";

    secrets.wireguard = {
      mode = "0400";
      owner = "systemd-network";
      group = "systemd-network";
    };
  };

  # NetworkManager manages the physical links; systemd-networkd manages mesh.
  networking.networkmanager = {
    dns = "systemd-resolved";
    unmanaged = [
      "interface-name:mesh"
    ];
  };

  networking.useNetworkd = true;
  services.resolved.enable = true;

  systemd.network = {
    enable = true;
    wait-online.enable = false;

    netdevs."60-mesh" = {
      netdevConfig = {
        Name = "mesh";
        Kind = "wireguard";
      };

      wireguardConfig = {
        ListenPort = 51820;
        RouteTable = "main";
        PrivateKeyFile = config.sops.secrets.wireguard.path;
      };

      wireguardPeers = [
        {
          PublicKey = "y3aDNpKwVEq6+nXd7mmybZjuPIsOhhAMXxwb91w6mx0=";
          AllowedIPs = [
            "10.1.0.1/32"
            "fd00::1/128"
          ];
          Endpoint = "192.168.0.100:51820";
          PersistentKeepalive = 25;
        }
      ];
    };

    networks."60-mesh" = {
      matchConfig.Name = "mesh";
      linkConfig.RequiredForOnline = "no";
      domains = [ "~." ];

      address = [
        "10.1.0.4/32"
        "fd00::4/128"
      ];

      dns = [
        "10.1.0.1"
        "fd00::1"
      ];
    };
  };

}
