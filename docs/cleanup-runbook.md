# Cleanup-Runbook

English version: [cleanup-runbook.en.md](cleanup-runbook.en.md)

Der Ablauf, der sich in der Praxis bewährt hat. Gilt für Aufräumläufe jeder Größe.

## Wann

- ab etwa 25–30 Einträgen,
- sobald derselbe Fakt an zwei Stellen steht,
- nach einem abgeschlossenen Projektabschnitt,
- wenn ein Eintrag nachweislich veraltet ist.

Nicht bei Langeweile: jeder Eintrag kostet fast nichts, jede Löschung ist endgültig.

## Ablauf

- [ ] **1. Sichern.** Alle Themen auslesen (`topics()`, dann `list(topic=…)`) und die
  Einträge als Markdown ablegen: ID, Thema, Wichtigkeit, Stichwörter, Zeitstempel,
  Inhalt. Dateiname mit Datum, alte Sicherungen nicht überschreiben.
- [ ] **2. Bestand aufnehmen.** `dreaming(limit=50)` seitenweise durchgehen, damit
  auch Einträge auffallen, die eine Suche nie zeigt. Nichts ändern.
- [ ] **3. Plan vorlegen.** Liste: was bleibt, was wird zusammengefasst, was fliegt —
  je eine Zeile Begründung. Ohne Zustimmung passiert nichts.
- [ ] **4. Zusammenführen.** Neuen Sammel-Eintrag per `add`, dann mit `get`
  zurückslesen und Wort für Wort gegen die Originale prüfen.
- [ ] **5. Erst dann löschen.** Die Originale entfernen, sobald die Kopie
  nachweislich vollständig ist.
- [ ] **6. Nachzählen.** `topics()` und `list()` gegen die Sicherung halten. Prüfen:

  ```
  python3 scripts/verify-backup.py --old sicherung-alt.md --new sicherung-neu.md
  ```

  Rückgabewert 0 heißt: alles aus der alten Sicherung ist noch da.

### Regeln mitprüfen

Mit `--require` lässt sich zusätzlich prüfen, ob bestimmte Regeln in der neuen
Sicherung noch vorkommen — nützlich, wenn beim Zusammenführen Text verloren ging:

```
python3 scripts/verify-backup.py --old alt.md --new neu.md --require "KEINE FESTEN IDs"
```

Der Text muss **exakt so geschrieben werden, wie er im Speicher steht — Groß- und
Kleinschreibung zählt.** Steht im Eintrag `KEINE FESTEN IDs`, findet
`--require "Keine festen IDs"` nichts und meldet die Phrase als fehlend. Im Zweifel
den Ausdruck aus dem Eintrag kopieren statt ihn neu zu tippen.

## Was nicht angefasst wird

- der `_bootstrap`-Eintrag,
- die Vorlieben,
- Entscheidungen mit Begründung.

Sie sind klein, teuer wiederherzustellen und erklären später das „warum“.

## Was `dreaming` nicht ist

Kein Aufräum-Automat. Es liefert Einträge seitenweise plus einen Vorschlag als
Text. Gelöscht wird nur durch einen ausdrücklichen `delete`-Aufruf.

## Wenn etwas verloren ging

Aus der Sicherung neu anlegen: `add` mit `content` aus dem Codeblock, `topic` aus
der Überschrift, `keywords` und `importance` aus den Zeilen darüber. Die alte ID
kommt nicht zurück — neue IDs werden fortlaufend vergeben. Verweise deshalb nie
auf IDs, sondern auf Titel und Themen.
