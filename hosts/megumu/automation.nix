{ ... }:
{
  # system.autoUpgrade = {
  #   enable = true;
  #   dates = "04:00";
  #   flake = "git+https://git.kamoshi.org/kamov/nixfiles.git#megumu";
  #   allowReboot = true;
  # };
  services.fstrim.enable = true;

  services.btrfs.autoScrub = {
    enable = true;
    interval = "weekly";
    fileSystems = [ "/" ];
  };
}
