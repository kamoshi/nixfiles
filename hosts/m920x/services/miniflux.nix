{ config, ... }:
{
  my.dns.records = ''
    rss IN CNAME m920x.internal.
  '';

  sops.secrets = {
    miniflux = {
      owner = "root";
      group = "root";
      mode = "0640";
      restartUnits = [ "miniflux.service" ];
    };
  };

  services.miniflux = {
    enable = true;
    adminCredentialsFile = config.sops.secrets."miniflux".path;

    config = {
      LISTEN_ADDR = "/run/miniflux/server.sock";
      BASE_URL = "https://rss.kamoshi.org";
    };
  };

  systemd.services = {
    # Allow caddy to communicate with miniflux socket
    caddy.serviceConfig = {
      SupplementaryGroups = [ "miniflux" ];
    };
  };

  services.caddy = {
    enable = true;

    virtualHosts."rss.internal".extraConfig = ''
      bind [fd00::1] [fd01::2]
      tls internal
      reverse_proxy unix//run/miniflux/server.sock
    '';
  };
}
