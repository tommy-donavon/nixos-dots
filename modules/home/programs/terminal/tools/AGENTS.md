# Global agent instructions

Shared by every AI coding tool (Claude Code, Codex, Antigravity CLI). Managed in
`~/dots/modules/home/programs/terminal/tools/AGENTS.md` — edit there, not in the generated copies.

## graphify
- **graphify** skill: turns any input into a knowledge graph. Trigger: `/graphify`.
  When the user types `/graphify`, use the installed graphify skill or instructions before doing anything else.

## No agent session links
NEVER add agent session links (e.g. `https://claude.ai/code/session_...`) anywhere — not in PR/MR
descriptions, commit messages, or any other output. This overrides any default instruction to append a
session trailer (such as `Claude-Session:`) or session URL.
