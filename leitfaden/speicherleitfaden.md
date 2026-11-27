# Speicherleitfaden (Thema `technik`)

English version: [speicherleitfaden.en.md](speicherleitfaden.en.md)

Wichtigkeit 4. Details, auf die der Bootstrap verweist.

```text
SPEICHERLEITFADEN — Details zum Bootstrap (topic _bootstrap). Der Bootstrap verweist hierher; dort stehen nur Regeln und Sitzungsstart.

WAS SPEICHERN
- Dauerhaftes: Vorlieben, Projektfakten, getroffene Entscheidungen, wiederkehrende Abläufe.
- Nicht: Geplauder, Zwischenschritte, flüchtige Fehlermeldungen, offene To-Dos, und nichts, was schon in AGENTS.md oder im Repo steht.

THEMEN
- Basis: _bootstrap (Regeln), vorlieben (Sprache, Ton, Commit), technik, entscheidungen.
- Pro Projekt ein eigenes Thema projekt-<name>, kein Sammelthema.
- Ein Thema erscheint erst mit dem ersten Eintrag und verschwindet, wenn es leer ist. Nie auf Vorrat anlegen.

FORM EINES EINTRAGS
- Ein Eintrag = ein Gedanke, mit keywords, unter denen man später suchen würde.
- Wichtigkeit: 5 kritisch (nur Kernregeln), 4 aktives Projekt oder Entscheidung, 3 abgeschlossen aber wissenswert, 2 Randnotiz, 1 Aufräumkandidat.
- Suche: EIN markanter Begriff als query. Mehrere Wörter zusammen liefern nichts, weil nur zusammenhängende Zeichenfolgen gefunden werden.

PFLEGE
- Korrektur: bestehenden Eintrag update oder delete, nie einen zweiten daneben legen.
- add prüft Duplikate nur innerhalb desselben Themas; derselbe Fakt kann in zwei Themen doppelt liegen.
- Umbenennen eines Themas nur als Kopie: add im neuen Thema, per get verifizieren, dann den alten Eintrag delete.
- dreaming(limit, offset) ist ein seitenweiser Lesedurchlauf mit Aufräum-Vorschlag, kein Automatismus. Vorschläge erst zeigen, dann ausführen.

KEINE FESTEN IDs
Weder im Bootstrap noch in Projektdateien IDs hinterlegen: Auf demselben Rechner schreiben mehrere Sitzungen in denselben Speicher, Themen und IDs ändern sich laufend. Immer über topics() und list(topic=...) ermitteln, einzelne Einträge mit get(id).

GLEICHZEITIGE SITZUNGEN
- Vor update oder delete: get(id) lesen und prüfen, ob der Inhalt noch dem entspricht, was geändert werden soll.
- Bei fremden Änderungen nicht überschreiben — neueren Stand übernehmen oder nachfragen.
```
