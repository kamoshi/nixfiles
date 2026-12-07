{ config, ... }:
{
  sops.secrets.fukurou.mode = "0400";

  services.fukurou = {
    enable = true;
    port = 4321;
    portInternal = 4322;
    envFile = config.sops.secrets.fukurou.path;
  };

  services.caddy = {
    virtualHosts."fukurou.internal".extraConfig = ''
      bind [fd00::1] 10.0.0.5
      tls internal
      reverse_proxy 127.0.0.1:4321
    '';
  };
}
