{ ... }:
let
  ip = "fd01::2";
  domain = "media.internal";
in
{
  networking.hosts.${ip} = [ domain ];

  my.dns.records = ''
    media IN AAAA ${ip}
  '';
}
