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
    smartmon.enable = true;
    openFirewall = false;

    environment = {
      HUB_URL = "https://beszel.internal";
      CA_CERT_FILE = "/etc/ssl/certs/ca-bundle.crt";
      DATA_DIR = "/var/lib/beszel-agent";
      KEY = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPe89IMFkuOa2wzM9nZnfh3o0kToPdxRSxXi8aQljPM1";
      TOKEN_FILE = config.sops.secrets."beszel/megumu/token".path;
    };
  };

  systemd.services.beszel-agent.serviceConfig.StateDirectory = "beszel-agent";

  networking.firewall.interfaces.gensokyo.allowedTCPPorts = [ 45876 ];

  my.dns.records = ''
    beszel IN AAAA fd01::2
  '';
}
