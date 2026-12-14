{ ... }:
{
  services.archive-tarpit = {
    enable = true;
    host = "127.0.0.1";
    port = 6767;
  };

  services.nginx.virtualHosts."archive.kamoshi.org" = {
    forceSSL = true;
    enableACME = true;

    locations."= /robots.txt".extraConfig = ''
      default_type text/plain;
      return 200 "User-agent: *\nDisallow: /\n";
    '';

    locations."/" = {
      proxyPass = "http://127.0.0.1:6767";
      extraConfig = ''
        proxy_buffering off;
        proxy_cache off;
        proxy_read_timeout 130s;
      '';
    };
  };
}
