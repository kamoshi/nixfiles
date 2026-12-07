{ config, ... }:
{
  sops.secrets.fukurou.mode = "0400";

  services.fukurou = {
    enable = true;

    host = "::1";
    port = 4321;

    hostInternal = "::1";
    portInternal = 4322;

    envFile = config.sops.secrets.fukurou.path;
  };

  services.caddy = {
    virtualHosts."fukurou.internal".extraConfig = ''
      bind [fd00::1] [fd01::2]
      tls internal
      reverse_proxy [::1]:4321
    '';
  };
}
