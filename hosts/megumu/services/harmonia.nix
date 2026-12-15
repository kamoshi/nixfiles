{ pkgs, ... }:
let
  dir = "/var/lib/harmonia";
  pathKey = "/var/lib/harmonia/cache-key.pem";
  pathKeyPub = "/var/lib/harmonia/cache-pubkey.pem";
in
{
  services.harmonia = {
    cache = {
      enable = true;
      signKeyPaths = [ pathKey ];

      settings = {
        bind = "[::1]:5000";
        priority = 10;
      };
    };
  };

  system.activationScripts.harmonia-cache-key = ''
    mkdir -p ${dir}
    if [ ! -f ${pathKey} ]; then
      ${pkgs.nix}/bin/nix-store \
        --generate-binary-cache-key \
        cache.megumu.internal \
        ${pathKey} \
        ${pathKeyPub}
      chmod 640 ${pathKey}
    fi
  '';

  my.dns.records = ''
    cache.megumu IN CNAME megumu.internal.
  '';

  services.caddy = {
    virtualHosts."cache.megumu.internal".extraConfig = ''
      import tls_internal_ca

      bind fd01::1
      reverse_proxy [::1]:5000
    '';
  };
}
