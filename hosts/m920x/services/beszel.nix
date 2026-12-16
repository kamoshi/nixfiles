{ config, lib, ... }:

{
  sops.secrets."beszel/m920x/token" = {
    owner = "beszel-agent";
    group = "beszel-agent";
    mode = "0400";
    restartUnits = [ "beszel-agent.service" ];
  };

  services.beszel = {
    hub = {
      enable = true;
      host = "[::1]";
      port = 8090;
      environment.APP_URL = "https://beszel.internal";
    };

    agent = {
      enable = true;
      smartmon.enable = true;
      openFirewall = false;

      environment = {
        HUB_URL = "https://beszel.internal";
        CA_CERT_FILE = "/etc/ssl/certs/ca-bundle.crt";
        DATA_DIR = "/var/lib/beszel-agent";
        KEY = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPe89IMFkuOa2wzM9nZnfh3o0kToPdxRSxXi8aQljPM1";
        TOKEN_FILE = config.sops.secrets."beszel/m920x/token".path;
      };
    };
  };

  systemd.services.beszel-agent.serviceConfig.StateDirectory = "beszel-agent";

  networking.firewall.interfaces = lib.genAttrs [ "mesh" "gensokyo" ] (_: {
    allowedTCPPorts = [ 45876 ];
  });

  my.dns.records = ''
    beszel IN CNAME m920x.internal.
  '';

  services.caddy.virtualHosts."beszel.internal".extraConfig = ''
    bind fd00::1 fd01::2
    tls internal
    reverse_proxy [::1]:8090
  '';
}
