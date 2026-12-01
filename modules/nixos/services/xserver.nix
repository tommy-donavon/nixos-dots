{
  config,
  lib,

  ...
}:
let
  inherit (lib)
    mkEnableOption
    mkIf
    ;

  cfg = config.nest.services.xserver;
in
{
  options.nest.services.xserver = {
    enable = mkEnableOption "xserver";
  };

  config = mkIf cfg.enable {
    services.xserver = {
      videoDrivers = [ "nvidia" ];

      desktopManager.xterm.enable = false;
    };
  };
}
