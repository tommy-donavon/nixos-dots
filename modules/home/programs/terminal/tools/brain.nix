# Second brain: a markdown vault shared by me (Obsidian) and every AI tool.
# Nix only bootstraps it — seeds the vault once, runs the search index, and
# points the tools at both. Vault contents are never touched after seeding.
{
  config,
  lib,
  pkgs,
  inputs',
  ...
}:
let
  inherit (lib)
    mkEnableOption
    mkIf
    mkOption
    types
    ;

  cfg = config.nest.programs.terminal.tools.brain;

  qmd = inputs'.qmd.packages.default;
  port = 8181;
  logDir = "${config.home.homeDirectory}/Library/Logs";

  # inline string (not a derivation) so Home Manager needs no build to place it
  skill = builtins.replaceStrings [ "@brainPath@" ] [ cfg.path ] (
    builtins.readFile ./brain/skill/SKILL.md
  );

  # qmd never re-indexes on its own
  reindex = pkgs.writeShellScript "qmd-reindex" ''
    ${lib.getExe qmd} update && ${lib.getExe qmd} embed
  '';

  qmdConfig = (pkgs.formats.yaml { }).generate "qmd-index.yml" {
    global_context = "Second brain: notes written by the user and their AI agents.";
    editor_uri = "obsidian://open?path={path}";
    collections.brain = {
      inherit (cfg) path;
      pattern = "**/*.md";
      ignore = [
        ".obsidian/**"
        ".trash/**"
      ];
      context."/" = "Durable knowledge: decisions, how systems behave, fixes, preferences.";
    };
  };
  qmdConfigDir = "${config.xdg.configHome}/qmd";

  git = lib.getExe pkgs.git;
  vault = lib.escapeShellArg cfg.path;
in
{
  options.nest.programs.terminal.tools.brain = {
    enable = mkEnableOption "second brain (shared markdown vault + local search for AI tools)";

    path = mkOption {
      type = types.str;
      default = "${config.home.homeDirectory}/brain";
      description = "Location of the vault. Seeded once if missing, never modified afterwards. AGENTS.md names the default; update it if this changes.";
    };
  };

  config = mkIf cfg.enable {
    nest.programs.terminal.tools.ai = {
      enable = true;
      ownSkills.second-brain = skill;
    };

    programs.mcp.servers.brain.url = "http://localhost:${toString port}/mcp";

    home.packages = [ qmd ];

    launchd.agents = {
      # one shared server so the search models load once, not once per tool
      qmd-mcp = {
        enable = true;
        config = {
          ProgramArguments = [
            (lib.getExe qmd)
            "mcp"
            "--http"
            "--port"
            (toString port)
          ];
          KeepAlive = true;
          RunAtLoad = true;
          ProcessType = "Background";
          StandardOutPath = "${logDir}/qmd-mcp.log";
          StandardErrorPath = "${logDir}/qmd-mcp.log";
        };
      };

      qmd-index = {
        enable = true;
        config = {
          ProgramArguments = [ "${reindex}" ];
          StartInterval = 900;
          RunAtLoad = true;
          ProcessType = "Background";
          StandardOutPath = "${logDir}/qmd-index.log";
          StandardErrorPath = "${logDir}/qmd-index.log";
        };
      };
    };

    # Copied, not symlinked: qmd records its models in index.yml and keeps a
    # lock database beside it, so a store symlink makes every command fail.
    home.activation.seedQmdConfig = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      run mkdir -p ${lib.escapeShellArg qmdConfigDir}
      run ${pkgs.coreutils}/bin/install -m 644 ${qmdConfig} ${lib.escapeShellArg "${qmdConfigDir}/index.yml"}
    '';

    home.activation.seedBrain = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      if [ ! -e ${vault} ]; then
        run cp -R ${./brain/skeleton} ${vault}
        run chmod -R u+w ${vault}
        run ${git} -C ${vault} init --quiet --initial-branch=main
        run ${git} -C ${vault} add --all
        run ${git} -C ${vault} -c commit.gpgsign=false commit --quiet --message "chore: seed second brain"
      fi
    '';
  };
}
