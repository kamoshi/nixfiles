{ ... }:
{
  my.dns.records = ''
    media IN CNAME m920x.internal.
  '';

  users.users.jellyfin.extraGroups = [ "render" "video" ];

  services.jellyfin = {
    enable = true;
    openFirewall = false;

    dataDir = "/data/jellyfin";
    configDir = "/data/jellyfin/config";
    cacheDir = "/data/jellyfin/cache";
    logDir = "/data/jellyfin/log";

    hardwareAcceleration = {
      enable = true;
      type = "vaapi";
      device = "/dev/dri/renderD128";
    };
  };

  services.caddy = {
    enable = true;

    virtualHosts."media.internal".extraConfig = ''
      bind [fd00::1] [fd01::2]
      tls internal
      reverse_proxy 127.0.0.1:8096
    '';
  };
}
