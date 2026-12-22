{
  inputs,
  username,
  pkgs,
  lib,
  ...
}:
{
  imports = [
    ../../modules/common/home-manager.nix
    ./hardware-configuration.nix
    ./nixarr.nix
    ./power.nix
    ../../modules/common/nixpkgs.nix
    ../../modules/nixos/bootloader.nix
    ../../modules/nixos/network.nix
    ../../modules/nixos/system.nix
    ../../modules/nixos/user.nix
    inputs.nixarr.nixosModules.default
    inputs.home-manager.nixosModules.home-manager
  ];

  # user.nix sets fish as the login shell
  programs.fish.enable = true;

  # mDNS: reachable as t480.local from the Mac
  services.avahi = {
    enable = true;
    publish = {
      enable = true;
      addresses = true;
    };
  };

  # Couch machine — log the console in automatically
  services.getty.autologinUser = username;

  # Intel QuickSync so Jellyfin can hardware-transcode when a client needs it
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [ intel-media-driver ];
  };

  home-manager.users.${username} = {
    home.stateVersion = "25.11";
  };

  # This host is new; the shared system.nix pins 24.05 for the desktop
  system.stateVersion = lib.mkForce "25.11";
}
