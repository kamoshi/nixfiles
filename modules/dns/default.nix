{ config, lib, ... }:
let
  cfg = config.my.dns;

  mkFilter = name: {
    inherit name;
    url = "https://raw.githubusercontent.com/hagezi/dns-blocklists/main/rpz/${name}.txt";
    zonefile = "${config.services.unbound.stateDir}/${name}.rpz";
    rpz-log = true;
    rpz-log-name = name;
  };
in
{
  options.my.dns = {
    enable = lib.mkEnableOption "Unbound resolver with RPZ filtering";

    host = lib.mkOption {
      type = lib.types.str;
      default = config.networking.hostName;
      description = "Name of this nameserver inside the internal zone (without the zone suffix).";
    };

    records = lib.mkOption {
      type = lib.types.lines;
      default = "";
      example = "grafana IN AAAA fd00::30";
      description = "Resource records appended to the internal zone, in zone-file syntax. Multiple modules can each contribute lines.";
    };

    nsd.port = lib.mkOption {
      type = lib.types.port;
      default = 5300;
      description = ''
        Port on localhost where NSD serves the internal zone.
        Unbound forwards queries for the internal stub zone to this port,
        so it must not collide with Unbound's own port (53).
      '';
    };

    net = {
      interface = lib.mkOption {
        type = lib.types.str;
        default = "fd00::1";
        description = "Address Unbound listens on, in addition to loopback.";
      };

      access-control = lib.mkOption {
        type = lib.types.str;
        default = "fd00::/64 allow";
        description = "Networks allowed to query Unbound.";
      };
    };
  };

  config = lib.mkIf cfg.enable {

    services.nsd = {
      enable = true;
      port = cfg.nsd.port;

      interfaces = [
        "::1"
      ];

      zones."internal".data = ''
        $ORIGIN internal.
        $TTL 3600

        @ IN SOA ${cfg.host}.internal. hostmaster.internal. (
          1       ; serial
          3600    ; refresh
          900     ; retry
          604800  ; expire
          3600    ; minimum
        )

        @           IN NS   ${cfg.host}.internal.
        ${cfg.host} IN AAAA ${cfg.net.interface}
        ${cfg.records}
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
            cfg.net.interface
          ];

          access-control = [
            "127.0.0.0/8 allow"
            "::1 allow"
            cfg.net.access-control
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
              "::1@${toString cfg.nsd.port}"
            ];
          }
        ];

        rpz = [
          (mkFilter "pro")
          (mkFilter "tif")
          (mkFilter "nsfw")

          {
            name = "filter";
            zonefile = "${./filter.rpz}";
            rpz-log = true;
            rpz-log-name = "filter";
          }
        ];
      };
    };
  };
}
