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
        cache.m920x.internal \
        ${pathKey} \
        ${pathKeyPub}
      chmod 640 ${pathKey}
    fi
  '';

  my.dns.records = ''
    cache.m920x IN CNAME m920x.internal.
  '';

  services.caddy = {
    virtualHosts."cache.m920x.internal".extraConfig = ''
      bind fd00::1 fd01::2
      tls internal
      reverse_proxy [::1]:5000
    '';
  };
}
