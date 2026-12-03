---
name: handoff
description: Turn an approved plan into a brief for an agent team. Use when the user wants a plan handed off, asks for the implementation plan as a prompt for an agent team or orchestrator, or wants implementation delegated instead of done in this session.
argument-hint: "[feature-slug]"
---

# Handoff

Write the **brief**: the one file a fresh orchestrator session and its agents need to build this
plan without seeing this conversation. You write the brief and nothing else; implementation
belongs to the team.

The fixed rules of a run (delegate-only, the record, draft MRs, review) live in the `orchestrate`
skill. The brief carries only what is specific to this feature.

## Steps

1. **Find the plan.** Use the plan approved in this conversation or the plan file the user names.
   With no approved plan, say so and stop.

2. **Cut the work into streams.** A stream is one agent's whole job, ending in one draft MR.
   - Every file or directory has at most one owning stream. Where two pieces of work touch the
     same files, they are one stream, or one depends on the other.
   - Prefer 2–5 streams. One stream is a valid answer for a small plan.
   - A stream depends on another only when it needs that stream's code to exist first.
   Done when every item in the plan belongs to exactly one stream or is listed as out of scope.

3. **Name each owner** `<Area>-<Name>`: the area the stream owns, then a short alliterative first
   name — `Ledger-Lucy` for billing, `Schema-Sam` for migrations, `Docs-Dana`. The area word is
   what makes the name useful; someone reading only the name knows what that agent is responsible
   for.

4. **Assign a model** to each stream, with a one-line reason:

   | Model | Use for |
   |---|---|
   | `haiku` | mechanical edits: renames, config, boilerplate, applying a known pattern |
   | `sonnet` | ordinary implementation with a clear spec |
   | `opus` | subtle or cross-cutting work: concurrency, migrations, security, public interfaces |
   | `fable` | only a stream you flag as hard or ambiguous, where the approach itself is uncertain |

5. **State verification** for each stream as exact commands, taken from the repo (CI config,
   `justfile`, `package.json`, `Makefile`). Where no command covers the change, state the
   behaviour to demonstrate and how to observe it. Done when each stream has a check whose
   output would prove it works.

6. **Write the brief** to
   `~/.local/state/agent-runs/<repo-name>/<feature-slug>/brief.md` using the template below.
   The orchestrator and agents see only this file: copy in every decision, constraint and
   rejected alternative from planning that an implementer could trip over, with paths relative
   to the repo root.

7. **Reply** with the brief's path, a table of streams (owner, model, depends on), and the start
   line for a fresh session:

   ```
   /orchestrate ~/.local/state/agent-runs/<repo-name>/<feature-slug>/brief.md
   ```

## Brief template

```markdown
# Brief: <feature>

- Repo: <absolute path>
- Base branch: <branch the work starts from>
- Streams talk to each other: <no | yes — why>

## Goal
<What exists when this is done, and why it is wanted.>

## Out of scope
<What the team leaves alone.>

## Decisions already made
<Decisions and constraints from planning, each with its reason. Rejected approaches, so nobody re-proposes them.>

## Streams

### <Area>-<Name>
- Model: <haiku|sonnet|opus|fable> — <reason>
- Owns: <files / directories>
- Depends on: <owner name | none>
- Work: <what to build, specific enough to start without questions>
- Verified when: <exact commands, or behaviour to demonstrate>

## Whole-feature check
<Commands or behaviour that prove the streams work together, for the reviewer.>
```
