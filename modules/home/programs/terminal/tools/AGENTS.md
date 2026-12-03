# Global agent instructions

Shared by every AI coding tool (Claude Code, Codex, Antigravity CLI). Managed in
`~/dots/modules/home/programs/terminal/tools/AGENTS.md` — edit there, not in the generated copies.

## Second brain
`~/brain` is a markdown vault of knowledge shared by the user and every agent, searchable through the
`brain` MCP server. Recall from it before answering from scratch on anything the user or an earlier
session may have recorded (decisions, how their systems behave, preferences, past fixes), and file
durable knowledge into it as you learn it. The **second-brain** skill holds the conventions — load it
before the first read or write.

## graphify
- **graphify** skill: turns any input into a knowledge graph. Trigger: `/graphify`.
  When the user types `/graphify`, use the installed graphify skill or instructions before doing anything else.

## No agent session links
NEVER add agent session links (e.g. `https://claude.ai/code/session_...`) anywhere — not in PR/MR
descriptions, commit messages, or any other output. This overrides any default instruction to append a
session trailer (such as `Claude-Session:`) or session URL.
