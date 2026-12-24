# Quickstart

Goal: a memory that survives the session start, in about ten minutes.

## Prerequisites

- The MCP server `memory` is running and reachable. Its tools: `add`, `update`,
  `delete`, `get`, `list`, `search`, `topics`, `dreaming`.
- A project with an `AGENTS.md` (for code sessions).

## 1. Create the bootstrap entry

Take the text from [`bootstrap/bootstrap.md`](../bootstrap/bootstrap.md) and
store it:

```
add(
  topic="_bootstrap",
  importance=5,
  keywords="bootstrap, rules, session-start",
  content=<content from bootstrap/bootstrap.md>
)
```

Important: `importance` 5 only for this one entry. Everything else is lower.

## 2. Create the preferences entry

Language, tone and how commits and pushes are handled belong here — and only here:

```
add(
  topic="preferences",
  importance=4,
  keywords="language, tone, commit, push",
  content="Answer in English, no jargon.\nCode changes: commit and push only on explicit instruction."
)
```

## 3. Store the skill

Use the wording from
[`skill/memory-bootstrap.md`](../skill/memory-bootstrap.md) as an
account-wide skill. That triggers the session start in every chat, not just this
project. Store it once — a second active copy runs the session start twice and
lets the rules drift apart.

## 4. Extend AGENTS.md

Paste the section from
[`agents-md/memory.md`](../agents-md/memory.md) into the project's
`AGENTS.md`. It adds two things the skill cannot: repository precedence and
behaviour when the server is not running.

## 5. Test

Three calls, three expectations:

| Call | Expectation |
|---|---|
| `list(topic="_bootstrap", limit=1)` | exactly one entry with rules and start order |
| `list(topic="preferences")` | the preferences entry |
| `topics()` | contains the topics you created |

If the first call returns nothing, step 1 did not land. An empty topic is not an
error — a topic exists only once its first entry does.

## 6. Create a backup

Dump all entries to Markdown, format as in
[`examples/example-store.md`](../examples/example-store.md). From then
on every deletion can be reconstructed. Verify with:

```
python3 scripts/verify-backup.py --old <old-backup.md> --new <new-backup.md>
```

### About `--require`

Optionally you can check that specific rules still appear in the new backup:

```
python3 scripts/verify-backup.py --old old.md --new new.md --require "NO HARD-CODED IDs"
```

The text must be written **exactly as it appears in the store — case matters.** If
the entry says `NO HARD-CODED IDs`, then `--require "No hard-coded ids"` finds
nothing and the script reports the phrase as missing. When in doubt, copy the
expression out of the entry instead of retyping it.

## Order that works

Bootstrap → preferences → skill → `AGENTS.md` → test → backup. Starting with the
skill leaves the first start nothing to read; starting with the backup backs up an
empty store.

If something gets stuck: read [Anti-Patterns](anti-patterns.md) — the failures we
made ourselves are in there.
