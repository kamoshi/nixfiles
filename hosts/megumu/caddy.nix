{ ... }:
{
  security.pki.certificateFiles = [ ../../ca-root.crt ];

  networking.firewall.interfaces."gensokyo" = {
    allowedTCPPorts = [ 80 443 ];
  };

  services.caddy = {
    enable = true;
    enableReload = false;

    globalConfig = ''
      admin off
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

  my.dns.records = ''
    ca        IN AAAA fd01::2
    paperless IN AAAA fd01::2
  '';

  networking.hosts."fd01::2" = [ "paperless.internal" ];
}
