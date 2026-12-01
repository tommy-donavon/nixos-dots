{
  config,
  lib,
  self,
  inputs',
  ...
}:
let
  inherit (lib)
    mkEnableOption
    mkIf
    mkAfter
    optionalString
    ;
  inherit (self.lib.module) mkOpt;

  cfg = config.nest.programs.terminal.tools.workmux;
in
{
  options.nest.programs.terminal.tools.workmux = {
    enable = mkEnableOption "workmux";
    sandbox = {
      enable = mkEnableOption "running workmux agents inside a container sandbox";
      runtime =
        mkOpt lib.types.str "podman"
          "Container runtime for the sandbox (podman/docker/apple-container).";
    };
  };

  config = mkIf cfg.enable {
    home.packages = [ inputs'.workmux.packages.default ];

    # Global defaults; per-project overrides go in a repo's .workmux.yaml
    xdg.configFile."workmux/config.yaml".text = ''
      mode: window
      agent: codex
      merge_strategy: rebase
      nerdfont: true
      panes:
        - command: <agent>
          name: agent
          focus: true
        - split: horizontal
          size: 15
    ''
    + optionalString cfg.sandbox.enable ''
      sandbox:
        enabled: true
        container:
          runtime: ${cfg.sandbox.runtime}
    '';

    # Consistent with the existing tm* alias family
    programs.zsh.shellAliases = {
      wm = "workmux";
      wma = "workmux add";
      wmm = "workmux merge";
      wml = "workmux list";
      wmd = "workmux dashboard";
      wmr = "workmux remove";
    };

    # prefix + W -> dashboard in a popup (merges into tmux.nix extraConfig)
    programs.tmux.extraConfig = mkAfter ''
      bind-key W display-popup -E -w 90% -h 90% "workmux dashboard"
    '';
  };
}
