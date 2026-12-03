{ self, inputs', ... }:
let
  inherit (self.lib.module) enabled;
in
{
  imports = [
    ./home.nix
  ];

  nest = {
    aspects = {
      common = enabled;
      development = {
        enable = true;
        opsEnable = true;
      };
    };
    languages = {
      ruby = enabled;
      node = enabled;
    };
    programs = {
      terminal = {
        editors.nvim.package = inputs'.lunavim.packages.default;
        tools = {
          claude = enabled;
          codex = enabled;
          antigravity = enabled;
          brain = enabled;
          podman = enabled;
        };
      };
      graphical.firefox.workEnable = true;

    };
    theme.theme = "rose-pine-moon";
  };
}
