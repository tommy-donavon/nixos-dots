{
  config,
  lib,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf;
  cfg = config.nest.programs.terminal.tools.claude;
  ai = config.nest.programs.terminal.tools.ai;
in
{
  options.nest.programs.terminal.tools.claude = {
    enable = mkEnableOption "claude";
  };

  config = mkIf cfg.enable {
    nest.programs.terminal.tools.ai.enable = true;

    programs.claude-code = {
      enable = true;

      # shared MCP servers (programs.mcp), instructions and subagents from ai.nix
      enableMcpIntegration = true;
      inherit (ai) context;
      inherit (ai) agents;

      settings = {
        skipAllowlistPrompt = true;
        skipAutoPermissionPrompt = true;
        cleanupPeriodDays = 20;
        includeCoAuthoredBy = false;
        model = "opus";
        theme = "dark";
        verbose = false;

        enabledPlugins = {
          "clangd-lsp@claude-plugins-official" = true;
          "claude-code-setup@claude-plugins-official" = true;
          "claude-md-management@claude-plugins-official" = true;
          "code-simplifier@claude-plugins-official" = true;
          "commit-commands@claude-plugins-official" = true;
          "frontend-design@claude-plugins-official" = true;
          "github@claude-plugins-official" = false; # provided by programs.mcp
          "gopls-lsp@claude-plugins-official" = true;
          "jdtls-lsp@claude-plugins-official" = true;
          "kotlin-lsp@claude-plugins-official" = true;
          "lua-lsp@claude-plugins-official" = true;
          "mattpocock-skills@claude-plugins-official" = true;
          "php-lsp@claude-plugins-official" = true;
          "playwright@claude-plugins-official" = false; # provided by programs.mcp
          "plugin-dev@claude-plugins-official" = false;
          "pr-review-toolkit@claude-plugins-official" = true;
          "ruby-lsp@claude-plugins-official" = true;
          "rust-analyzer-lsp@claude-plugins-official" = true;
          "security-guidance@claude-plugins-official" = true;
          "skill-creator@claude-plugins-official" = false;
          "superpowers@claude-plugins-official" = true;
          "typescript-lsp@claude-plugins-official" = true;
        };
      };
    };
  };
}
