{ ... }:
{
  imports = [
    ./asahi.nix
    ./hardware-configuration.nix
    ./user.nix
    ../../template/linux
    ../../template/linux/desktop.nix
    ../../template/buildaccel/client.nix
  ];

  jw.buildAccel.client.enable = true;

  system.stateVersion = "26.05";
}
