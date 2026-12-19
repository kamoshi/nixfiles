{ ... }:
{
  networking.firewall.interfaces.mesh = {
    allowedTCPPorts = [ 53 ];
    allowedUDPPorts = [ 53 ];
  };

  my.dns = {
    enable = true;
    net.interface = "fd00::1";
    net.access-control = "fd00::/64 allow";
    nsd.port = 5354;

    records = ''
      momiji   IN AAAA fd00::4
      *.momiji IN AAAA fd00::4

      megumu   IN AAAA fd00::1
      *.megumu IN AAAA fd00::1
    '';
  };
}
