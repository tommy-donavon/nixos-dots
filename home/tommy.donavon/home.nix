{ pkgs, ... }:
{
  home.packages = with pkgs; [
    opencode
    code-cursor
    go
    glab
    gnupg
  ];
}
