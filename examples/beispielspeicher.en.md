# Example store (fictional project "club-calendar")

Six entries in four topics. Shows format, importance and keywords.

German version: [beispielspeicher.md](beispielspeicher.md)

---

## ID 1 — `_bootstrap`

- Importance: 5
- Keywords: bootstrap, rules, session-start

```text
BOOTSTRAP — rules. Read first at session start.

START
1. list(topic="_bootstrap", limit=1)
2. list(topic="preferences")

RULES
1. Scope = request, no unrequested extras.
2. Ask only when information is missing.
3. Say plainly what was checked and what was not.
4. Commit and push only on explicit instruction.
5. Never claim something was tested when it was not.
6. Durable facts belong in the store.

DETAILS
Rules on selection, importance and maintenance: topic "tech".
```

---

## ID 2 — `preferences`

- Importance: 4
- Keywords: language, tone, commit, push

```text
Answer in English, no jargon.
Code changes: commit and push only on explicit instruction.
```

---

## ID 3 — `project-club-calendar`

- Importance: 4
- Keywords: club-calendar, nextjs, sqlite, events, fixtures

```text
Next.js app for a sports club's events. SQLite via Prisma, deployed on Fly.io.
Roles: board (everything), coaches (their own events), members (read only).
Calendar export as ICS at /api/calendar.
```

---

## ID 4 — `project-club-calendar`

- Importance: 3
- Keywords: events, timezones, ics, export, limits

```text
The ICS export writes all times in UTC and marks events without a timezone as
all-day. More than 500 events per export are truncated — a deliberate limit,
because phones otherwise fail to load the feed.
```

---

## ID 5 — `decisions`

- Importance: 4
- Keywords: auth, magic-link, no-password, members

```text
Sign-in via magic link instead of a password: members receive a link by email, no
password field. Reasoning: no password resets in volunteer work, less support.
In place since 2026-11.
```

---

## ID 6 — `tech`

- Importance: 3
- Keywords: pnpm, test-command, playwright, lint

```text
Commands: pnpm dev · pnpm test (Vitest) · pnpm lint · pnpm e2e (Playwright).
Before every commit: pnpm lint && pnpm test. Node 22, pnpm 9.
```

---

## Why these entries work

- **One per thought.** The ICS export is its own entry, not appended to the project
  description.
- **Keywords you would search for.** Not "relevant", "important", but `timezones`,
  `magic-link`, `pnpm`.
- **Reasoning instead of assertions.** The auth decision states the why, not only the
  what.
- **No ballast.** No intermediate steps, no TODO lists, no chat log.
