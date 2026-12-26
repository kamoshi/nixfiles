{ config, ... }:

{
  sops.secrets."beszel/megumu/token" = {
    owner = "beszel-agent";
    group = "beszel-agent";
    mode = "0400";
    restartUnits = [ "beszel-agent.service" ];
  };

  services.beszel.agent = {
    enable = true;
    openFirewall = false;

    # unnecessary on QEMU
    smartmon.enable = false;

    environment = {
      HUB_URL = "https://beszel.internal";
      CA_CERT_FILE = "/etc/ssl/certs/ca-bundle.crt";
      DATA_DIR = "/var/lib/beszel-agent";
      KEY = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPe89IMFkuOa2wzM9nZnfh3o0kToPdxRSxXi8aQljPM1";
      TOKEN_FILE = config.sops.secrets."beszel/megumu/token".path;
    };
  };

  systemd.services.beszel-agent.serviceConfig = {
    StateDirectory = "beszel-agent";

    IPAddressDeny = "any";
    IPAddressAllow = [ "fd01::2/128" ];

    NoNewPrivileges = true;
    CapabilityBoundingSet = "";
    AmbientCapabilities = "";

    ProtectProc = "invisible";
    ProcSubset = "pid";

    ProtectHome = true;
    PrivateTmp = true;
    PrivateDevices = true;
    PrivateUsers = true;

    RestrictAddressFamilies = [
      "AF_UNIX"
      "AF_INET"
      "AF_INET6"
    ];
  };

  networking.firewall.extraInputRules = ''
    iifname "gensokyo" ip6 saddr fd01::2 tcp dport 45876 accept
  '';
}
