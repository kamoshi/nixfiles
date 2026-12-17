{ ... }:
{
  # Trust the CA that serves ca.internal and issues the internal certificates.
  environment.etc."caddy/ca-root.crt".source = ../../ca-root.crt;

  security.pki.certificateFiles = [ ../../ca-root.crt ];

  networking.firewall.interfaces.mesh.allowedTCPPorts = [
    80
    443
  ];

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
}
