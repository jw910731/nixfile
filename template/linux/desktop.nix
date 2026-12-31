{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.jw.fingerprint = lib.mkOption {
    type = lib.types.bool;
    default = false;
    description = "Enable fingerprint sensor + lid handling";
  };
  config = lib.mkMerge [
    {
      networking.firewall.allowedTCPPorts = [ ];

      services.displayManager.sddm = {
        enable = true;
        wayland.enable = true;
      };
      services.desktopManager.plasma6.enable = true;

      xdg.portal = {
        enable = true;
        extraPortals = [ pkgs.xdg-desktop-portal-hyprland ];
      };
      programs.hyprland = {
        enable = true;
        withUWSM = true;
        xwayland.enable = true;
      };
      programs.uwsm.enable = true;
      environment.sessionVariables.NIXOS_OZONE_WL = "1";
      environment.etc."xdg/menus/applications.menu".source =
        "${pkgs.kdePackages.plasma-workspace}/etc/xdg/menus/plasma-applications.menu";
      security.polkit.enable = true;
      programs.openlogi.enable = true;

      services.thermald.enable = pkgs.stdenv.hostPlatform.isx86;
      powerManagement = {
        enable = true;
        powertop = {
          enable = true;
          # Undo autosuspend for USB input devices after PowerTOP's auto-tune.
          postStart = ''
            for input in /sys/class/input/event*/device; do
              # BUS_USB is 0003. Walk up to the USB device, including wireless receivers.
              [[ -r "$input/id/bustype" && $(<"$input/id/bustype") == 0003 ]] || continue
              device=$(realpath -e "$input") || continue
              while [[ $device == /sys/devices/* && -d $device ]]; do
                if [[ -e "$device/bDeviceClass" ]]; then
                  echo on > "$device/power/control" || true
                  break
                fi
                device=''${device%/*}
              done
            done
          '';
        };
      };
      services.logind.settings.Login.HandlePowerKey = "ignore";

      boot.kernelModules = [ "i2c-dev" ];
      hardware.i2c.enable = true;

      # Bluetooth
      hardware.bluetooth = {
        enable = true;
        powerOnBoot = true;
      };
      services.blueman.enable = true;

      # Disable CUPS for print documents.
      services.printing.enable = false;

      # Enable flatpak
      services.flatpak.enable = true;

      hardware.enableAllFirmware = true;

      # Local Send (Airdrop alternative)
      programs.localsend = {
        enable = true;
        package = derivation {
          name = "empty";
          builder = "${pkgs.uutils-coreutils-noprefix}/bin/mkdir";
          args = [ "${builtins.placeholder "out"}" ];
          system = pkgs.system;
        };
        openFirewall = true;
      };

      environment.systemPackages = with pkgs; [
        kdePackages.kio
        kdePackages.kio-fuse
        kdePackages.kio-extras
        ddcutil
      ];

      # Enable sound with pipewire.
      services.pipewire = {
        enable = true;
        alsa.enable = true;
        alsa.support32Bit = pkgs.stdenv.hostPlatform.isx86_64;
        pulse.enable = true;

        # Bluetooth
        wireplumber = {
          enable = true;
          extraConfig."10-bluez" = {
            "monitor.bluez.properties" = {
              "bluez5.enable-sbc-xq" = true;
              "bluez5.enable-msbc" = true;
              "bluez5.enable-hw-volume" = true;
              "bluez5.roles" = [
                "hsp_hs"
                "hsp_ag"
                "hfp_hf"
                "hfp_ag"
                "a2dp_sink"
                "a2dp_source"
                "bap_sink"
                "bap_source"
              ];
              "bluez5.codecs" = [
                "ldac"
                "aptx"
                "aptx_ll_duplex"
                "aptx_ll"
                "aptx_hd"
                "opus_05_pro"
                "opus_05_71"
                "opus_05_51"
                "opus_05"
                "opus_05_duplex"
                "aac"
                "sbc_xq"
              ];

              "bluez5.hfphsp-backend" = "none";
            };
          };
        };

        # Airplay (Disabled for now)
        raopOpenFirewall = false;
        # extraConfig.pipewire = {
        #   "10-airplay" = {
        #     "context.modules" = [
        #       {
        #         name = "libpipewire-module-raop-discover";
        #       }
        #     ];
        #   };
        # };
      };

      # 1Password requires a polkit policy owner.
      programs._1password-gui = {
        enable = true;
        polkitPolicyOwners = [ "jw910731" ];
      };
    }
    (lib.mkIf config.jw.fingerprint {
      security.pam.services.login.fprintAuth = false;

      # Fingerprint sensor
      services.fprintd.enable = true;
      services.acpid = {
        enable = true;
        lidEventCommands =
          let
            goodixVendor = "27c6";
          in
          ''
            grep -q closed /proc/acpi/button/lid/LID0/state
            if [ $? = 0 ]; then
              ${pkgs.fd}/bin/fd "-" /sys/bus/usb/devices --exec /bin/sh -c '${pkgs.gnugrep}/bin/grep -qs ${goodixVendor} {}/idVendor && ${pkgs.coreutils}/bin/echo 0 > {}/authorized'
            else
              ${pkgs.fd}/bin/fd "-" /sys/bus/usb/devices --exec /bin/sh -c '${pkgs.gnugrep}/bin/grep -qs ${goodixVendor} {}/idVendor && ${pkgs.coreutils}/bin/echo 1 > {}/authorized'
            fi
          '';
      };
    })
  ];
}
