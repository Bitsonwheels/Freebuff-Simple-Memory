# Memory guide (topic `tech`)

Importance 4. Details the bootstrap points to.

```text
MEMORY GUIDE — details behind the bootstrap. The bootstrap holds rules and session start only.

WHAT TO STORE
- Durable: preferences, project facts, decisions made, recurring procedures.
- Not: small talk, intermediate steps, transient errors, open TODOs, and nothing already covered by AGENTS.md or the repo.

TOPICS
- Base: _bootstrap (rules), preferences (language, tone, commits), tech, decisions.
- One topic per project: project-<name>, no shared bucket.
- A topic appears with its first entry and disappears when empty. Never create it in advance.

SHAPE OF AN ENTRY
- One entry = one thought, with keywords you would search for later.
- Importance: 5 critical (core rules only), 4 active project or decision, 3 finished but worth knowing, 2 side note, 1 cleanup candidate.
- Search: ONE distinctive term per query. Several words together usually return nothing, because only contiguous strings match.

MAINTENANCE
- Corrections: update or delete the existing entry, never add a second next to it.
- add only detects duplicates within the same topic; the same fact can exist in two topics.
- Renaming a topic works as a copy: add under the new topic, verify with get, then delete the old entry.
- dreaming(limit, offset) is a paged read with a cleanup suggestion, not an automation. Show suggestions first, then act.

NO HARD-CODED IDs
Do not put IDs in the bootstrap or in project files: several sessions on one machine write to the same store, so topics and IDs change. Always resolve through topics() and list(topic=...), single entries with get(id).

CONCURRENT SESSIONS
- Before update or delete: read the entry with get(id) and check it still matches what you intend to change.
- Do not overwrite changes made elsewhere — adopt the newer state or ask.
```
