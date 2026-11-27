# Anti-patterns

Failures that showed up in practice — each with symptom, cause and fix.

## 1. The store as a chat log

**Symptom:** After two weeks there are 80 entries and search returns noise.

**Cause:** Intermediate steps, error messages and "done that" get stored too.

**Fix:** Durable facts only: preferences, decisions with reasoning, project facts,
recurring procedures. Everything else belongs in the chat, not the store.

## 2. Hard-coded IDs in the bootstrap or a project file

**Symptom:** The bootstrap refers to "ID 3" for preferences, but something else
sits there now.

**Cause:** IDs are assigned incrementally, and on one machine several sessions
write to the same store. A written-down map is wrong within minutes.

**Fix:** Always resolve through `topics()` and `list(topic=…)`, single entries
through `get(id)`. Refer to entries by their title, not their number.

## 3. A bootstrap that explains everything

**Symptom:** The session start costs 800 words of context before the first task
begins.

**Cause:** Every detailed rule lives in the bootstrap because it "fits there too".

**Fix:** The bootstrap holds only what starting needs: identity, start order,
working rules, a pointer. Importance scale, duplicate behaviour and maintenance
notes belong in their own topic and are loaded on demand.

## 4. Deleting without a backup

**Symptom:** After a cleanup run an entry that mattered is gone.

**Cause:** The store has neither a trash bin nor an undo. `delete` is final.

**Fix:** Before every cleanup, dump all entries to Markdown and check them with
`scripts/verify-backup.py`. Merge first, verify the copy, delete last — never the
other way round.

## 5. Several words in `search`

**Symptom:** `search(query="backup cleanup trash")` returns nothing although all
three words appear in the entry.

**Cause:** `search` matches contiguous strings, not sets of words.

**Fix:** One distinctive term per query, ideally one of the stored `keywords`. To
see a topic's contents, use `list(topic=…)` instead.

## 6. Duplicates across topics

**Symptom:** The same fact sits in `tech` and in `project-x`, and the two drift
apart later.

**Cause:** `add` only detects duplicates within the same topic.

**Fix:** `search()` with one keyword before creating an entry. One fact, one place.

## 7. `update` without a preceding `get`

**Symptom:** A concurrent session changed the entry; your own `update` overwrites
that change.

**Cause:** `update` replaces the whole content without a version check.

**Fix:** Read the entry with `get(id)` before `update` and `delete`. If it differs
from what you expect: adopt the newer state or ask.

## 8. Topics created in advance

**Symptom:** `topics()` lists ten topics, six of them empty.

**Cause:** Structure was created before content.

**Fix:** A topic appears with its first entry. If a procedure mentions a topic that
does not exist: skip it, do not create it.
