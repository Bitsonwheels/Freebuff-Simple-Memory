# Beispielspeicher (fiktives Projekt „Vereinskalender“)

English version: [beispielspeicher.en.md](beispielspeicher.en.md)

Sechs Einträge in vier Themen. Zeigt Format, Wichtigkeit und Stichwörter.

---

## ID 1 — `_bootstrap`

- Wichtigkeit: 5
- Stichwörter: bootstrap, regeln, sitzungsstart

```text
BOOTSTRAP — Regeln. Beim Sitzungsstart zuerst lesen.

START
1. list(topic="_bootstrap", limit=1)
2. list(topic="vorlieben")

REGELN
1. Umfang = Auftrag, keine ungefragten Extras.
2. Nachfragen nur bei fehlender Information.
3. Ehrlich sagen, was geprüft wurde und was nicht.
4. Commit und Push nur auf ausdrückliche Anweisung.
5. Nichts als getestet ausgeben, was nicht getestet ist.
6. Dauerhaftes gehört in den Speicher.

DETAILS
Regeln zu Auswahl, Wichtigkeit und Pflege: topic "technik".
```

---

## ID 2 — `vorlieben`

- Wichtigkeit: 4
- Stichwörter: deutsch, kein fachjargon, committen, pushen

```text
Antworten auf Deutsch, ohne Fachjargon.
Code-Änderungen: erst committen und pushen, wenn ausdrücklich gesagt.
```

---

## ID 3 — `projekt-vereinskalender`

- Wichtigkeit: 4
- Stichwörter: vereinskalender, nextjs, sqlite, termine, veranstaltungen

```text
Next.js-App für Termine eines Sportvereins. SQLite über Prisma, Deployment auf
Fly.io. Rollen: Vorstand (alles), Trainer (eigene Termine), Mitglieder (nur lesen).
Kalender-Export als ICS unter /api/calendar.
```

---

## ID 4 — `projekt-vereinskalender`

- Wichtigkeit: 3
- Stichwörter: termine, zeitzonen, ics, export, grenzen

```text
Der ICS-Export schreibt alle Zeiten in UTC und markiert Termine ohne Zeitzone als
ganztägig. Mehr als 500 Termine pro Export werden abgeschnitten – bewusste Grenze,
weil Handys den Feed sonst nicht laden.
```

---

## ID 5 — `entscheidungen`

- Wichtigkeit: 4
- Stichwörter: auth, magic-link, kein-passwort, mitglieder

```text
Anmeldung über Magic Link statt Passwort: Mitglieder bekommen einen Link per
E-Mail, kein Passwort-Feld. Begründung: keine Passwort-Resets im Ehrenamt,
weniger Support. Gilt seit 2026-11.
```

---

## ID 6 — `technik`

- Wichtigkeit: 3
- Stichwörter: pnpm, testbefehl, playwright, lint

```text
Befehle: pnpm dev · pnpm test (Vitest) · pnpm lint · pnpm e2e (Playwright).
Vor jedem Commit pnpm lint && pnpm test. Node 22, pnpm 9.
```

---

## Warum diese Einträge brauchbar sind

- **Einer pro Gedanke.** Der ICS-Export steht in einem eigenen Eintrag, nicht
  angehängt an die Projektbeschreibung.
- **Stichwörter, die man suchen würde.** Nicht „relevant“, „wichtig“, sondern
  `zeitzonen`, `magic-link`, `pnpm`.
- **Begründungen statt Behauptungen.** Die Auth-Entscheidung nennt das Warum, nicht
  nur das Was.
- **Kein Ballast.** Keine Zwischenschritte, keine „TODO“-Listen, kein Chatprotokoll.
