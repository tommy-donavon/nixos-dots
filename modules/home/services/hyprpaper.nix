{
  lib,
  config,
  pkgs,
  ...
}:
let
  inherit (lib) mkIf;

  cond = pkgs.stdenv.hostPlatform.isLinux && config.nest.programs.wms.hyprland.enable;
in
{

  config = mkIf cond {
    services.hyprpaper = {
      enable = true;
      settings.ipc = false;
    };
  };
}
