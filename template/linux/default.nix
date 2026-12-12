{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.jw.secureBoot = lib.mkOption {
    type = lib.types.bool;
    default = false;
    description = "Enable secure boot (lanzaboote is wired per-machine where its module is imported)";
  };

  config = lib.mkMerge [
    {
      # Select internationalisation properties.
      i18n.defaultLocale = "en_US.UTF-8";

      i18n.extraLocaleSettings = {
        LC_ADDRESS = "en_US.UTF-8";
        LC_IDENTIFICATION = "en_US.UTF-8";
        LC_MEASUREMENT = "en_US.UTF-8";
        LC_MONETARY = "en_US.UTF-8";
        LC_NAME = "en_US.UTF-8";
        LC_NUMERIC = "en_US.UTF-8";
        LC_PAPER = "en_US.UTF-8";
        LC_TELEPHONE = "en_US.UTF-8";
        LC_TIME = "en_US.UTF-8";
      };

      i18n.supportedLocales = [
        "en_US.UTF-8/UTF-8"
        "zh_TW.UTF-8/UTF-8"
      ];

      # Configure keymap in X11
      services.xserver.xkb = {
        layout = "us";
        variant = "";
      };

      # Nix settings
      nixpkgs.config.allowUnfree = true;

      nix = {
        package = pkgs.lix;

        settings = {
          auto-optimise-store = true;
          experimental-features = [
            "nix-command"
            "flakes"
          ];
          trusted-users = [
            "@wheel"
          ];
        };

        gc = {
          automatic = true;
          dates = "weekly";
          options = "--delete-older-than 14d";
        };
      };

      # Some minimal needed packages
      environment.systemPackages = with pkgs; [
        git
        vim
        joe
        zsh
        man-pages
        man-pages-posix
        strace
        gcc
        gnumake
        tmux
        killall
        cifs-utils
      ];

      # basic open ssh
      services.openssh = {
        enable = true;
        settings.PermitRootLogin = "no";
        settings.StreamLocalBindUnlink = "yes";
        settings.PasswordAuthentication = false;
        settings.KbdInteractiveAuthentication = false;
      };

      networking.networkmanager = {
        enable = true;
        wifi.backend = "iwd";
      };
      networking.firewall.enable = true;

      services.avahi = {
        enable = true;
        nssmdns4 = true;
        openFirewall = true;
        settings.publish = {
          "disable-publishing" = false;
          publish-addresses = true;
          disable-user-service-publishing = false;
        };
      };

      time.timeZone = "Asia/Taipei";

      users.users.jw910731 = {
        isNormalUser = true;
        description = "Jerry Wu";
        shell = pkgs.zsh;
        extraGroups = [
          "networkmanager"
          "wheel"
          "docker"
        ];
      };

      boot.loader.efi.canTouchEfiVariables = lib.mkDefault true;
      boot.crashDump = {
        enable = lib.mkDefault true;
        reservedMemory = lib.mkDefault "512M";
      };
      boot.initrd.kernelModules = lib.mkDefault [ ];
      boot.loader.systemd-boot.enable = lib.mkDefault (!config.jw.secureBoot);
      # seen as mandatory config
      documentation.dev.enable = true;
      programs.dconf.enable = true;
      fonts.fontDir.enable = true;

      # Make vscode server runnable
      programs.nix-ld.enable = true;

      # 1password cli
      programs._1password.enable = true;

      # Enable zsh
      programs.zsh.enable = true;
      # compinit is run by home-manager; a second global one rebuilds the dump every shell
      programs.zsh.enableGlobalCompInit = false;
      environment.pathsToLink = [ "/share/zsh" ];
    }
    {
      environment.systemPackages = lib.mkIf config.jw.secureBoot [ pkgs.sbctl ];
    }
  ];
}
