{
  inputs,
  pkgs,
  lib,
  config,
  ...
}:
{
  imports = [
    ./fcitx5
    ./flatpak.nix
    ./wayland
  ];
  home.packages =
    with pkgs;
    [
      noto-fonts-cjk-sans
      vscode-fhs
      telegram-desktop
    ]
    # spotify is x86_64-only on Linux
    ++ lib.optional (lib.meta.availableOn stdenv.hostPlatform spotify) spotify;

  programs.zed-editor.enable = true;
  programs.ghostty.settings = {
    font-size = 12;
    quick-terminal-screen = "mouse";
    # Keep running in the background so the global quick terminal works with no windows
    quit-after-last-window-closed = false;
  };
  # home-manager links Ghostty's unit but doesn't enable it; start it with the session
  xdg.configFile."systemd/user/graphical-session.target.wants/app-com.mitchellh.ghostty.service".source =
    "${config.programs.ghostty.package}/share/systemd/user/app-com.mitchellh.ghostty.service";

  services.gpg-agent = {
    enable = true;
    pinentry = {
      package = pkgs.pinentry-qt;
      program = "pinentry-qt";
    };
  };

  programs.helium = {
    enable = true;
    # Optional: override the package
    # package = pkgs.helium;
    # Flags - Command-line arguments always passed to Helium
    flags = [
      "--password-store=kwallet6"
    ];
    # Optional: user policies (best-effort, use NixOS module for critical policies)
    policies = { };
  };

  programs.vicinae = {
    enable = true;
    systemd = {
      enable = true;
      autoStart = true;
      environment = {
        USE_LAYER_SHELL = 1;
      };
    };
    settings = {
      close_on_focus_loss = true;
      consider_preedit = true;
      pop_to_root_on_close = true;
      favicon_service = "twenty";
      search_files_in_root = false;
      keybinding = "emacs";
      compact_mode.enabled = true;
      favorites = [
        "clipboard:history"
      ];
      fallbacks = [
        "shortcuts:sct-2bf4a48c847a"
        "@AdityaZxxx/vicinae-extension-helium-0:search-web"
      ];
      font = {
        normal = {
          size = 13;
          family = "Noto Sans CJK";
        };
      };
      theme = {
        light = {
          name = "vicinae-light";
          icon_theme = "default";
        };
        dark = {
          name = "one-dark";
          icon_theme = "default";
        };
      };
      launcher_window = {
        opacity = 0.97;
      };
    };
    extensions = with inputs.vicinae-extensions.packages.${pkgs.stdenv.hostPlatform.system}; [
      nix
      power-profile
      pulseaudio
      helium
      hypr
      hypr-keybinds
      hyprland-monitors
      zed-recents
    ];
  };
}
