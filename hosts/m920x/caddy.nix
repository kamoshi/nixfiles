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
    enableReload = false;

    globalConfig = ''
      admin off
    '';

    virtualHosts."ca.internal".extraConfig = ''
      tls internal
      bind [fd00::1] 10.0.0.5

      @megumu remote_ip 10.0.0.1
      @momiji remote_ip fd00::4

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
