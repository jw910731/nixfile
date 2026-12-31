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
        "autoconf"
        "automake"
        "container"
        "harfbuzz"
        "libtool"
        "ninja"
      ];

      casks = mapCask [
        "android-platform-tools"
        "android-studio"
        "grok-build-app"
        "meetingbar"
        "orbstack"
        "pritunl"
      ];

      taps = mapTap [ ];

      masApps = {
        "Xcode" = 497799835;
      };
    }
  );
}
