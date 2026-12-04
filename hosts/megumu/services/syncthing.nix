{ config, mesh, ... }:
let
  meshSettings = mesh config;
in
{
  services.syncthing = {
    enable = true;
    user = "kamov";
    group = "users";
    openDefaultPorts = true;
    configDir = "/home/kamov/.config/syncthing";
    guiAddress = "/run/syncthing/gui.sock";

    settings = meshSettings // {
      gui = (meshSettings.gui or { }) // {
        unixSocketPermissions = "0660";
      };
    };
  };

  systemd.services.syncthing = {
    environment.STNODEFAULTFOLDER = "true";
  };

  services.blocky.settings.customDNS.mapping."syncthing.megumu.internal" = "10.0.0.1";

  services.caddy.virtualHosts."syncthing.megumu.internal".extraConfig = ''
    import tls_internal_ca

    bind 10.0.0.1
    reverse_proxy unix//run/syncthing/gui.sock {
      header_up Host 127.0.0.1:8384
    }
  '';
}
