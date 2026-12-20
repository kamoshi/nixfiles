{ ... }:
{
  services.shirasagi = {
    enable = true;
    host = "::1";
    port = 7878;
  };

  my.dns.records = ''
    shirasagi IN CNAME m920x.internal.
  '';

  services.caddy = {
    enable = true;

    virtualHosts."shirasagi.internal".extraConfig = ''
      bind fd00::1
      tls internal
      reverse_proxy [::1]:7878
    '';
  };
}
