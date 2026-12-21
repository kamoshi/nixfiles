{ pkgs, ... }:
let
  dotnet = pkgs.dotnet-sdk_11;
  shared = "${dotnet}/share/dotnet";
in
{
  home.file = {
    ".dotnet/host/fxr".source = "${shared}/host/fxr";
    ".dotnet/shared/Microsoft.NETCore.App".source = "${shared}/shared/Microsoft.NETCore.App";
  };

  home = {
    packages = [
      dotnet
      pkgs.roslyn-ls
    ];

    sessionVariables = {
      DOTNET_ROOT = shared;
      DOTNET_ROOT_ARM64 = shared;
    };
  };
}
