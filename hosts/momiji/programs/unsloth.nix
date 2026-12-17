{ pkgs, config, ... }:
let
  caBundle = config.security.pki.caBundle;

  unsloth = pkgs.unsloth-desktop.override {
    buildFHSEnv =
      args:
      pkgs.buildFHSEnv (
        args
        // {
          # PyTorch and NumPy wheels need the C++ runtime inside the FHS environment.
          targetPkgs = pkgs: args.targetPkgs pkgs ++ [ pkgs.stdenv.cc.cc.lib ];
          profile = args.profile + ''
            export LD_LIBRARY_PATH="/usr/lib:/run/opengl-driver/lib''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

            # WebKit needs glib-networking's GIO module for HTTPS requests.
            export GIO_EXTRA_MODULES="/usr/lib/gio/modules''${GIO_EXTRA_MODULES:+:$GIO_EXTRA_MODULES}"

            # NixOS system CA bundle, including internal CAs.
            export SSL_CERT_FILE="${caBundle}"
            export REQUESTS_CA_BUNDLE="${caBundle}"
            export CURL_CA_BUNDLE="${caBundle}"

            # Enable native TLS trust for Unsloth Studio.
            export UNSLOTH_STUDIO_NATIVE_TLS=1
          '';
        }
      );
  };
in
{
  environment.systemPackages = [ unsloth ];
}
