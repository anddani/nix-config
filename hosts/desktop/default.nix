{
  inputs,
  username,
  ...
}:
{
  imports = [
    ../../modules/common/home-manager.nix
    ./hardware-configuration.nix
    ../../modules/nixos
    inputs.home-manager.nixosModules.home-manager
  ];

  home-manager.users.${username} = {
    imports = [ ../../modules/home/linux ];
    home.stateVersion = "24.05";
  };

  environment.sessionVariables = {
    FLAKE = "/home/anddani/git/nix-home";
  };

  powerManagement.cpuFreqGovernor = "performance";
}
