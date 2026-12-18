{ config, lib, ... }:
let
  portNSD = 5354;

  mkFilter = name: {
    inherit name;
    url = "https://raw.githubusercontent.com/hagezi/dns-blocklists/main/rpz/${name}.txt";
    zonefile = "${config.services.unbound.stateDir}/${name}.rpz";
    rpz-log = true;
    rpz-log-name = name;
  };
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

    services.unbound = {
      enable = true;

      settings = {
        server = {
          port = 53;
          do-ip4 = true;
          do-ip6 = true;

          interface = [
            "127.0.0.1"
            "::1"
            "fd00::1"
          ];

          # "respip" is required for RPZ to function
          module-config = ''"respip validator iterator"'';

          # Allow DNS requests from the mesh network
          access-control = [
            # mesh
            "fd00::/64 allow"
            # localhost
            "127.0.0.0/8 allow"
            "::1 allow"
          ];

          # DNSSEC validation
          qname-minimisation = true;

          # NSD serves this private zone without DNSSEC signatures.
          domain-insecure = [ "internal." ];

          # The internal stub is served by NSD on localhost.
          do-not-query-localhost = false;
        };

        stub-zone = [
          {
            name = "internal.";
            stub-addr = [
              "::1@${toString portNSD}"
            ];
          }
        ];

        rpz = [
          (mkFilter "pro")
          (mkFilter "tif")
          (mkFilter "nsfw")

          {
            name = "filter";
            zonefile = "${../../modules/dns/filter.rpz}";
            rpz-log = true;
            rpz-log-name = "filter";
          }
        ];
      };
    };
  };
}
