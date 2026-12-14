{
  inputs,
  Type,
}:
let
  inherit (inputs)
    fukurou
    suzume
    sops-nix
    ;
in
{
  # aya
  aya = {
    id = "K53ML2R-XXPRH3Z-SB7RKVP-UZCWTDA-636J5O4-442XL3U-O7ZA7Y4-K4THEQY";
    name = "Aya";
    type = Type.Darwin;
    arch = "aarch64-darwin";
    modules = [
      # Let Determinate Nix handle Nix configuration
      (
        { ... }:
        {
          nix.enable = false;
        }
      )
      sops-nix.darwinModules.sops
      ../hosts/aya
    ];
    home = {
      kamov = ../hosts/aya/home/kamov.nix;
    };
    vpn = {
      ip = "fd01::5";
      pubkey = "sJ5ri5XPMgsMsHTZVR9mzo02JRubA13Zoh6lKNMTqEE=";
    };
  };

  # momiji
  momiji = {
    id = "2YKQSFN-JXP4CZB-XGJCR36-TZK65RM-JLZWLLI-LC2CHKL-I6IOVFB-BX62KAT";
    name = "Momiji";
    type = Type.NixOS;
    arch = "x86_64-linux";
    modules = [
      inputs.sops-nix.nixosModules.sops
      inputs.nix-flatpak.nixosModules.nix-flatpak
      ../hosts/momiji
    ];
    home = import ../hosts/momiji/home { inherit inputs; };
    vpn = {
      ip = "fd01::3";
      pubkey = "bJx1OJDnDCC7kEhiLtBUbrz11ZXMfpn/7mE+JFAL2WY=";
    };
  };

  # m920x
  m920x = {
    id = "O6LJ23V-RWL5IDT-JHDQKL7-MYP7LI3-K36CBP7-QB5PIYL-WJB3UPO-LOXGQQW";
    name = "m920x";
    type = Type.NixOS;
    arch = "x86_64-linux";
    modules = [
      inputs.sops-nix.nixosModules.sops
      fukurou.nixosModules.default
      suzume.nixosModules.default
      # inputs.laya.nixosModules.default
      ../hosts/m920x
    ];
    vpn = {
      ip = "fd01::2";
      pubkey = "WZj6OKH/a0WPfj6npR1xBvNN0sX+mkBoQ88vM4MSxgs=";
    };
  };

  # hatate
  hatate = {
    id = "C7YIZDV-2PYEKKM-T2ZOOKR-FCJUXU3-I4AOAWP-Y7HT663-JQNICD5-56BTCAC";
    name = "Hatate";
    vpn = {
      ip = "fd01::4";
      pubkey = "32PZKaWNzCwpCZVhLOGal/Pupe/gDVLDeEfdjlsM7y0=";
    };
  };

  # megumu
  megumu = {
    id = "3R3IGHH-6Y2WZHC-R6EYP3U-55TP653-I4UMF3V-KIY3DUA-GCEQRYS-3BXBBQD";
    name = "Megumu";
    type = Type.NixOS;
    arch = "x86_64-linux";
    modules = [
      sops-nix.nixosModules.sops
      inputs.archive-tarpit.nixosModules.default
      ../hosts/megumu
    ];
    home = {
      kamov = ../hosts/megumu/home/kamov.nix;
    };
    vpn = {
      ip = "fd01::1";
      pubkey = "DML57aZ4EKYT330ncFL5j6aj4wlWyArfKzwjuCF0jAs=";
      server = true;
      endpoint = "94.130.182.219";
    };
  };
}
