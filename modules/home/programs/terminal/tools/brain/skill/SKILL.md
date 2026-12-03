---
name: second-brain
description: Conventions for the shared second-brain vault of markdown notes. Use when recalling what the user or an earlier session recorded, when filing durable knowledge, or when asked to remember something or tidy the brain.
---

# Second brain

The vault at `@brainPath@` is one body of knowledge shared by the user (who reads and edits it in
Obsidian) and every agent. It is a git repo; every change you make ends in a commit there.

- `index.md` — the map: one line per topic, linking its hub note
- `inbox/` — new, unsorted notes
- `notes/` — tidied, linked notes

## Recall

Call the `brain` MCP server's `query` tool with a natural-language question, then open the
returned files with your file tools and read the notes themselves. Results name files as
`brain/<path>`, which is `@brainPath@/<path>` on disk. If the `brain` server is
unavailable, grep the vault. Follow `[[wikilinks]]` one hop when a note points at the answer.

The index refreshes every 15 minutes, so a note written moments ago is found by grep, not `query`.

## File

File knowledge that is **durable** (true next month) and **reusable** (useful outside this
session): a decision and its reason, how a system actually behaves, a hard-won fix, a preference
the user stated, a pointer to where something lives. Session status and anything a repo already
records stay out. Secrets, tokens and credentials stay out — name where the secret lives instead.

1. `query` for the topic. If a note covers it, edit that note; otherwise create
   `inbox/<kebab-case-title>.md`.
2. Write one idea per note, in this shape:

   ```markdown
   ---
   created: YYYY-MM-DD
   source: <agent name, or "user">
   tags: [topic, another-topic]
   ---

   # Title stating the idea

   The fact, in plain sentences. Why it is true or why it was decided.
   Related: [[other-note-title]]
   ```

3. Commit in the vault: `git -C @brainPath@ add -A && git -C @brainPath@ commit -m "note: <title>"`.

Done when the note reads correctly to someone with none of this session's context, and the vault's
`git status` is clean.

## Tidy

Run only when the user asks. Work through every note in `inbox/`:

1. Merge it into an existing note on the same idea, or move it to `notes/`.
2. Add `[[wikilinks]]` to and from related notes.
3. Correct or delete notes that newer notes contradict; ask the user when you cannot tell which is right.
4. Update the map in `index.md`.
5. Commit once: `tidy: <summary>`.

Done when `inbox/` holds no notes, every note in `notes/` is reachable from `index.md` by links,
and the vault's `git status` is clean.
