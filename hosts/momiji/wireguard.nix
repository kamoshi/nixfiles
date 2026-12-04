{
  config,
  pkgs,
  vpn,
  ...
}:
{
  sops = {
    defaultSopsFile = ./sops.yaml;
    age.keyFile = "/var/lib/sops-nix/key.txt";

    secrets.wireguard = {
      mode = "0400";
    };
  };

  # NetworkManager manages the physical links; NixOS manages this interface.
  networking.networkmanager = {
    dns = "systemd-resolved";
    unmanaged = [
      "interface-name:mesh"
    ];
  };

  services.resolved.enable = true;

  networking.wireguard = {
    enable = true;

    interfaces.mesh = {
      ips = [
        "10.1.0.4/32"
        "fd00::4/128"
      ];

      listenPort = 51820;

      privateKeyFile = config.sops.secrets.wireguard.path;

      postSetup = ''
        ${pkgs.systemd}/bin/resolvectl dns mesh 10.1.0.1 fd00::1
        ${pkgs.systemd}/bin/resolvectl domain mesh '~.'
      '';

      postShutdown = ''
        ${pkgs.systemd}/bin/resolvectl revert mesh
      '';

      peers = [
        {
          publicKey = "y3aDNpKwVEq6+nXd7mmybZjuPIsOhhAMXxwb91w6mx0=";
          allowedIPs = [
            "10.1.0.1/32"
            "fd00::1/128"
          ];
          endpoint = "192.168.0.100:51820";
          persistentKeepalive = 25;
        }
      ];
    };
  };
}
