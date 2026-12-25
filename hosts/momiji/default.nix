# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ pkgs, ... }:

{
  imports = [
    # Include the results of the hardware scan.
    ./hardware.nix
    ./wireguard.nix
    ./postgres.nix
    ./caddy.nix
    ./services/syncthing.nix
    ./services/beszel.nix
    ./services/llama-cpp.nix

    ./programs/firefox.nix
    ./programs/kdeconnect.nix
    ./programs/steam.nix
    ./programs/unsloth.nix
  ];

  nix = {
    optimise = {
      automatic = true;
      dates = [ "weekly" ];
    };

    gc = {
      automatic = true;
      dates = "daily";
      options = "--delete-older-than 14d";
    };

    settings = {
      auto-optimise-store = true;

      experimental-features = [
        "nix-command"
        "flakes"
      ];

      substituters = [
        "https://cache.nixos.org/"
        "https://cache.nixos-cuda.org"
        "https://nix-community.cachix.org"
        "https://cache.internal/public"
        "https://cache.m920x.internal"
      ];

      trusted-public-keys = [
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "public:n5UH+BEYbbqsgK/CGAYJomrmaD/zYTJ8BstI7+QB7TI="
        "cache.m920x.internal:lOwn2uSR4IjZoqwi6InnuqoyoGNlMXXuRZ9c9k3Ect0="
      ];
    };
  };

  # Fast compressed swap for memory spikes during gaming and development.
  # Keep the disk-backed swap from hardware.nix as a lower-priority fallback.
  zramSwap = {
    enable = true;
    algorithm = "zstd";
    priority = 100;
  };

  security.pki.certificateFiles = [ ../../ca-root.crt ];

  # Enable networking
  networking = {
    hostName = "momiji"; # Define your hostname.
    nftables.enable = true;

    # wireless.enable = true;  # Enables wireless support via wpa_supplicant.

    firewall = {
      enable = true;
      allowPing = false;

      # Open ports in the firewall.
      # allowedTCPPorts = [ ... ];
      # allowedUDPPorts = [ ... ];
    };

    networkmanager.enable = true;

    # Configure network proxy if necessary
    # proxy.default = "http://user:password@proxy:port/";
    # proxy.noProxy = "127.0.0.1,localhost,internal.domain";
  };

  # Set your time zone.
  time.timeZone = "Europe/Warsaw";

  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";

    fcitx5 = {
      addons = with pkgs; [
        fcitx5-mozc
      ];

      waylandFrontend = true;
    };
  };

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  fonts = {
    # Some native games scan conventional font directories instead of fontconfig.
    fontDir.enable = true;
    # RimWorld's Unity fallback does not reliably load Noto's variable TTC.
    packages = with pkgs; [ noto-fonts-cjk-sans-static ];
  };

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "pl_PL.UTF-8";
    LC_IDENTIFICATION = "pl_PL.UTF-8";
    LC_MEASUREMENT = "pl_PL.UTF-8";
    LC_MONETARY = "pl_PL.UTF-8";
    LC_NAME = "pl_PL.UTF-8";
    LC_NUMERIC = "pl_PL.UTF-8";
    LC_PAPER = "pl_PL.UTF-8";
    LC_TELEPHONE = "pl_PL.UTF-8";
    LC_TIME = "pl_PL.UTF-8";
  };

  # Enable the X11 windowing system.
  # You can disable this if you're only using the Wayland session.
  services.xserver.enable = false;

  # Enable the KDE Plasma Desktop Environment.
  services.displayManager.plasma-login-manager.enable = true;
  services.desktopManager.plasma6.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "pl";
    variant = "";
  };

  # Configure console keymap
  console.keyMap = "pl2";

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."kamov" = {
    isNormalUser = true;
    description = "kamov";
    extraGroups = [
      "dialout"
      "networkmanager"
      "wheel"
    ];
    shell = pkgs.fish;
  };

  programs.fish.enable = true;

  services.flatpak.enable = true;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    # dev
    dig
    gcc
    git
    gnumake
    openssl
    pkg-config

    age
    curl
    fd
    ncdu
    python3
    ripgrep
    sops
    uv
    unrar
    vim
    wget
    parallel-full

    # Rust
    rust-analyzer
    rustc
    cargo
    cargo-outdated
    clippy

    # C#
    dotnetCorePackages.sdk_11_0
    roslyn-ls

    # Java
    jdt-language-server
    jdk
    maven
  ];

  services.ratbagd.enable = true;
  # services.fwupd.enable = true;

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  services.smartd = {
    enable = true;
    autodetect = true;
  };

  services.journald.settings.Journal = {
    SystemMaxUse = "1G";
    SystemKeepFree = "2G";
    MaxRetentionSec = "1month";
  };

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.05"; # Did you read the comment?
}
