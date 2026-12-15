{ config, pkgs, ... }:
let
  uuid = "99bc7d45-2e77-4f76-a78a-726ed79a3886";
  token = config.sops.secrets."forgejo-runner-token".path;
in
{
  sops.secrets."forgejo-runner-token" = {
    owner = "root";
    group = "root";
    mode = "0400";
    restartUnits = [ "forgejo-runner-m920x.service" ];
  };

  services.forgejo-runner.instances.m920x = {
    # Register this runner in the target repository's Actions settings where
    # possible. A host runner can execute arbitrary workflow code on this host.
    enable = true;

    settings = {
      runner.labels = [ "nix:host" ];
      server.connections.default = {
        url = "https://git.internal";
        inherit uuid;
      };
    };

    secrets.server.connections.default.token_url = token;
    runtimes.host = true;

    # Keep the module's normal host tools available alongside Nix.
    hostPackages = with pkgs; [
      bash
      coreutils
      curl
      gawk
      gitMinimal
      gnused
      nix
      nodejs
      wget
    ];
  };
}
