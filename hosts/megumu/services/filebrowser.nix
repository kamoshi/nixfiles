{ ... }:
{
  networking.hosts."10.0.0.5" = [ "files.internal" ];

  my.dns.records = ''
    files IN A 10.0.0.5
  '';
}
