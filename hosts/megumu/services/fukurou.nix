{
  device,
  inventory,
  ...
}:
let
  endpoint = inventory.endpoints.fukurou;
in
{
  services.caddy = {
    enable = true;
    virtualHosts.${endpoint.domains.internal}.extraConfig = ''
      bind [${device.vpn.ip}]
      tls internal
      reverse_proxy [${endpoint.bind}]:${toString endpoint.internalPort}
    '';
  };

  my.dns.records = ''
    ${builtins.head (builtins.split "\\." endpoint.domains.internal)} IN AAAA ${device.vpn.ip}
  '';

  services.nginx = {
    enable = true;

    virtualHosts.${endpoint.domains.external} = {
      forceSSL = true;
      enableACME = true;
      locations."/" = {
        proxyPass = "http://[${endpoint.bind}]:${toString endpoint.port}";
      };
    };
  };
}
