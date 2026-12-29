{
  config,
  pkgs,
  lib,
  ...
}:
{
  imports = [ ./builtin-monitor.nix ];

  home.packages = with pkgs; [
    wl-clipboard
  ];
  wayland.windowManager.hyprland = {
    enable = true;
    package = null;
    portalPackage = null;
    systemd.enable = false;
    plugins = with pkgs.hyprlandPlugins; [
      # Since package is broken, it is disable until it get fiexed
      # hyprgrass
    ];
    configType = "lua";
    settings = {
      flock = {
        _var = lib.getExe' pkgs.util-linux "flock";
      };
      pam_init = {
        _var = "${pkgs.kdePackages.kwallet-pam}/libexec/pam_kwallet_init";
      };
      grim = {
        _var = "${lib.getBin pkgs.grim}/bin/grim";
      };
      swappy = {
        _var = "${lib.getBin pkgs.swappy}/bin/swappy";
      };
      slurp = {
        _var = "${lib.getBin pkgs.slurp}/bin/slurp";
      };
      wl_copy = {
        _var = "${lib.getBin pkgs.wl-clipboard}/bin/wl-copy";
      };
    };
    extraConfig = builtins.readFile ./hyprland.lua;
  };
  xdg.configFile."uwsm/env".source =
    "${config.home.sessionVariablesPackage}/etc/profile.d/hm-session-vars.sh";
  xdg.configFile."uwsm/env-hyprland".text = ''
    export LANG="zh_TW.utf-8"
    export LC_ADDRESS="zh_TW.utf-8"
    export LC_COLLATE="zh_TW.utf-8"
    export LC_CTYPE="zh_TW.utf-8"
    export LC_MEASUREMENT="zh_TW.utf-8"
    export LC_MESSAGES="zh_TW.utf-8"
    export LC_MONETARY="zh_TW.utf-8"
    export LC_NAME="zh_TW.utf-8"
    export LC_NUMERIC="zh_TW.utf-8"
    export LC_PAPER="zh_TW.utf-8"
    export LC_TELEPHONE="zh_TW.utf-8"
    export LC_TIME="zh_TW.utf-8"

    export GDK_SCALE="2"
  '';

  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    # x11.enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 24;
  };

  gtk = {
    enable = true;
    gtk4.theme = config.gtk.theme;
    gtk2.force = true;
    theme = {
      package = pkgs.flat-remix-gtk;
      name = "Flat-Remix-GTK-Blue-Dark";
    };
    iconTheme = {
      package = pkgs.papirus-icon-theme;
      name = "Papirus-Dark";
    };
    font = {
      name = "Noto Sans CJK TC";
      size = 13;
    };
  };
  xdg.configFile."gtk-4.0/gtk.css".force = true;

  # kded6's gtkconfig module rewrites gtk.css, ~/.gtkrc-2.0, xsettingsd and dconf on
  # startup, which crashes running GTK apps (blueman, xdg-desktop-portal-gtk, ...)
  # inside their file-monitor callbacks. GTK theming is owned by home-manager here.
  xdg.configFile."kded6rc".text = ''
    [Module-gtkconfig]
    autoload=false
  '';

  # KDE apps (e.g. ark) D-Bus-activate kded6 inside the Hyprland session. This
  # user-level service file shadows the system one so activation only succeeds
  # under Plasma, which starts kded6 itself via plasma-kded6.service anyway.
  xdg.dataFile."dbus-1/services/org.kde.kded6.service".text =
    let
      kded6-plasma-only = pkgs.writeShellScript "kded6-plasma-only" ''
        case ":''${XDG_CURRENT_DESKTOP:-}:" in
          *:KDE:*) exec /run/current-system/sw/bin/kded6 "$@" ;;
        esac
        echo "refusing to D-Bus-activate kded6 outside Plasma (XDG_CURRENT_DESKTOP=''${XDG_CURRENT_DESKTOP:-})" >&2
        exit 1
      '';
    in
    ''
      [D-BUS Service]
      Name=org.kde.kded6
      Exec=${kded6-plasma-only}
    '';

  qt = {
    enable = true;
    style.name = "adwaita-dark";
    qt6ctSettings = {
      Fonts = {
        fixed = "\"Noto Sans Mono CJK TC,13\"";
        general = "\"Noto Sans CJK TC,13\"";
      };
    };
  };

  # Only run Noctalia in the UWSM-managed Hyprland session, never under Plasma.
  systemd.user.services.noctalia =
    let
      target = "wayland-session@hyprland.desktop.target";
    in
    {
      Unit.PartOf = lib.mkForce [ target ];
      Unit.After = lib.mkForce [ target ];
      Install.WantedBy = lib.mkForce [ target ];
    };

  programs.noctalia = {
    enable = true;
    systemd.enable = true;
    settings = {
      wallpaper.enabled = true;
      location = {
        auto_locate = true;
      };
      bar.default = {
        start = [
          "session"
          "workspaces"
        ];
        center = [ ];
        end = [
          "tray"
          "media"
          "cpu"
          "network"
          "volume"
          "brightness"
          "battery"
          "clock"
          "notifications"
        ];
        margin_ends = 5;
        radius = 10;
        widget_spacing = 10;
      };
      brightness.enable_ddcutil = true;
      # On battery only: lock after 5 minutes idle and suspend right after locking.
      # Noctalia has no power-source condition, so a command checks for AC first.
      idle.behavior.lock = {
        enabled = true;
        timeout = 300;
        action = "command";
        command = "${pkgs.writeShellScript "noctalia-idle-lock" ''
          for ps in /sys/class/power_supply/*; do
            if [ "$(cat "$ps/type" 2>/dev/null)" = Mains ] && [ "$(cat "$ps/online" 2>/dev/null)" = 1 ]; then
              exit 0
            fi
          done
          exec ${lib.getExe config.programs.noctalia.package} msg session lock-and-suspend
        ''}";
      };
      # Power profile: performance on AC, balanced on battery, power-saver below 20%.
      # Sets the profile only when the target changes, so manual switches stick until
      # the next transition. `started` forces the initial state (no hook fires for it).
      hooks =
        let
          apply = pkgs.writeShellScript "noctalia-power-profile" ''
            want=balanced
            for ps in /sys/class/power_supply/*; do
              if [ "$(cat "$ps/type" 2>/dev/null)" = Mains ] && [ "$(cat "$ps/online" 2>/dev/null)" = 1 ]; then
                want=performance
              fi
            done
            if [ "$want" = balanced ]; then
              for bat in /sys/class/power_supply/BAT*; do
                cap=$(cat "$bat/capacity" 2>/dev/null) || continue
                if [ "$cap" -lt 20 ]; then want=power-saver; fi
              done
            fi
            state="''${XDG_RUNTIME_DIR:-/tmp}/noctalia-power-profile"
            if [ "$1" = --force ] || [ "$(cat "$state" 2>/dev/null)" != "$want" ]; then
              ${lib.getExe config.programs.noctalia.package} msg power-set "$want" && echo "$want" > "$state"
            fi
          '';
        in
        {
          started = "${apply} --force";
          battery_charging = "${apply}";
          battery_plugged = "${apply}";
          battery_discharging = "${apply}";
          battery_percentage_changed = "${apply}";
        };
      theme = {
        community_palette = "One Dark Two";
        source = "community";
        mode = "dark";
      };
      shell = {
        polkit_agent = true;
        screen_time_enabled = true;
        animation = {
          speed = 1.75;
        };
        panel = {
          open_near_click_control_center = true;
          open_near_click_session = true;
        };
      };
      widget = {
        cpu.show_glyph = false;
      };
    };
  };
}
