{ self, device, ... }:
let
  user = "kamov";
in
{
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
        "https://cache.internal/public"
      ];

      trusted-public-keys = [
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        "public:n5UH+BEYbbqsgK/CGAYJomrmaD/zYTJ8BstI7+QB7TI="
      ];
    };
  };

  # List packages installed in system profile. To search by name, run:
  # $ nix-env -qaP | grep wget
  # environment.systemPackages = with pkgs; [
  # ]

  # Enable alternative shell support in nix-darwin.
  programs.fish = {
    enable = true;
  };

  networking = {
    computerName = device.name;
    hostName = device.key;
    localHostName = device.key;
  };

  users.users.${user}.home = "/Users/${user}";

  homebrew = {
    enable = true;
    onActivation.cleanup = "uninstall";
    onActivation.upgrade = true;

    taps = [ ];
    brews = [
      "dosbox-x"
      "dotnet"
      "gh"
      "gpg"
      "maven"
      "mpv"
      "pinentry-mac"
      "python"
    ];
    casks = [
      "anki"
      "calibre"
      "discord"
      "element"
      "google-chrome"
      "krita"
      "netnewswire"
      "steam"
      "zoom"
      "nolight132/tap/sonora"
      "microsoft-teams"
      "vlc"
      "chatgpt"
      "codex"
      "oracle-jdk"

      # Tools
      "db-browser-for-sqlite"
      "ghostty"
      "the-unarchiver"
      "transmission"
      "localsend"

      # IDE
      "obsidian"
      "visual-studio-code"
      "zed"
      "chatgpt"

      # Proton
      "proton-mail"
      "proton-pass"
    ];
  };

  security.pam.services.sudo_local.touchIdAuth = true;

  system = {
    # Used for backwards compatibility, please read the changelog before changing.
    # $ darwin-rebuild changelog
    stateVersion = 6;

    # Set Git commit hash for darwin-version.
    configurationRevision = self.rev or self.dirtyRev or null;

    primaryUser = user;

    startup.chime = false;

    defaults = {
      controlcenter = {
        BatteryShowPercentage = false;
        NowPlaying = false;
      };

      CustomUserPreferences = {
        NSGlobalDomain = {
          AppleActionOnDoubleClick = "Maximize";
        };
      };

      NSGlobalDomain = {
        AppleShowAllExtensions = true;

        # 120, 90, 60, 30, 12, 6, 2
        KeyRepeat = 2;

        # 120, 94, 68, 35, 25, 15
        InitialKeyRepeat = 15;
      };

      screencapture = {
        location = "/Users/${user}/Pictures/Screenshots";
        type = "png";
        disable-shadow = true;
      };

      finder = {
        AppleShowAllExtensions = true;
        ShowPathbar = true;
        FXEnableExtensionChangeWarning = false;
        _FXShowPosixPathInTitle = true; # Show full path in finder window title
        AppleShowAllFiles = true; # Always show hidden files
        FXPreferredViewStyle = "Nlsv"; # Default to List View (much faster/organized)
      };

      dock = {
        autohide = true;
        autohide-time-modifier = 0.5;
        show-recents = false;
        launchanim = true;
        orientation = "bottom";
        tilesize = 56;
        autohide-delay = 0.0;

        persistent-apps = [
          "/System/Applications/System Settings.app"
          "/Applications/Anki.app"
          "/Applications/NetNewsWire.app"
          "/Applications/Firefox.app"
          "/Applications/Obsidian.app"
          "/Applications/calibre.app"
          "/Applications/Proton Mail.app"
          "/Applications/Sonora.app"
          "/Applications/Ghostty.app"
          "/Applications/Discord.app"
        ];
      };
    };
  };

  # The platform the configuration will be used on.
  nixpkgs.hostPlatform = device.arch;
}
