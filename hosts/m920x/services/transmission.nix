{ ... }:
let
  dir = "/data/downloads";
  port = 9091;
in
{
  my.dns.records = ''
    torrents IN CNAME m920x.internal.
  '';

  services.transmission = {
    enable = true;
    openFirewall = false;
    settings = {
      download-dir = dir;
      rpc-bind-address = "::1";
      rpc-port = port;
      rpc-whitelist = "::1";
      rpc-whitelist-enabled = true;
      rpc-host-whitelist = "torrents.internal";
      rpc-host-whitelist-enabled = true;
      upload-limit = 100;
      upload-limit-enabled = true;
    };
  };

  systemd.tmpfiles.rules = [
    "d ${dir} 2770 transmission transmission -"
    "z ${dir} 2770 transmission transmission -"
  ];

  systemd.services.transmission = {
    requires = [ "data.mount" ];
    after = [ "data.mount" ];
  };

  services.caddy.virtualHosts."torrents.internal".extraConfig = ''
    bind fd00::1 fd01::2
    tls internal
    reverse_proxy [::1]:${toString port}
  '';
}
