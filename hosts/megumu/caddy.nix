{ ... }:
{
  security.pki.certificateFiles = [ ../../ca-root.crt ];

  networking.firewall.interfaces."gensokyo" = {
    allowedTCPPorts = [ 80 443 ];
  };

  services.caddy = {
    enable = true;

    globalConfig = ''
      acme_ca https://ca.internal/acme/local/directory
      acme_ca_root /etc/caddy/ca-root.crt
    '';

    extraConfig = ''
      (tls_internal_ca) {
        tls force_automate {
          issuer acme {
            dir https://ca.internal/acme/local/directory
            trusted_roots /etc/caddy/ca-root.crt
          }
        }
      }
    '';
  };

  services.blocky.settings.customDNS.mapping = {
    "ca.internal" = "10.0.0.5";
    "paperless.internal" = "10.0.0.5";
  };

  networking.hosts."10.0.0.5" = [ "paperless.internal" ];
}
