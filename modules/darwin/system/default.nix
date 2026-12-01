{ lib, ... }:
let
  inherit (lib) mkDefault;
in
{
  imports = [
    ./performance.nix
    ./security.nix
  ];

  # baseline for every darwin host; hosts opt out per setting
  nest.darwin = {
    performance.enable = mkDefault true;
    security.enable = mkDefault true;
  };
}
