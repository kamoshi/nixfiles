{ ... }:
{
  networking.firewall.interfaces.gensokyo = {
    allowedTCPPorts = [ 53 ];
    allowedUDPPorts = [ 53 ];
  };

  my.dns = {
    enable = true;
    net.interface = "fd01::1";
    net.access-control = "fd01::/64 allow";
    nsd.port = 5354;

    records = ''
      momiji   IN AAAA fd01::2
      *.momiji IN AAAA fd01::2
    '';
  };
}
