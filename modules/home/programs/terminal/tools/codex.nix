{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf;
  cfg = config.nest.programs.terminal.tools.codex;
  ai = config.nest.programs.terminal.tools.ai;

  # Same transform HM's codex enableMcpIntegration uses, but routed through the
  # merge script below so config.toml stays writable.
  mcpServers = lib.mapAttrs (
    name: server:
    lib.hm.mcp.transformMcpServer {
      inherit server;
      exclude = [
        "headers"
        "type"
      ];
      extraTransforms = [
        (s: s // lib.optionalAttrs (s.headers or { } != { }) { http_headers = s.headers; })
        lib.hm.mcp.addType
        (lib.hm.mcp.wrapEnvFilesCommand { inherit pkgs name; })
      ];
    }
  ) config.programs.mcp.servers;

  settings = {
    hide_agent_reasoning = true;
    model_reasoning_effort = "high";
  }
  // lib.optionalAttrs (mcpServers != { }) { mcp_servers = mcpServers; };

  settingsFormat = pkgs.formats.toml { };
  settingsFile = settingsFormat.generate "codex-config" settings;

  python = pkgs.python3.withPackages (ps: [ ps.tomli-w ]);

  # Live file is the base, Nix-generated TOML overlays on top so managed keys
  # always win while Codex-written tables (projects, TUI NUX, etc.) survive.
  mergeScript = pkgs.writeText "merge-codex-config.py" ''
    import os
    import sys
    import tempfile
    import tomllib
    from pathlib import Path

    import tomli_w


    def deep_merge(base, overlay):
        if isinstance(base, dict) and isinstance(overlay, dict):
            out = dict(base)
            for key, value in overlay.items():
                out[key] = deep_merge(out[key], value) if key in out else value
            return out
        return overlay


    def load_toml(path):
        target = Path(path)
        if not target.exists():
            return {}
        with target.open("rb") as handle:
            return tomllib.load(handle)


    live_path = Path(sys.argv[1])
    static_path = Path(sys.argv[2])

    live = load_toml(live_path)
    static = load_toml(static_path)
    # Servers added by hand / `codex mcp add` survive, but a Nix-managed server
    # replaces its whole table so stale args/env can't mix with the new command.
    for name in static.get("mcp_servers", {}):
        live.get("mcp_servers", {}).pop(name, None)
    merged = deep_merge(live, static)

    live_path.parent.mkdir(parents=True, exist_ok=True)
    fd, tmp_path = tempfile.mkstemp(dir=live_path.parent, prefix=".config.toml.")
    try:
        with os.fdopen(fd, "wb") as handle:
            tomli_w.dump(merged, handle)
        os.chmod(tmp_path, 0o644)
        os.replace(tmp_path, live_path)
        os.chmod(live_path, 0o644)
    finally:
        if os.path.exists(tmp_path):
            os.unlink(tmp_path)
  '';

in
{
  options.nest.programs.terminal.tools.codex = {
    enable = mkEnableOption "codex";
  };

  config = mkIf cfg.enable {
    nest.programs.terminal.tools.ai.enable = true;

    programs.codex = {
      enable = true;

      # Do not set `settings`: Home Manager would symlink ~/.codex/config.toml
      # into the Nix store, and Codex's TUI config/batchWrite would fail.
      # Settings are merged into a writable file by seedCodexConfig below.

      # shared skills + instructions from ai.nix; MCP servers go through seedCodexConfig
      inherit (ai) skills context;
    };

    home.activation.seedCodexConfig = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      run mkdir -p "$HOME/.codex"
      run ${python.interpreter} ${mergeScript} "$HOME/.codex/config.toml" ${lib.escapeShellArg "${settingsFile}"}
    '';
  };
}
