{ self, modulesPath, ... }:
let
  inherit (self.lib.module) enabled;
in
{
  # upstream replacement for nixos-generators' qcow-efi format (qcow2 + EFI)
  imports = [ "${modulesPath}/virtualisation/disk-image.nix" ];

  nest = {
    system = {
      mainUser = "vm";
      users = [ "vm" ];
    };
    aspects = {
      gnome = enabled;
      vm = enabled;
    };
  };

  system.stateVersion = "26.05";
}
