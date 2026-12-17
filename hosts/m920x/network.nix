{ config, vpn, ... }:
{
  boot.kernel.sysctl."net.ipv6.conf.all.forwarding" = 1;

  sops.secrets = {
    wifi = {
      owner = "root";
      group = "wpa_supplicant";
      mode = "0640";
      restartUnits = [ "wpa_supplicant.service" ];
    };
    wg-gensokyo = {
      owner = "root";
      group = "systemd-network";
      mode = "0640";
      restartUnits = [ "systemd-networkd.service" ];
    };
    wg-mesh = {
      owner = "root";
      group = "systemd-network";
      mode = "0640";
      restartUnits = [ "systemd-networkd.service" ];
    };
  };

  services = {
    resolved = {
      enable = true;
      settings.Resolve.LLMNR = "no";
    };
  };

  networking = {
    hostName = "m920x";

    useNetworkd = true;
    useDHCP = false;
    dhcpcd.enable = false;

    firewall.allowedUDPPorts = [
      # wireguard
      51820
    ];

    wireless = {
      enable = true;
      secretsFile = config.sops.secrets."wifi".path;

      networks = {
        "UPC4399823" = {
          pskRaw = "ext:home_psk";
        };
      };
    };
  };

  systemd.network = {
    enable = true;
    wait-online.anyInterface = true;

    netdevs = {
      "50-gensokyo" = {
        netdevConfig = {
          Name = "gensokyo";
          Kind = "wireguard";
        };
        wireguardConfig = {
          PrivateKeyFile = config.sops.secrets."wg-gensokyo".path;
          ListenPort = vpn.listenPort;
        };
        wireguardPeers = [
          {
            PublicKey = "DML57aZ4EKYT330ncFL5j6aj4wlWyArfKzwjuCF0jAs=";
            AllowedIPs = [ "fd01::/64" ];
            Endpoint = "94.130.182.219:42069";
            PersistentKeepalive = 25;
          }
        ];
      };

      "60-mesh" = {
        netdevConfig = {
          Name = "mesh";
          Kind = "wireguard";
        };
        wireguardConfig = {
          PrivateKeyFile = config.sops.secrets."wg-mesh".path;
          ListenPort = 51820;
        };
        wireguardPeers = [
          {
            PublicKey = "n/W27VjB9H9ob7lSDdg4S24FolEO2Z+EHdmcxpIrdS0=";
            AllowedIPs = [ "fd00::2/128" ];
          }
          {
            PublicKey = "xD5dmISm+sT18seGRR/i4O0dAQdveRY3Xje6PewK1lI=";
            AllowedIPs = [ "fd00::3/128" ];
          }
          {
            PublicKey = "bJx1OJDnDCC7kEhiLtBUbrz11ZXMfpn/7mE+JFAL2WY=";
            AllowedIPs = [ "fd00::4/128" ];
          }
        ];
      };
    };

    networks = {
      "20-lan" = {
        matchConfig.Name = "en* wl*";
        networkConfig.DHCP = "yes";
        linkConfig.RequiredForOnline = "routable";
      };
      "50-gensokyo" = {
        matchConfig.Name = "gensokyo";
        address = vpn.ips;
        linkConfig.RequiredForOnline = "no";
      };

      "60-mesh" = {
        matchConfig.Name = "mesh";
        linkConfig.RequiredForOnline = "no";
        networkConfig.IPv6Forwarding = true;
        domains = [ "~internal" ];
        address = [ "fd00::1/64" ];
        dns = [ "fd00::1" ];
      };
    };
  };
}
