{ config, inputs, username, ... }:
{
  home-manager = {
    useUserPackages = true;
    useGlobalPkgs = true;
    extraSpecialArgs = { inherit inputs; };
    users.${username} = {
      imports = [
        ../home/common
        inputs.catppuccin.homeModules.catppuccin
      ];
      home.username = username;
      home.homeDirectory = config.users.users.${username}.home;
      programs.home-manager.enable = true;
    };
    backupFileExtension = "hm-backup";
  };
}
