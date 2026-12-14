{ ... }:
let
  photos = "/data/photo";
in
{
  nixpkgs.overlays = [
    (final: prev: {
      pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
        (finalPython: prevPython: {
          pillow-jxl-plugin = prevPython.pillow-jxl-plugin.overridePythonAttrs {
            doCheck = false;
          };
        })
      ];
    })
  ];

  my.dns.records = ''
    photos IN CNAME m920x.internal.
  '';

  services.immich = {
    enable = true;
    host = "::1";
    port = 2283;
    openFirewall = false;
    accelerationDevices = [ "/dev/dri/renderD128" ];

    settings = {
      server.externalDomain = "https://photos.kamoshi.org";

      ffmpeg = {
        transcode = "disabled";
        accel = "vaapi";
        accelDecode = true;
      };

      machineLearning = {
        enabled = true;
        clip.enabled = true;
        duplicateDetection.enabled = false;
        facialRecognition.enabled = false;
        ocr.enabled = false;
      };
    };

    machine-learning = {
      enable = true;
    };
  };

  systemd.tmpfiles.rules = [
    "d ${photos} 2750 kamov immich -"
    "z ${photos} 2750 kamov immich -"
  ];

  systemd.services = {
    # This is an external library: Immich can index and read photos, but cannot
    # alter originals or write sidecars into the source directory.
    immich-server = {
      requires = [ "data.mount" ];
      after = [ "data.mount" ];

      serviceConfig = {
        BindReadOnlyPaths = [ photos ];
        ProtectSystem = "strict";
        ProtectProc = "invisible";
        RemoveIPC = true;
        LockPersonality = true;
        SystemCallArchitectures = "native";
      };
    };
  };

  services.caddy = {
    enable = true;

    virtualHosts."photos.internal".extraConfig = ''
      bind [fd00::1] [fd01::2]
      tls internal
      reverse_proxy [::1]:2283
    '';
  };
}
