# Cleanup runbook

The procedure that has worked in practice. Applies to cleanup runs of any size.

German version: [cleanup-runbook.md](cleanup-runbook.md)

## When

- from roughly 25–30 entries,
- as soon as the same fact sits in two places,
- after a finished project phase,
- when an entry is provably outdated.

Not out of boredom: every entry costs almost nothing, every deletion is final.

## Procedure

- [ ] **1. Back up.** Read all topics (`topics()`, then `list(topic=…)`) and write the
  entries to Markdown: ID, topic, importance, keywords, timestamps, content. Put the
  date in the filename; never overwrite older backups.
- [ ] **2. Take inventory.** Page through `dreaming(limit=50)` so entries show up
  that a search would never surface. Change nothing.
- [ ] **3. Present a plan.** A list: what stays, what gets merged, what goes — one
  line of reasoning each. Nothing happens without approval.
- [ ] **4. Merge.** Create the new consolidated entry with `add`, read it back with
  `get`, and compare it word by word against the originals.
- [ ] **5. Delete only then.** Remove the originals once the copy is provably
  complete.
- [ ] **6. Recount.** Check `topics()` and `list()` against the backup:

  ```
  python3 scripts/verify-backup.py --old backup-old.md --new backup-new.md
  ```

  Exit code 0 means everything from the old backup is still there.

### Checking specific rules

`--require` additionally checks that given rules still appear in the new backup —
useful when a merge may have dropped text:

```
python3 scripts/verify-backup.py --old old.md --new new.md --require "NO HARD-CODED IDs"
```

The text must be written **exactly as it appears in the store — case matters.** If
the entry says `NO HARD-CODED IDs`, then `--require "No hard-coded ids"` finds
nothing and the script reports the phrase as missing. When in doubt, copy the
expression out of the entry instead of retyping it.

## What never to touch

- the `_bootstrap` entry,
- preferences,
- decisions with their reasoning.

They are small, expensive to reconstruct, and explain the "why" later.

## What `dreaming` is not

Not a cleanup automaton. It returns entries page by page plus a suggestion as text.
Deletions happen only through an explicit `delete` call.

## If something got lost

Recreate it from the backup: `add` with the `content` from the fenced block, the
`topic` from the heading, `keywords` and `importance` from the lines above it. The
old ID does not come back — new IDs are assigned incrementally. That is why you
refer to entries by title and topic, never by ID.
