{ config, lib, ... }:

{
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
      interfaces = [
        "127.0.0.1"
        "::1"
      ];
      port = 5354;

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
        m920x   IN A    10.1.0.1
        m920x   IN AAAA fd00::1
        momiji  IN A    10.1.0.4
        momiji  IN AAAA fd00::4
        megumu  IN A    10.0.0.1

        ; Preserve the previous Unbound redirect behavior for other names
        ; beneath these host zones.
        *.momiji IN A 10.1.0.4
        *.momiji IN AAAA fd00::4
        *.megumu IN A 10.0.0.1

        ${config.my.dns.records}
      '';
    };

    services.unbound = {
      enable = true;

      settings = {
        server = {
          port = 53;
          interface = [
            "10.1.0.1"
            "fd00::1"
          ];

          # "respip" is required for RPZ to function
          module-config = ''"respip validator iterator"'';

          # Allow DNS requests from the mesh network
          access-control = [
            # mesh
            "10.1.0.0/24 allow"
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

        # NSD is authoritative-only, so use a stub zone for internal DNS.
        stub-zone = [
          {
            name = "internal.";
            stub-addr = [ "127.0.0.1@5354" ];
          }
        ];

        # Keep Unbound as the client-facing recursive resolver for public DNS.
        forward-zone = [
          {
            name = ".";
            forward-tls-upstream = true;

            forward-addr = [
              "9.9.9.9@853#dns.quad9.net"
              "149.112.112.112@853#dns.quad9.net"
            ];

            # Fallback to recursive resolution on SERVFAIL
            forward-first = true;
          }
        ];

        rpz = [
          {
            name = "tif.medium";
            url = "https://raw.githubusercontent.com/hagezi/dns-blocklists/main/rpz/tif.medium.txt";
            zonefile = "${config.services.unbound.stateDir}/tif.medium.rpz";
            rpz-log = true;
            rpz-log-name = "tif.medium";
          }
          {
            name = "nsfw";
            url = "https://raw.githubusercontent.com/hagezi/dns-blocklists/main/rpz/nsfw.txt";
            zonefile = "${config.services.unbound.stateDir}/nsfw.rpz";
            rpz-log = true;
            rpz-log-name = "nsfw";
          }
        ];
      };
    };
  };
}
