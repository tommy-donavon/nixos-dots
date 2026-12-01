{
  config,
  lib,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf;

  cfg = config.nest.darwin.performance;
in
{
  options.nest.darwin.performance = {
    enable = mkEnableOption "macOS performance tweaks";
  };

  config = mkIf cfg.enable {
    system.defaults = {
      NSGlobalDomain = {
        NSAutomaticWindowAnimationsEnabled = false;
        NSWindowResizeTime = 0.001;
        NSDocumentSaveNewDocumentsToCloud = false;
        NSNavPanelExpandedStateForSaveMode = true;
        NSNavPanelExpandedStateForSaveMode2 = true;
      };
      dock = {
        autohide-delay = 0.0;
        autohide-time-modifier = 0.2;
        expose-animation-duration = 0.1;
        launchanim = false;
        mineffect = "scale";
        show-recents = false;
        mru-spaces = false;
      };
    };

    # periodic hard-linking via launchd; auto-optimise-store stays off on darwin
    # because it can corrupt the store under concurrent builds
    nix.optimise.automatic = true;
  };
}
