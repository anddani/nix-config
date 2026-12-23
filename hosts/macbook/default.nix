{
  inputs,
  username,
  hostname,
  ...
}:
{
  imports = [
    ../../modules/common/home-manager.nix
    ../../modules/darwin
    inputs.home-manager.darwinModules.home-manager
  ];

  networking.hostName = hostname;
  networking.computerName = hostname;

  # The user nix-darwin / Homebrew act on behalf of. Required by recent
  # nix-darwin for any user-scoped option (Homebrew, defaults, etc.).
  system.primaryUser = username;

  users.users.${username} = {
    name = username;
    home = "/Users/${username}";
  };

  environment.variables.ANDROID_HOME = "/Users/${username}/Library/Android/sdk";

  home-manager.users.${username} = {
    imports = [ ../../modules/home/darwin ];
    home.stateVersion = "24.05";
  };
}
