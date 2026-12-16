{ config, ... }:

{
  sops.secrets."wireguard" = {
    mode = "0640";
    owner = "root";
    group = "systemd-network";
    restartUnits = [ "systemd-networkd.service" ];
  };

  boot.kernel.sysctl."net.ipv6.conf.all.forwarding" = 1;

  networking = {
    hostName = "megumu";
    nftables.enable = true;

    firewall = {
      allowedUDPPorts = [ 42069 ];
    };

    nat = {
      enable = true;
      externalInterface = "enp1s0";
      internalInterfaces = [ "gensokyo" ];
    };

    useNetworkd = true;
    useDHCP = false;
    dhcpcd.enable = false;
  };

  services = {
    resolved.enable = true;
    caddy.enable = true;
  };

  systemd.network = {
    enable = true;

    wait-online.anyInterface = true;

    networks = {
      "20-wan" = {
        matchConfig.Name = "enp1s0";

        networkConfig = {
          DHCP = "ipv4";
          IPv6AcceptRA = false;
        };

        address = [
          "2a01:4f8:1c1b:dce8::1/64"
        ];

        routes = [
          {
            Gateway = "fe80::1";
          }
        ];

        linkConfig.RequiredForOnline = "routable";
      };

      "50-gensokyo" = {
        matchConfig.Name = "gensokyo";

        address = [
          "fd01::1/64"
        ];

        networkConfig = {
          ConfigureWithoutCarrier = true;
          IPv6Forwarding = true;
        };

        linkConfig.RequiredForOnline = "no";
      };
    };

    netdevs."50-gensokyo" = {
      netdevConfig = {
        Name = "gensokyo";
        Kind = "wireguard";
      };

      wireguardConfig = {
        ListenPort = 42069;
        RouteTable = "main";
        PrivateKeyFile = config.sops.secrets."wireguard".path;
      };

      wireguardPeers = [
        {
          PublicKey = "WZj6OKH/a0WPfj6npR1xBvNN0sX+mkBoQ88vM4MSxgs=";
          AllowedIPs = [ "fd01::2/128" ];
        }
        {
          PublicKey = "bJx1OJDnDCC7kEhiLtBUbrz11ZXMfpn/7mE+JFAL2WY=";
          AllowedIPs = [ "fd01::3/128" ];
        }
        {
          PublicKey = "32PZKaWNzCwpCZVhLOGal/Pupe/gDVLDeEfdjlsM7y0=";
          AllowedIPs = [ "fd01::4/128" ];
        }
        {
          PublicKey = "sJ5ri5XPMgsMsHTZVR9mzo02JRubA13Zoh6lKNMTqEE=";
          AllowedIPs = [ "fd01::5/128" ];
        }
      ];
    };
  };
}
