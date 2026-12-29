# Task-Tracking und Doku-Pflege

> **Inhalt:** Checkboxen, Kennungen, Roadmap mit Prozessspalten, Doku-Pflicht je Änderung, Dateinamen, Pflege lebender Dateien, Roadmap, manuelle Aufgaben, Backlog, Bugs, Referenzen, Archiv. Normative Datei. Diese Regeln stehen nur hier.

## Checkbox-Format

Gilt für Aufgabendokumente unter `feature-tasks/` und für fällige manuelle Prüfungen. Die Roadmap selbst ist eine Tabelle (siehe Roadmap).

- `- [ ] Aufgabe` — offen
- `- [✅] (JJJJ-MM-TT) Aufgabe` — erledigt, mit Datum

## Kennungen

Jede Aufgabe und jeder Fehler hat eine stabile Kennung. Sie wird nie neu vergeben, auch nicht nach dem Verschieben ins Archiv, und steht im Commit-Footer `Refs:`.

| Quelle | Kennung | Vergeben durch |
|---|---|---|
| Aufgabe in `roadmap.md` | `<Abschnitt>.<Nr>`, z. B. `3.2` | Spalte „Nr.“ der Roadmap-Tabelle |
| Aufgabe in einem Aufgabendokument unter `feature-tasks/` | `T-<Nr>`, z. B. `T-004` | Skill `plan-create` |
| Bug | fortlaufende Nummer: höchste aus `bugs.md` und `bugs-done.md` plus 1 | beim Eintragen |
| Code-Review-Finding | `CR-<Nr>`, z. B. `CR-003` | Skill `code-review` |

## Doku-Pflicht pro Änderung (im selben Commit)

| Änderung | Datei |
|---|---|
| Feature fertig, auch Teilschritt | `.ai/features.md` |
| Neues Modul, neue Abhängigkeit, geänderter Erweiterungspunkt | `.ai/architecture.md` |
| Test neu, geändert oder entfernt | `.ai/tests.md` (siehe `testing.md`) |
| Neue, geänderte oder entfernte Funktion für Anwender | `documentation.md` (siehe `feature-docs.md`) |
| Architektur- oder Technologieentscheidung, auch aus Rückfrage oder Plan-Review | `.ai/architecture.md` → Entscheidungen |
| Neue oder geänderte Regel | nur als Vorschlag, umgesetzt erst nach Freigabe (siehe `AGENTS.md` → Normen ändern) |

## Dateinamen und Inhaltszeile

- Neue Doku-Dateien und Ordner bekommen **englische** Namen in Kleinbuchstaben mit Bindestrich, z. B. `feature-tasks/import-contacts.md`, nicht `aufgaben/kontakte-importieren.md`. Gilt für `.ai/`, `docs/` und den Projekt-Root.
- Ausnahmen mit festem Namen: `README.md`, `AGENTS.md`, `CLAUDE.md`.
- Der Inhalt bleibt deutsch, siehe Sprachregel in `AGENTS.md`.
- **Jede Doku-Datei beginnt nach dem Titel mit einer Inhaltszeile:** `> **Inhalt:** <Themen der Datei in einem Satz>`. Ändert sich der Inhalt, wird die Zeile im selben Commit angepasst. So lässt sich die richtige Datei finden, ohne sie ganz zu lesen.

## Lebende Dateien aktuell halten

- **Ersetzen statt anhängen.** Überholte Aussagen in `features.md` und `architecture.md` werden im selben Commit ersetzt oder gelöscht, nicht mit einem Nachtrag daneben stehen gelassen. Keine Chronik von Phasen oder Daten im Ist-Stand.
- **Ausnahme Entscheidungen:** Der Abschnitt „Entscheidungen“ in `architecture.md` wird nur ergänzt. Jede Entscheidung hat eine Kennung `E-<Nr>`, Datum, Entscheidung mit Grund und verworfene Alternative. Eine überholte Entscheidung bekommt den Vermerk `**Abgelöst JJJJ-MM-TT durch E-<n>**` und bleibt stehen.
- **Eine Regel, ein Ort.** Jede Regel steht in genau einer Normdatei. `architecture.md` beschreibt Zusammenhänge, `features.md` den Funktionsumfang. Beide verweisen auf die Norm, statt sie zu wiederholen.
- **Keine Werte aus dem Code abschreiben.** Keine Zähler (Tests, Tabellen, Menüpunkte), Versionen oder Listen, die sich aus dem Code ergeben. Auf die führende Datei verweisen.
- **Status an einer Stelle.** Ob etwas offen oder erledigt ist, steht nur in `roadmap.md` bzw. im Aufgabendokument, mit Datum.
- **Nie nachholen.** Eine veraltete `features.md` ist schlechter als keine.

## Roadmap

`roadmap.md` führt jede Aufgabe als Zeile einer Tabelle. Je Schritt der Prozesskette gibt es eine Spalte, so ist der Stand jeder Aufgabe auf einen Blick sichtbar.

| Spalte | Schritt |
|---|---|
| Plan | Skill `plan-create`: Aufgabendokument unter `.ai/feature-tasks/` |
| Plan-Review | Skill `plan-review` auf dem Aufgabendokument |
| Umsetzung | Skill `plan-run` auf dem Aufgabendokument |
| Code-Review | Skill `code-review`: Review-Dokument unter `.ai/` |
| CR-Review | Skill `plan-review` auf dem Review-Dokument |
| CR-Umsetzung | Skill `plan-run` auf dem Review-Dokument |
| Review-Check | Skill `review-check` |

- **Zelleninhalt:** leer = Schritt steht aus. `🚧 WIP JJJJ-MM-TT` = Schritt ist seit diesem Datum in Arbeit. Datum `JJJJ-MM-TT` = Schritt erledigt, in „Plan“ und „Code-Review“ als Link auf das Dokument. `–` = Schritt entfällt. `⏸ wartet` = Schritt hängt an einer Entscheidung des Benutzers.
- **Größe S:** Planspalten (Plan, Plan-Review) bekommen `–`, die Aufgabe startet mit „Umsetzung“. Ab M läuft die ganze Kette.
- **Reihenfolge:** Umgesetzt wird in der Reihenfolge der Datei, das Nächste steht oben. Nummern sind Kennungen, keine Reihenfolge.
- **Nächster Schritt:** die oberste Zeile mit einer leeren Zelle, und dort die erste leere Zelle, außer der Benutzer nennt eine andere. Steht in der Zeile `🚧 WIP` oder `⏸ wartet`, wird sie übersprungen und die nächste Zeile genommen.
- **Reservieren beim Start:** Bevor ein Agent mit einem Schritt beginnt, setzt er die Zelle auf `🚧 WIP <heute>`. Ist der Schritt fertig, ersetzt das Erledigt-Datum den Eintrag. Bricht er ab, stellt er die Zelle wieder auf leer.
- **Verwaiste Reservierung:** Steht `🚧 WIP` länger als einen Tag und gibt es keine erkennbare laufende Arbeit dazu (uncommittete Änderungen, offenes Dokument), übernimmt ein Agent die Zeile nicht selbst, sondern fragt nach. Hinweis: Agenten in einem anderen Arbeitsbaum oder Klon sehen die Reservierung erst nach Commit und Push.
- **Nach jedem Schritt** trägt der Agent im selben Commit das Datum in die Zelle ein. Die Skills kennen die Roadmap nicht, deshalb ist das Aufgabe des Agenten. Eine gefüllte Zelle wird nie überschrieben. Wird nach einer Entscheidung weitergemacht, ersetzt `🚧 WIP` bzw. das Datum das `⏸ wartet`.
- **Fertig:** Alle Zellen einer Zeile sind gefüllt. Sind alle Zeilen eines Abschnitts fertig, wandert der Abschnitt unverändert nach `roadmap-done.md`. In `roadmap.md` bleibt eine Zeile im Abschnitt „Referenzen“ am Dateiende: Nummer, Titel, Link, Datum.

## Manuelle Aufgaben

- Schritte, die nur ein Mensch ausführen kann (Einrichtung in Fremdsystemen, Freigaben, Prüfungen), stehen als Anleitung unter `.ai/manual-tasks/<name>.md`, mit Schritten und Abnahmekriterium.
- Mit Termin steht in `roadmap.md` → „Fällige manuelle Prüfungen“ die Zeile `- [ ] (fällig JJJJ-MM-TT) <Prüfung> — [Anleitung](./manual-tasks/<name>.md)`. Ist sie heute oder früher fällig, zu Beginn der Session daran erinnern, auch wenn die Aufgabe eine andere ist.
- Nach Bestätigung durch den Menschen die Zeile entfernen und die Anleitung archivieren. Wiederkehrende Prüfungen bekommen stattdessen ein neues Fälligkeitsdatum.

## Backlog

- Ideen, die nicht eingeplant sind, stehen in `backlog.md`, nicht in der Roadmap.
- **Keine Checkboxen:** Format `- **(M)** <Idee in einem Satz> — <Grund>`. Eingeplant heißt nach `roadmap.md` verschoben und hier gelöscht, verworfen heißt gelöscht.
- Jede Idee trägt eine Größe, geschätzt beim Eintragen und beim Einplanen geprüft:
  - **S** — bis etwa ein halber Tag, eine Stelle im Code
  - **M** — ein bis drei Tage, mehrere Stellen, überschaubares Risiko
  - **L** — mehr als drei Tage oder unklarer Umfang. Vor dem Einplanen in kleinere Aufgaben zerlegen.

## Bugs

1. **Offener Bug** in `bugs.md` unter „Offene Bugs“: Titel aus Sicht des Fehlerbilds, Fehlerbild, Ort, Ursache (soweit bekannt), Soll.
2. **Behoben:** Fix, Datum und Regressionstest am Eintrag ergänzen (Vorgehen: `testing.md` → Bugs).
3. **Auslagern:** Den vollständigen Eintrag nach `bugs-done.md` verschieben. In `bugs.md` bleibt eine Zeile im Abschnitt „Referenzen“ am Dateiende: Nummer, ursprünglicher Titel, Link, Datum. Der Titel wird nicht zur Lösungsbeschreibung umformuliert, damit die Suche nach einem ähnlichen Fehler den alten Eintrag findet.

**Reihenfolge:** Der dringendste offene Bug steht oben. Ein Bug, der Daten verfälscht oder einen Kernablauf blockiert, geht der nächsten Roadmap-Aufgabe vor.

## Referenzen-Abschnitte

`roadmap.md` und `bugs.md` enden mit einem Abschnitt „Referenzen“ auf erledigte Einträge. Er gehört nicht zur Standardlektüre: Die Dateien nur bis zur Überschrift „Referenzen“ lesen und den Abschnitt bei Bedarf gezielt durchsuchen, z. B. bei einem ähnlichen Fehlerbild.

## Archivieren

- Erledigte Aufgaben-, Review- und Einrichtungsdokumente wandern nach `.ai/archive/`, sobald sie in `roadmap-done.md` stehen und kein lebendes Dokument mehr darauf als nächsten Schritt verweist.
- Direkt unter der Titelzeile steht der Vermerk:

  ```markdown
  > **Archiviert JJJJ-MM-TT** — abgeschlossen, wird nicht mehr gepflegt. Aussagen darunter geben den Stand zum Abschluss wieder.
  ```

- Archivierte Dokumente werden nicht mehr inhaltlich geändert.
