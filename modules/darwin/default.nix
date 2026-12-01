{ inputs, config, ... }:
{
  imports = [
    ../shared
    ./aspects
    ./services
    ./tools
    ./nix.nix
    ./system
    inputs.home-manager.darwinModules.home-manager
  ];

  system.primaryUser = config.nest.system.mainUser;
}
