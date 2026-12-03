# Vendor-neutral AI tooling: one definition of MCP servers, skills and global
# instructions, consumed by claude.nix, codex.nix and antigravity.nix.
{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  inherit (lib)
    mkEnableOption
    mkIf
    mkOption
    types
    ;
  inherit (inputs) claude-agents superpowers;

  cfg = config.nest.programs.terminal.tools.ai;

  # VoltAgent prompts: subagents for Claude, skills for everyone else
  voltAgents = [
    {
      name = "fullstack-developer";
      category = "01-core-development";
      description = "Use for end-to-end features spanning database, API, and frontend layers.";
    }
    {
      name = "golang-pro";
      category = "02-language-specialists";
      description = "Use for Go development, debugging, review, and performance work.";
    }
    {
      name = "node-specialist";
      category = "02-language-specialists";
      description = "Use for Node.js backend, tooling, and runtime work.";
    }
    {
      name = "typescript-pro";
      category = "02-language-specialists";
      description = "Use for TypeScript development, type design, and code review.";
    }
    {
      name = "devops-engineer";
      category = "03-infrastructure";
      description = "Use for CI/CD, deployment automation, and operational reliability.";
    }
    {
      name = "platform-engineer";
      category = "03-infrastructure";
      description = "Use for internal platforms, developer tooling, and infrastructure design.";
    }
    {
      name = "terraform-engineer";
      category = "03-infrastructure";
      description = "Use for Terraform infrastructure-as-code design, changes, and review.";
    }
    {
      name = "code-reviewer";
      category = "04-quality-security";
      description = "Use for focused code review, correctness checks, and maintainability feedback.";
    }
    {
      name = "security-auditor";
      category = "04-quality-security";
      description = "Use for application security reviews, threat analysis, and remediation guidance.";
    }
  ];

  readAgent =
    { name, category, ... }: builtins.readFile "${claude-agents}/categories/${category}/${name}.md";

  # strip the leading frontmatter block only, so a later `---` in the body survives
  agentBody =
    text:
    let
      sep = "\n---\n";
      parts = lib.splitString sep (lib.removePrefix "---\n" text);
    in
    if !(lib.hasPrefix "---\n" text) || builtins.length parts < 2 then
      text
    else
      lib.concatStringsSep sep (builtins.tail parts);

  voltSkill = agent: ''
    ---
    name: ${agent.name}
    description: ${agent.description}
    ---
    ${agentBody (readAgent agent)}
  '';

  superpowersSkills =
    builtins.readDir "${superpowers}/skills"
    |> lib.filterAttrs (_: type: type == "directory")
    |> lib.mapAttrs (name: _: "${superpowers}/skills/${name}");

  # GitHub MCP reuses the `gh` login so no token lands in the Nix store
  githubMcp = pkgs.writeShellApplication {
    name = "github-mcp";
    runtimeInputs = [
      pkgs.gh
      pkgs.unstable.github-mcp-server
    ];
    text = ''
      GITHUB_PERSONAL_ACCESS_TOKEN="$(gh auth token)"
      export GITHUB_PERSONAL_ACCESS_TOKEN
      exec github-mcp-server stdio "$@"
    '';
  };
in
{
  options.nest.programs.terminal.tools.ai = {
    enable = mkEnableOption "shared AI tooling (MCP servers, skills, instructions)";

    agents = mkOption {
      type = types.attrsOf types.lines;
      readOnly = true;
      default = lib.listToAttrs (map (a: lib.nameValuePair a.name (readAgent a)) voltAgents);
      description = "Subagent definitions (Claude-style markdown).";
    };

    skills = mkOption {
      type = types.attrsOf (types.either types.lines types.path);
      description = "Agent skills (SKILL.md content or skill directories) shared by every tool.";
    };

    ownSkills = mkOption {
      type = types.attrsOf (types.either types.lines types.path);
      default = { };
      description = "Skills authored in this repo. Part of `skills`; also what Claude gets directly, since its other shared skills arrive through plugins.";
    };

    context = mkOption {
      type = types.path;
      readOnly = true;
      default = ./AGENTS.md;
      description = "Global instructions file shared by every tool.";
    };
  };

  config = mkIf cfg.enable {
    # set here rather than as an option default so other modules can add skills
    nest.programs.terminal.tools.ai = {
      ownSkills = {
        handoff = ./team/handoff;
        orchestrate = ./team/orchestrate;
      };
      skills =
        superpowersSkills
        // lib.listToAttrs (map (a: lib.nameValuePair a.name (voltSkill a)) voltAgents)
        // cfg.ownSkills;
    };

    programs.mcp = {
      enable = true;
      servers = {
        context7.url = "https://mcp.context7.com/mcp";
        github.command = lib.getExe githubMcp;
        playwright-mcp.command = lib.getExe pkgs.unstable.playwright-mcp;
      };
    };
  };
}
