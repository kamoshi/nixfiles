{ config, ... }:
{
  sops.secrets.fukurou.mode = "0400";

  services.fukurou = {
    enable = true;
    envFile = config.sops.secrets.fukurou.path;
  };
}
