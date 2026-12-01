{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf mkMerge;

  cfg = config.nest.programs.terminal.tools.podman;
in
{
  options.nest.programs.terminal.tools.podman = {
    enable = mkEnableOption "podman";
  };

  config = mkIf cfg.enable (mkMerge [
    # Installs pkgs.podman (containers.conf/registries.conf/storage.conf managed by HM)
    { services.podman.enable = true; }

    # macOS: containers are Linux, so run them in a podman machine VM.
    # HM auto-creates the machine (activation) + a launchd watchdog to keep it up.
    (mkIf pkgs.stdenv.hostPlatform.isDarwin {
      services.podman = {
        useDefaultMachine = false; # define our own so it isn't overridden by the default
        machines."podman-machine-default" = {
          cpus = 4;
          memory = 8192; # MB
          diskSize = 100; # GB
          autoStart = true;
          volumes = [
            "/Users:/Users"
            "/private:/private"
            "/var/folders:/var/folders"
          ];
        };
      };
    })
  ]);
}
