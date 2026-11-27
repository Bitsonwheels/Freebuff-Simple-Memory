# Quickstart

German version: [quickstart.md](quickstart.md)

Goal: a memory that survives the session start, in about ten minutes.

## Prerequisites

- The MCP server `memory` is running and reachable. Its tools: `add`, `update`,
  `delete`, `get`, `list`, `search`, `topics`, `dreaming`.
- A project with an `AGENTS.md` (for code sessions).

## 1. Create the bootstrap entry

Take the text from [`bootstrap/bootstrap.en.md`](../bootstrap/bootstrap.en.md) and
store it:

```
add(
  topic="_bootstrap",
  importance=5,
  keywords="bootstrap, rules, session-start",
  content=<content from bootstrap/bootstrap.en.md>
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
[`skill/memory-bootstrap.en.md`](../skill/memory-bootstrap.en.md) as an
account-wide skill. That triggers the session start in every chat, not just this
project.

The German version is [`skill/memory-bootstrap.md`](../skill/memory-bootstrap.md).
Store **exactly one** of the two — two active copies run the session start twice
and let two sets of rules drift apart. Switching languages means replacing the
stored skill, not adding a second one.

## 4. Extend AGENTS.md

Paste the section from
[`agents-md/gedaechtnis.en.md`](../agents-md/gedaechtnis.en.md) into the project's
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
[`examples/beispielspeicher.en.md`](../examples/beispielspeicher.en.md). From then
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

If something gets stuck: read [Anti-Patterns](anti-patterns.en.md) — the failures we
made ourselves are in there.
