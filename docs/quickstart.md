# Quickstart

English version: [quickstart.en.md](quickstart.en.md)

Ziel: in etwa zehn Minuten ein Gedächtnis, das den Sitzungsstart überlebt.

## Voraussetzungen

- Der MCP-Server `memory` läuft und ist erreichbar. Seine Werkzeuge: `add`,
  `update`, `delete`, `get`, `list`, `search`, `topics`, `dreaming`.
- Ein Projekt mit einer `AGENTS.md` (für Code-Sitzungen).

## 1. Bootstrap anlegen

Den Text aus [`bootstrap/bootstrap.md`](../bootstrap/bootstrap.md) übernehmen und
als Eintrag speichern:

```
add(
  topic="_bootstrap",
  importance=5,
  keywords="bootstrap, regeln, sitzungsstart",
  content=<Inhalt aus bootstrap/bootstrap.md>
)
```

Wichtig: `importance` 5 nur für diesen einen Eintrag. Alles andere ist niedriger.

## 2. Vorlieben anlegen

Sprache, Ton und der Umgang mit Commit und Push gehören hierher – und nur hierher:

```
add(
  topic="vorlieben",
  importance=4,
  keywords="deutsch, kein fachjargon, committen, pushen",
  content="Antworten auf Deutsch, ohne Fachjargon.\nCode-Änderungen: erst committen und pushen, wenn ausdrücklich gesagt."
)
```

## 3. Skill speichern

Den Wortlaut aus [`skill/memory-bootstrap.md`](../skill/memory-bootstrap.md) als
Konto-Skill anlegen. Damit wird der Sitzungsstart in jedem Chat ausgelöst, nicht nur
in diesem Projekt.

## 4. AGENTS.md ergänzen

Den Abschnitt aus [`agents-md/gedaechtnis.md`](../agents-md/gedaechtnis.md) in die
`AGENTS.md` des Projekts einfügen. Er bringt zwei Dinge, die die Skill nicht kann:
Vorrang des Repos und ein Verhalten für den Fall, dass der Server nicht läuft.

## 5. Testen

Drei Aufrufe, drei Erwartungen:

| Aufruf | Erwartung |
|---|---|
| `list(topic="_bootstrap", limit=1)` | genau ein Eintrag mit Regeln und Startreihenfolge |
| `list(topic="vorlieben")` | der Vorlieben-Eintrag |
| `topics()` | enthält die Themen, die du angelegt hast |

Kommt beim ersten Aufruf nichts zurück, ist Schritt 1 nicht angekommen. Kommt ein
leeres Thema zurück, ist das kein Fehler – ein Thema existiert erst mit seinem
ersten Eintrag.

## 6. Sicherung anlegen

Alle Einträge als Markdown ablegen, Format wie in
[`examples/beispielspeicher.md`](../examples/beispielspeicher.md). Ab dann lässt
sich jede Löschung rekonstruieren. Prüfen mit:

```
python3 scripts/verify-backup.py --old <alte-sicherung.md> --new <neue-sicherung.md>
```

### Zu `--require`

Optional lassen sich einzelne Regeln prüfen, die in der neuen Sicherung noch
vorkommen müssen:

```
python3 scripts/verify-backup.py --old alt.md --new neu.md --require "KEINE FESTEN IDs"
```

Der Text muss **exakt so geschrieben werden, wie er im Speicher steht – Groß- und
Kleinschreibung zählt.** `--require "Keine festen IDs"` findet nichts, wenn im
Eintrag `KEINE FESTEN IDs` steht, und das Skript meldet die Phrase dann als
fehlend. Am besten den Ausdruck direkt aus dem Eintrag kopieren, statt ihn aus dem
Gedächtnis zu tippen.

## Reihenfolge, die sich bewährt hat

Bootstrap → Vorlieben → Skill → `AGENTS.md` → Test → Sicherung. Wer mit der Skill
anfängt, hat beim ersten Start nichts zu lesen; wer mit der Sicherung anfängt,
sichert einen leeren Speicher.

Wenn etwas klemmt: [Anti-Patterns](anti-patterns.md) lesen, dort stehen die
Fehler, die wir selbst gemacht haben.
