{
  config,
  lib,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf;

  cfg = config.nest.darwin.security;
in
{
  options.nest.darwin.security = {
    enable = mkEnableOption "macOS security baseline";
  };

  # Firewall, screensaver lock, guest account and FileVault are enforced by
  # JumpCloud MDM on these machines (see /Library/Managed Preferences), so only
  # settings outside those managed domains live here.
  config = mkIf cfg.enable {
    # Touch ID for sudo; reattach makes it work inside tmux
    security.pam.services.sudo_local = {
      touchIdAuth = true;
      reattach = true;
    };

    system.defaults = {
      # make disguised executables (foo.pdf.app) obvious
      NSGlobalDomain.AppleShowAllExtensions = true;
      finder.FXEnableExtensionChangeWarning = true;

      CustomUserPreferences = {
        "com.apple.AdLib".allowApplePersonalizedAdvertising = false;
        "com.apple.SoftwareUpdate" = {
          AutomaticCheckEnabled = true;
          AutomaticDownload = 1;
          CriticalUpdateInstall = 1;
        };
        "com.apple.desktopservices" = {
          DSDontWriteNetworkStores = true;
          DSDontWriteUSBStores = true;
        };
      };
    };
  };
}
