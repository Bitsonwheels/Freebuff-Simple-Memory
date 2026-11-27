# Anti-Patterns

English version: [anti-patterns.en.md](anti-patterns.en.md)

Fehler, die in der Praxis aufgetreten sind — jeweils mit Symptom, Ursache und
Gegenmittel.

## 1. Der Speicher als Chatprotokoll

**Symptom:** Nach zwei Wochen stehen 80 Einträge im Speicher und die Suche liefert
Rauschen.

**Ursache:** Zwischenschritte, Fehlermeldungen und „habe ich erledigt“ werden
mitgespeichert.

**Gegenmittel:** Nur Dauerhaftes: Vorlieben, Entscheidungen mit Begründung,
Projektfakten, wiederkehrende Abläufe. Alles andere gehört in den Chat, nicht in
den Speicher.

## 2. Feste IDs in Bootstrap oder Projektdatei

**Symptom:** Der Bootstrap verweist auf „ID 3“ für die Vorlieben, dort steht aber
inzwischen etwas anderes.

**Ursache:** IDs werden fortlaufend vergeben, und auf einem Rechner schreiben
mehrere Sitzungen in denselben Speicher. Eine eingetragene Karte ist binnen
Minuten falsch.

**Gegenmittel:** Immer über `topics()` und `list(topic=…)` auflösen, einzelne
Einträge über `get(id)`. Einträge über ihren Titel nennen, nicht über ihre Nummer.

## 3. Ein Bootstrap, der alles erklärt

**Symptom:** Der Sitzungsstart kostet 800 Wörter Kontext, bevor die erste Aufgabe
beginnt.

**Ursache:** Alle Detailregeln stehen im Bootstrap, weil sie dort „auch noch
hinpassen“.

**Gegenmittel:** Der Bootstrap enthält nur, was beim Start gebraucht wird:
Identität, Startreihenfolge, Arbeitsregeln, Verweis. Wichtigkeitskala,
Duplikatverhalten und Pflegehinweise gehören in ein eigenes Thema und werden bei
Bedarf geladen.

## 4. Löschen ohne Sicherung

**Symptom:** Nach einem Aufräumlauf fehlt ein Eintrag, der wichtig war.

**Ursache:** Der Speicher hat weder Papierkorb noch Undo. `delete` ist endgültig.

**Gegenmittel:** Vor jedem Aufräumen alle Einträge als Markdown ablegen und mit
`scripts/verify-backup.py` prüfen. Erst zusammenführen, Kopie verifizieren, dann
löschen — nie umgekehrt.

## 5. Mehrere Wörter in `search`

**Symptom:** `search(query="Sicherung Aufräumen Papierkorb")` liefert nichts,
obwohl alle drei Wörter im Eintrag stehen.

**Ursache:** `search` findet zusammenhängende Zeichenfolgen, keine Wortmengen.

**Gegenmittel:** Einen markanten Begriff pro Suche, am besten eines der hinterlegten
`keywords`. Wenn du den Bestand eines Themas sehen willst: `list(topic=…)`.

## 6. Duplikate über Themen hinweg

**Symptom:** Derselbe Fakt liegt in `technik` und in `projekt-x`, später werden die
beiden auseinandergepflegt.

**Ursache:** `add` prüft Duplikate nur innerhalb desselben Themas.

**Gegenmittel:** Vor dem Anlegen kurz `search()` mit einem Stichwort. Ein Fakt, eine
Stelle.

## 7. `update` ohne vorheriges `get`

**Symptom:** Eine parallele Sitzung hat den Eintrag geändert, das eigene `update`
überschreibt die fremde Änderung.

**Ursache:** `update` ersetzt den gesamten Inhalt, ohne Versionsprüfung.

**Gegenmittel:** Vor `update` und `delete` den Eintrag mit `get(id)` lesen. Weicht
er vom erwarteten Stand ab: neueren Stand übernehmen oder nachfragen.

## 8. Themen auf Vorrat anlegen

**Symptom:** `topics()` listet zehn Themen, sechs davon leer.

**Ursache:** Ordnung wurde vor dem Inhalt geschaffen.

**Gegenmittel:** Ein Thema entsteht mit seinem ersten Eintrag. Wenn ein Ablauf ein
Thema erwartet, das nicht existiert: nicht anlegen, sondern überspringen.
