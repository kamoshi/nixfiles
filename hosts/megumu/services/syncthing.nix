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

  # Caddy needs the Syncthing socket's primary group to proxy the GUI.
  systemd.services.caddy.serviceConfig.SupplementaryGroups = [ "users" ];

  systemd.services.syncthing = {
    environment.STNODEFAULTFOLDER = "true";
  };

  my.dns.records = ''
    syncthing.megumu IN AAAA fd01::1
  '';

  services.caddy.virtualHosts."syncthing.megumu.internal".extraConfig = ''
    import tls_internal_ca

    bind fd01::1
    reverse_proxy unix//run/syncthing/gui.sock {
      header_up Host [::1]:8384
    }
  '';
}
