{ mylib, ... }:
let
  brew-common = (import ../../template/darwin/brew.nix);
  mapCask = brew-common.mapCask;
  mapTap = brew-common.mapTap;
  commonOptions = brew-common.options;
in
{
  homebrew = (
    mylib.recursiveMerge commonOptions {
      brews = [
        "container"
        "virt-manager"
      ];

      casks = mapCask [
        "altserver"
        "android-platform-tools"
        "beeper"
        "bilibili"
        "chatgpt"
        "cloudflare-warp"
        "discord"
        "element"
        "etcher"
        "font-latin-modern"
        "keycastr"
        "kiri"
        "localsend"
        "openlogi"
        "osu"
        "prismlauncher"
        "readmoreading"
        "steam"
        "telegram"

        "broyojo/hadron/hadron"
      ];

      taps = mapTap [
        "broyojo/hadron"
      ];

      masApps = {
        "LINE" = 539883307;
        "Xcode" = 497799835;
        "Nitro" = 1591292532;
        # Insufficient disk space
        # "Logic Pro" = 1615087040;
        "Infuse" = 1136220934;
      };
    }
  );
}
