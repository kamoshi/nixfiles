{ ... }:
let
  port = 8923;
in
{
  networking.hosts."fd01::2" = [ "git.internal" ];

  my.dns.records = ''
    git IN AAAA fd01::2
  '';

  services.anubis.instances = {
    forgejo = {
      enable = true;
      settings = {
        DIFFICULTY = 6;
        TARGET = "https://git.internal";
        BIND = "[::1]:${toString port}";
        BIND_NETWORK = "tcp";
        SERVE_ROBOTS_TXT = true;
      };
    };
  };

  services.nginx.virtualHosts."git.kamoshi.org" = {
    enableACME = true;
    forceSSL = true;

    locations."/" = {
      proxyPass = "http://[::1]:${toString port}";

      # Prevent NixOS from adding its own proxy_set_header directives.
      recommendedProxySettings = false;

      extraConfig = ''
        proxy_set_header Host git.internal;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_set_header X-Forwarded-Host $host;
        proxy_set_header X-Forwarded-Server $hostname;
      '';
    };
  };
}
