{ config, rolling, ... }:
let
  data = "/data/kavita";
  package = rolling.kavita;
in
{
  sops.secrets."kavita/token" = {
    owner = "kavita";
    mode = "0400";
    restartUnits = [ "kavita.service" ];
  };

  services.kavita = {
    enable = true;
    credentials.token_key = config.sops.secrets."kavita/token".path;
    inherit package;

    settings = {
      Port = 5555;
      IpAddresses = "::1";
    };
  };

  systemd.tmpfiles.rules = [
    "d ${data} 2770 kavita users -"
    "z ${data} 2770 kavita users -"
    "d ${data}/books 2770 kavita users -"
    "z ${data}/books 2770 kavita users -"
  ];

  my.dns.records = ''
    books IN CNAME m920x.internal.
  '';

  services.caddy.virtualHosts."books.internal".extraConfig = ''
    bind fd00::1 fd01::2
    tls internal
    reverse_proxy [::1]:5555
  '';
}
