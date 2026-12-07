{ config, mesh, ... }:
let
  meshSettings = mesh config;
in
{
  my.dns.records = ''
    syncthing.m920x IN CNAME m920x.internal.
  '';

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

  services.caddy.virtualHosts."syncthing.m920x.internal".extraConfig = ''
    bind [fd00::1] [fd01::2]
    tls internal

    reverse_proxy unix//run/syncthing/gui.sock {
      header_up Host [::1]:8384
    }
  '';
}
