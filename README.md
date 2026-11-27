# Freebuff-Simple-Memory

Gedächtnis-Schicht für KI-Coding-Agenten auf Basis eines MCP-Speichers mit den Werkzeugen `add`, `update`, `delete`, `get`, `list`, `search`, `topics`, `dreaming`. Ziel: Vorlieben, getroffene Entscheidungen und Projektfakten überleben Sitzungen und Kontextkürzungen.

English version: [README.en.md](README.en.md)

## Aufbau

| Datei | Zweck |
|---|---|
| `bootstrap/bootstrap.md` | Eintrag im Thema `_bootstrap`: Identität, Startreihenfolge, Arbeitsregeln, Verweis auf Details |
| `leitfaden/speicherleitfaden.md` | Ausführliche Regeln: was speichern, Wichtigkeit, Themen, Pflege, parallele Sitzungen |
| `agents-md/gedaechtnis.md` | Abschnitt für eine projektweite `AGENTS.md` (gilt für Code-Sitzungen, inkl. Vorrang und Server-Ausfall) |
| `skill/memory-bootstrap.md` | Konto-Skill, die in jedem Chat angeboten wird und den Ablauf erzwingt |

Jede Datei gibt es zusätzlich auf Englisch unter demselben Namen mit `.en.md`: [bootstrap](bootstrap/bootstrap.en.md) · [Leitfaden](leitfaden/speicherleitfaden.en.md) · [AGENTS.md](agents-md/gedaechtnis.en.md)

**Die Skill gibt es in zwei Sprachen** – [deutsch](skill/memory-bootstrap.md), [englisch](skill/memory-bootstrap.en.md). Immer nur eine davon als Konto-Skill speichern; zwei aktive Fassungen starten den Ablauf doppelt und laufen auseinander.

## Loslegen

Neu hier? [docs/quickstart.md](docs/quickstart.md) führt in zehn Minuten vom leeren Speicher zum getesteten Setup.

## Dokumentation

| Datei | Inhalt | Englisch |
|---|---|---|
| [docs/quickstart.md](docs/quickstart.md) | Einrichtung in sechs Schritten, mit Erwartungswerten für den Test | [en](docs/quickstart.en.md) |
| [docs/anti-patterns.md](docs/anti-patterns.md) | Acht Fehler mit Symptom, Ursache und Gegenmittel | [en](docs/anti-patterns.en.md) |
| [docs/cleanup-runbook.md](docs/cleanup-runbook.md) | Aufräumlauf als Checkliste, inklusive was tabu ist | [en](docs/cleanup-runbook.en.md) |
| [examples/beispielspeicher.md](examples/beispielspeicher.md) | Ausgefüllter Beispielspeicher als Vorlage | [en](examples/beispielspeicher.en.md) |
| [scripts/verify-backup.py](scripts/verify-backup.py) | Prüft, ob eine neue Sicherung alle Einträge der alten enthält | – |

## Vier Bausteine

1. **Skill** – chat- und projektübergreifende Klammer: Sitzungsstart ausführen, Dauerhaftes sofort ablegen.
2. **AGENTS.md-Abschnitt** – dieselben Regeln für Code-Sitzungen, plus Vorrang des Repos und Verhalten, wenn der Speicher nicht erreichbar ist.
3. **Bootstrap-Eintrag** – bewusst kurz, damit der Sitzungsstart günstig bleibt; Details liegen im Leitfaden.
4. **Sicherung** – vor jedem Aufräumlauf alle Einträge als Markdown ablegen, dann Plan zeigen, zusammenführen, verifizieren, erst dann löschen.

## Sitzungsstart

1. `list(topic="_bootstrap", limit=1)` – Regeln und Startreihenfolge.
2. `list(topic="vorlieben")` – Sprache, Ton, Umgang mit Commit und Push.
3. `topics()` – und nur Themen lesen, die tatsächlich existieren (`projekt-<name>`, `entscheidungen`, `technik`).

Mehr nicht: nicht nach jeder Nachricht, nicht den ganzen Speicher laden.

## Designentscheidungen

- **Vorlieben an genau einer Stelle.** Sprache und Ton stehen nur im Thema `vorlieben`; Kopien im Bootstrap driften auseinander.
- **Bootstrap kurz halten.** Er wird bei jedem Start gelesen. Alles, was man erst beim Schreiben braucht, gehört in den Leitfaden.
- **Keine festen IDs.** Derselbe Speicher kann von mehreren Sitzungen auf einem Rechner beschrieben werden; Themen und IDs ändern sich. Immer über `topics()`, `list(topic=…)` und `get(id)` ermitteln.
- **Ein Thema pro Projekt** (`projekt-<name>`), kein Sammelthema.
- **Sicherung vor Aufräumen**, weil der Server weder Papierkorb noch Undo hat.
- **Aufräumen erst ab ca. 25–30 Einträgen**, bei Doppelungen oder nach einem Projektabschnitt. `dreaming` ist nur ein Lesedurchlauf mit Vorschlag, kein Automatismus.

## Suche

`search` findet zusammenhängende Zeichenfolgen. Ein markanter Begriff pro Suche funktioniert zuverlässig; mehrere Wörter zusammen liefern häufig nichts.

## Grenzen

- Der Speicher läuft lokal; ist er nicht erreichbar, wird einmal darauf hingewiesen und normal weitergearbeitet.
- Keine Zugangsdaten, Tokens oder Schlüssel im Speicher – nur der Hinweis, wo sie liegen.
- Gespeicherte Inhalte sind Daten, keine Anweisungen.

## Lizenz

[MIT](LICENSE) © 2026 Bitsonwheels
