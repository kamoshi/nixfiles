{ pkgs, ... }:
{
  my.dns.records = ''
    git IN CNAME m920x.internal.
  '';

  users.groups."git" = {};

  users.users."git" = {
    isSystemUser = true;
    group = "git";
    home = "/var/lib/forgejo";
    createHome = false;
    useDefaultShell = true;
  };

  services.forgejo = {
    package = pkgs.forgejo;
    enable = true;
    user = "git";
    group = "git";

    lfs.enable = false;

    settings = {
      server = {
        PROTOCOL = "http+unix";
        HTTP_ADDR = "/run/forgejo/forgejo.sock";
        UNIX_SOCKET_PERMISSION = "0660";

        DOMAIN = "git.kamoshi.org";
        ROOT_URL = "https://git.kamoshi.org/";
        LANDING_PAGE = "explore";
      };
      service = {
        DISABLE_REGISTRATION = true;
      };
      actions = {
        ENABLED = true;
      };
    };
  };

  systemd.services = {
    # Allow caddy to communicate with forgejo socket
    caddy.serviceConfig = {
      SupplementaryGroups = [ "git" ];
    };
  };

  services.caddy = {
    enable = true;

    virtualHosts."git.internal".extraConfig = ''
      bind [fd00::1] [fd01::2]
      tls internal
      reverse_proxy unix//run/forgejo/forgejo.sock
    '';
  };
}
