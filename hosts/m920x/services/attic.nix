# Generate secret:
# nix run nixpkgs#openssl -- genrsa -traditional 4096 | base64 -w0
#
# Save in sops as
# ATTIC_SERVER_TOKEN_RS256_SECRET_BASE64=<new base64 value>
#
# Generate token:
# cd /tmp
# attic_token="$(atticd-atticadm make-token \
#   --sub kamov \
#   --validity '1 year' \
#   --push public \
#   --pull public)"
#
# Login:
# attic login m920x 'https://cache.internal/' "$attic_token"
# unset attic_token
#
# attic cache info m920x:public
# curl -i https://cache.internal/public/nix-cache-info
{ config, pkgs, ... }:
let
  bind = "::1";
  port = 7676;
in
{
  sops.secrets = {
    attic = {
      owner = "root";
      group = "root";
      mode = "0640";
      restartUnits = [ "atticd.service" ];
    };
  };

  environment.systemPackages = with pkgs; [
    attic-client
  ];

  services.atticd = {
    enable = true;
    environmentFile = config.sops.secrets."attic".path;

    settings = {
      listen = "[${bind}]:${toString port}";
      api-endpoint = "https://cache.internal/";

      storage = {
        type = "local";
        path = "/var/lib/atticd/storage";
      };
    };
  };

  my.dns.records = ''
    cache IN CNAME m920x.internal.
  '';

  services.caddy.virtualHosts."cache.internal".extraConfig = ''
    tls internal
    bind [fd00::1] [fd01::2]
    reverse_proxy [${bind}]:${toString port}
  '';
}
