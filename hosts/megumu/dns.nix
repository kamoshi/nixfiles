{ config, lib, ... }:
let
  portNSD = 5354;
in {
  options.my.dns.records = lib.mkOption {
    type = lib.types.lines;
    default = "";
    description = "DNS records contributed by megumu service modules.";
  };

  config = {
    networking.firewall.interfaces.gensokyo = {
      allowedTCPPorts = [ 53 ];
      allowedUDPPorts = [ 53 ];
    };

    services.nsd = {
      enable = true;
      port = portNSD;

      interfaces = [
        "::1"
      ];

      zones."internal".data = ''
        $ORIGIN internal.
        $TTL 3600

        @ IN SOA megumu.internal. hostmaster.internal. (
          1       ; serial
          3600    ; refresh
          900     ; retry
          604800  ; expire
          3600    ; minimum
        )

        @       IN NS megumu.internal.
        megumu  IN AAAA fd01::1
        momiji  IN AAAA fd01::2

        ; redirect
        *.momiji IN AAAA fd01::2

        ${config.my.dns.records}
      '';
    };

    my.dns = {
      enable = true;
      net.interface = "fd01::1";
      net.access-control = "fd01::/64 allow";
      nsd.port = portNSD;
    };
  };
}
