{ ... }:
{
  services.caddy.virtualHosts."*.megumu.internal".extraConfig = ''
    bind fd00::1
    tls internal

    reverse_proxy https://[fd01::1] {
      header_up Host {http.request.host}

      transport http {
        tls_server_name {http.request.host}
        tls_trust_pool file ${../../ca-root.crt}
      }
    }
  '';
}
