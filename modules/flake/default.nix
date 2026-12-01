{
  inputs,
  ...
}:
{
  imports = [
    ../../systems
    ./formatter.nix
    ./gnome-vm.nix
    ./lib
    ./shell.nix
    ./templates
  ];
  systems = import inputs.systems;

  perSystem =
    { system, ... }:
    {
      _module.args.pkgs = import inputs.nixpkgs {
        inherit system;
        config = {
          allowUnfree = true;
        };
        overlays = [
          (_: prev: {
            unstable = import inputs.unstable {
              inherit (prev.stdenv.hostPlatform) system;
              config.allowUnfree = true;
            };
          })
        ];
      };
      treefmt.flakeCheck = true;
    };
}
