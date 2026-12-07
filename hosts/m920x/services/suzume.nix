{ ... }:
let
  port = 5555;
in {
  my.dns.records = ''
    suzume IN CNAME m920x.internal.
  '';

  services.caddy = {
    enable = true;

    virtualHosts."suzume.internal".extraConfig = ''
      bind [fd00::1] [fd01::2]
      tls internal
      reverse_proxy 127.0.0.1:${toString port}
    '';
  };

  services.suzume = {
    enable = true;
    address = "127.0.0.1";
    port = port;
  };
}
