{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf;

  cfg = config.nest.programs.terminal.tools.antigravity;
  ai = config.nest.programs.terminal.tools.ai;

  # HM 26.05's enableMcpIntegration renames url -> serverUrl before inferring
  # the transport (remote servers end up as stdio with command = null), so map
  # programs.mcp.servers into Antigravity's format here instead.
  mcpServers = lib.mapAttrs (
    _: server:
    if (server.url or null) != null then
      {
        serverUrl = server.url;
      }
      // lib.optionalAttrs ((server.headers or { }) != { }) { inherit (server) headers; }
    else
      {
        inherit (server) command;
      }
      // lib.optionalAttrs ((server.args or [ ]) != [ ]) { inherit (server) args; }
      // lib.optionalAttrs ((server.env or { }) != { }) { inherit (server) env; }
  ) config.programs.mcp.servers;
in
{
  options.nest.programs.terminal.tools.antigravity = {
    enable = mkEnableOption "antigravity (gemini) cli";
  };

  config = mkIf cfg.enable {
    nest.programs.terminal.tools.ai.enable = true;

    programs.antigravity-cli = {
      enable = true;
      # only packaged in unstable
      package = pkgs.unstable.antigravity-cli;
      inherit mcpServers;
      context.AGENTS = ai.context;
      inherit (ai) skills;
      settings.context.fileName = [
        "AGENTS.md"
        "GEMINI.md"
      ];
    };
  };
}
