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

    services.unbound = {
      enable = true;
      enableRootTrustAnchor = true;

      settings = {
        server = {
          port = 53;

          do-ip4 = true;
          do-ip6 = true;

          interface = [
            "127.0.0.1"
            "::1"
            "fd01::1"
          ];

          access-control = [
            "127.0.0.0/8 allow"
            "::1 allow"
            "fd01::/64 allow"
          ];

          module-config = ''"respip validator iterator"'';

          # NSD serves this private zone without DNSSEC signatures.
          domain-insecure = [ "internal." ];

          # The internal stub is served by NSD on localhost.
          do-not-query-localhost = false;

          # Hide identity and version for security
          hide-identity = true;
          hide-version = true;

          # Hardening options
          harden-glue = true;
          harden-dnssec-stripped = true;
          harden-below-nxdomain = true;
          qname-minimisation = true;

          # Performance and cache options
          prefetch = true;
          prefetch-key = true;
          serve-expired = true;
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
