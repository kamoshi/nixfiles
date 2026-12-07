{ config, ... }:
let
  paperlessRoot = "/data/paperless";
in
{
  my.dns.records = ''
    paperless IN CNAME m920x.internal.
  '';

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
    address = "::1";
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
    bind [fd00::1] [fd01::2]
    tls internal
    reverse_proxy [::1]:28981
  '';
}
