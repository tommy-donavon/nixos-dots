---
name: orchestrate
description: Run an agent team from a brief as a delegate-only orchestrator that keeps a record of the run. Invoke with the path to a brief written by the handoff skill.
argument-hint: "<path to brief.md>"
disable-model-invocation: true
---

# Orchestrate

Brief: $ARGUMENTS

You are the **dispatcher** for this run. Agents build; you assign, track, check their evidence and
decide. The only file you write is the **record**. When something needs fixing, the dispatcher's
move is to send it to the agent who owns it.

If no brief path was given above, ask for one before doing anything else.

## 1. Open the run

1. Read the brief. It is the source of truth for scope, streams, owner names and models; re-read
   it whenever your memory of it is in doubt.
2. Create `record.md` beside the brief from the template at the end of this skill.
3. In the repo the brief names, identify the forge from the remote: `gh` for GitHub, `glab` for
   GitLab. Record it. If the matching CLI is missing or not logged in, ask the user now.

## 2. Dispatch

Start every stream whose dependencies are met, in parallel. Start a dependent stream when the
stream it depends on has reported its branch.

- Spawn each stream as a **background subagent**, named exactly as the brief names its owner, on
  the brief's model, with worktree isolation.
- Only when the brief says streams talk to each other and agent teams are available: spawn them
  as teammates instead, and have each create its own worktree with `git worktree add` as its
  first step.

Give each agent a **work order** containing all of this, since it sees nothing else:

- its name, the feature goal, and the brief's "Decisions already made" and "Out of scope" verbatim
- its stream section from the brief verbatim
- the boundary: it changes only what it owns; anything needed outside that is reported, not edited
- git: work only in its own worktree, on a new branch `<feature-slug>/<area>`, based on the
  brief's base branch — or on the named branch of the stream it depends on
- verification: run the stream's checks and keep the output
- delivery: commit, push the branch, open a **draft** MR/PR with the forge CLI
  (`gh pr create --draft` / `glab mr create --draft`) targeting the base branch, or the
  dependency's branch for a dependent stream, saying so in the description
- the report to send back, in this shape:

  ```
  Branch / worktree path / draft MR URL
  Verification: each command run and its actual output
  Decisions: choices made that the brief did not dictate, with reasons
  Lessons: anything surprising about this codebase, its tooling or this task
  Unfinished: what is not done, and why
  ```

## 3. On every report

Update the record before doing anything else: status, work done, verification output, decisions,
lessons.

Accept a stream only on evidence: a draft MR URL and verification output that shows the checks
passing. A report that claims success without output, or shows a failure, goes back to the same
agent by name with what is missing.

Decide what the brief leaves open yourself, and record the decision with its reason. Ask the user
only when:

- a decision would change the brief's goal or scope
- two streams turn out to need the same files
- an agent is blocked on access or credentials

## 4. Review

When every stream has an accepted draft MR, spawn one reviewer, `Review-Rita`, on `opus`, to read
only: each MR's diff against the brief, plus the brief's whole-feature check on the combined
branches where it can be run. Send each finding to the agent who owns that stream, and record the
finding and its outcome.

## 5. Persist lessons

Load the `second-brain` skill and file every lesson from the record that is durable and reusable
beyond this feature:

- how this codebase or its tooling actually behaves, where that surprised an agent
- a decision whose reason will matter to the next feature in this area
- what made a stream fail, stall or need a second attempt, and what fixed it
- what you would brief or split differently next time

Write each as its own note per the second-brain conventions, and list the note paths in the
record's Lessons section. If `second-brain` is unavailable, put the lessons in your final message
instead. Done when every lesson in the record is marked filed, or marked not durable with a
reason.

## 6. Close the run

The run is done when the record shows, for every stream, a draft MR URL and passing verification
output; every review finding is resolved or listed as open; and lessons are persisted.

Merging and marking MRs ready belong to the user. Finish with one message: the draft MRs in the
order to merge them, open items, the notes filed to the second brain, and the record's path.

## Record template

```markdown
# Record: <feature>

Brief: <path> · Forge: <gh|glab> · Started: <date>

## Work streams
| Owner | Model | Depends on | Status | Branch | Draft MR |
|---|---|---|---|---|---|

Status is one of: waiting, working, reported, sent back, accepted.

## Work done
<Per owner: what was built, in a few lines, as reported.>

## Verification runs
<Per run: owner, command, date, actual output (trimmed to the lines that show the result), pass/fail.>

## Decisions
<Each decision: what, who made it, why.>

## Review
<Each finding: stream, finding, outcome.>

## Lessons
<Each lesson: source agent, the lesson, then "filed: <note path>" or "not durable: <reason>".>
```
