{ config, lib, ... }:
let
  portNSD = 5354;
in {
  options = {
    my.dns.records = lib.mkOption {
      type = lib.types.lines;
      default = "";
      description = "DNS records contributed by m920x service modules.";
    };
  };

  config = {
    networking.firewall.interfaces.mesh = {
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

        @ IN SOA m920x.internal. hostmaster.internal. (
          1       ; serial
          3600    ; refresh
          900     ; retry
          604800  ; expire
          3600    ; minimum
        )

        @       IN NS m920x.internal.
        m920x   IN AAAA fd00::1
        momiji  IN AAAA fd00::4
        megumu  IN AAAA fd00::1

        ; Preserve the previous Unbound redirect behavior for other names
        ; beneath these host zones.
        *.momiji IN AAAA fd00::4
        *.megumu IN AAAA fd00::1

        ${config.my.dns.records}
      '';
    };

    my.dns = {
      enable = true;
      net.interface = "fd00::1";
      net.access-control = "fd00::/64 allow";
      nsd.port = portNSD;
    };
  };
}
