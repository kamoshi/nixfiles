{ lib, ... }:

{
  networking.firewall.interfaces = lib.genAttrs
    [ "mesh" "gensokyo" ]
    (_: {
      allowedTCPPorts = [ 80 443 ];
      allowedUDPPorts = [ 443 ];
    });

  my.dns.records = ''
    ca IN CNAME m920x.internal.
  '';

  services.caddy = {
    enable = true;

    virtualHosts."ca.internal".extraConfig = ''
      tls internal
      bind 10.0.0.5 10.1.0.1 [fd00::1]

      @megumu remote_ip 10.0.0.1
      @momiji remote_ip 10.1.0.4 fd00::4

      acme_server @megumu {
        ca local
        challenges http-01

        allow {
          domains megumu.internal *.megumu.internal
        }
      }

      acme_server @momiji {
        ca local
        challenges http-01

        allow {
          domains momiji.internal *.momiji.internal
        }
      }
    '';
  };
}
