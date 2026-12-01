{
  lib,
  config,
  ...
}:

let
  inherit (lib) mkEnableOption mkIf;
  cfg = config.nest.system.networking;

in
{
  options.nest.system.networking = {
    enable = mkEnableOption "networking";
  };

  config = mkIf cfg.enable {
    networking = {
      wireless.iwd.enable = true;
      networkmanager = {
        enable = true;
        wifi.powersave = false;
        # 26.05: the default wpa_supplicant backend enables networking.wireless,
        # which conflicts with iwd
        wifi.backend = "iwd";
      };
    };
  };
}
