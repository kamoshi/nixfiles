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

  # Caddy needs access to Syncthing's GUI socket.
  systemd.services.caddy.serviceConfig.SupplementaryGroups = [ "users" ];

  services.caddy.virtualHosts."syncthing.momiji.internal".extraConfig = ''
    import tls_internal_ca

    bind 10.1.0.4 [fd00::4]
    reverse_proxy unix//run/syncthing/gui.sock {
      header_up Host 127.0.0.1:8384
    }
  '';
}
