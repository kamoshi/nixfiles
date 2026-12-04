{ config, ... }:
let
  paperlessRoot = "/data/paperless";
in
{
  services.unbound.settings.server.local-data = [
    ''"paperless.internal. 3600 IN CNAME m920x.internal."''
  ];

  sops.secrets."paperless/password" = {
    owner = "paperless";
    group = "paperless";
    mode = "0400";
    restartUnits = [
      "paperless-web.service"
      "paperless-consumer.service"
      "paperless-task-queue.service"
      "paperless-scheduler.service"
    ];
  };

  services.paperless = {
    enable = true;
    address = "127.0.0.1";
    port = 28981;
    domain = "paperless.internal";

    database.createLocally = true;
    passwordFile = config.sops.secrets."paperless/password".path;

    dataDir = "${paperlessRoot}/data";
    mediaDir = "${paperlessRoot}/media";
    consumptionDir = "${paperlessRoot}/consume";

    settings = {
      PAPERLESS_URL = "https://paperless.internal";
      PAPERLESS_CONSUMER_RECURSIVE = true;
      PAPERLESS_OCR_LANGUAGE = "pol+eng";
      PAPERLESS_OCR_USER_ARGS = {
        optimize = 1;
        pdfa_image_compression = "lossless";
      };
    };
  };

  systemd.tmpfiles.rules = [
    "d ${paperlessRoot}/consume 2770 paperless paperless -"
    "z ${paperlessRoot}/consume 2770 paperless paperless -"
  ];

  systemd.services.syncthing.serviceConfig.SupplementaryGroups = [ "paperless" ];

  systemd.services = {
    paperless-web = {
      requires = [ "data.mount" ];
      after = [ "data.mount" ];
    };
    paperless-consumer = {
      requires = [ "data.mount" ];
      after = [ "data.mount" ];
    };
    paperless-task-queue = {
      requires = [ "data.mount" ];
      after = [ "data.mount" ];
    };
    paperless-scheduler = {
      requires = [ "data.mount" ];
      after = [ "data.mount" ];
    };
  };

  services.caddy.virtualHosts."paperless.internal".extraConfig = ''
    bind 10.1.0.1 [fd00::1] 10.0.0.5
    tls internal
    reverse_proxy 127.0.0.1:28981
  '';
}
