{ config, mesh, ... }:
let
  meshSettings = mesh config;
in
{
  services.syncthing = {
    enable = true;
    user = "kamov";
    group = "users";
    dataDir = "/home/kamov/.local/share/syncthing";
    configDir = "/home/kamov/.config/syncthing";
    guiAddress = "/run/syncthing/gui.sock";
    openDefaultPorts = true;
    settings = meshSettings // {
      gui = (meshSettings.gui or { }) // {
        unixSocketPermissions = "0660";
      };
    };
  };

  # Caddy needs to access the Syncthing GUI socket. The socket is owned by
  # Syncthing's primary group, which is `users` for this instance.
  systemd.services.caddy.serviceConfig.SupplementaryGroups = [ "users" ];

  services.unbound.settings.server.local-data = [
    ''"syncthing.m920x.internal. 3600 IN CNAME m920x.internal."''
  ];

  services.caddy.virtualHosts."syncthing.m920x.internal".extraConfig = ''
    bind 10.1.0.1 [fd00::1] 10.0.0.5
    tls internal

    reverse_proxy unix//run/syncthing/gui.sock {
      header_up Host 127.0.0.1:8384
    }
  '';
}
