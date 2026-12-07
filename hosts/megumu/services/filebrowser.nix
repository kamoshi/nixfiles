{ ... }:
{
  networking.hosts."fd01::2" = [ "files.internal" ];

  my.dns.records = ''
    files IN AAAA fd01::2
  '';
}
