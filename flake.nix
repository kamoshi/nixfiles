{
  description = "System configurations";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-26.11/nixexprs.tar.zst";
    rolling.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    nix-flatpak = {
      url = "github:gmodena/nix-flatpak";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    fukurou = {
      url = "github:/kamoshi/fukurou";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    archive-tarpit = {
      url = "github:kamoshi/tarpit";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    suzume = {
      url = "github:/kamoshi/suzume";
      inputs.nixpkgs.follows = "rolling";
    };

    # laya = {
    #   url = "github:NandhaKishorM/laya";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };
  };

  outputs =
    inputs@{ nixpkgs, ... }:
    let
      util = import ./util inputs;
      lib = nixpkgs.lib;

      Type = {
        NixOS = 0;
        Darwin = 1;
        Home = 2;
      };

      matches =
        type: _: system:
        system ? "type" && system.type == type;

      devices = import ./inventory/devices.nix { inherit inputs Type; };
      endpoints = import ./inventory/endpoints.nix;
      syncFolders = import ./inventory/sync.nix;

      resolveBind =
        device: bind:
        if bind == "vpn" then
          device.vpn.ip
        else if bind == "loopback" then
          "127.0.0.1"
        else
          bind;

      resolveEndpoint = device: endpoint: endpoint // { bind = resolveBind device endpoint.bind; };

      endpointsFor =
        _key:
        lib.pipe endpoints [
          # Proxies may need endpoints for services hosted on another device.
          (lib.mapAttrs (_: endpoint: resolveEndpoint devices.${endpoint.host} endpoint))
        ];

      syncPath = entry: if lib.isAttrs entry then entry.path else entry;
      syncFor =
        key:
        lib.pipe syncFolders [
          (lib.filterAttrs (_: folder: lib.hasAttr key folder.path))
          (lib.mapAttrs (_: folder: syncPath folder.path.${key}))
        ];

      meshFor =
        key: config:
        util.meshFor {
          inherit devices key config;
          folders = syncFolders;
        };
      vpnFor =
        key:
        util.vpnFor {
          inherit devices key;
        };

      mkConfig =
        builder: key: device:
        builder {
          inherit
            meshFor
            vpnFor
            key
            device
            ;
          inventory = {
            endpoints = endpointsFor key;
            sync = syncFor key;
          };
        };
    in
    {
      nixosConfigurations = lib.pipe devices [
        (lib.filterAttrs (matches Type.NixOS))
        (lib.mapAttrs (mkConfig util.mkNixOS))
      ];

      # Build darwin flake using:
      # $ darwin-rebuild build --flake .#aya
      darwinConfigurations = lib.pipe devices [
        (lib.filterAttrs (matches Type.Darwin))
        (lib.mapAttrs (mkConfig util.mkDarwin))
      ];

      homeConfigurations = lib.pipe devices [
        (lib.filterAttrs (matches Type.Home))
        (lib.mapAttrs (mkConfig util.mkHome))
      ];
    };
}
