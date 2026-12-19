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
        "android-platform-tools"
        "etcher"
        "beeper"
        "bilibili"
        "cloudflare-warp"
        "discord"
        "element"
        "font-latin-modern"
        "hhkb"
        "keycastr"
        "openlogi"
        "obs"
        "osu"
        "prismlauncher"
        "raycast-agents"
        "readmoreading"
        "steam"
        "telegram"
        "utm"

        "broyojo/hadron/hadron"
      ];

      taps = mapTap [
        "broyojo/hadron"
      ];

      masApps = {
        "LINE" = 539883307;
        "Xcode" = 497799835;
        "Nitro" = 1591292532;
        "GarageBand" = 682658836;
        "Infuse" = 1136220934;
      };
    }
  );
}
