# Normen

> **Inhalt:** Verzeichnis aller Normen mit Thema, optionale Normen und wie man sie aktiviert, Namensschema für projektspezifische Normen.

Ein Thema = eine Datei. Jede Datei ist die einzige Quelle ihrer Regel und wird in [`AGENTS.md`](../../AGENTS.md) per `@` eingebunden. Eine neue Norm bekommt im selben Commit eine Zeile hier und einen `@`-Include in `AGENTS.md`. Geändert oder ergänzt wird nur nach Freigabe, allgemeine Regeln zuerst in der Vorlage (siehe `AGENTS.md` → Normen ändern). Projektspezifische Normen heißen `project-<thema>.md`.

| Datei | Thema |
|---|---|
| [`definition-of-done.md`](./definition-of-done.md) | Wann eine Aufgabe fertig ist: vollständige Prüfliste |
| [`task-tracking.md`](./task-tracking.md) | Checkboxen, Kennungen, Roadmap mit Prozessspalten, Doku-Pflicht, Dateinamen und Inhaltszeile, Roadmap, Backlog, Bugs, Archiv |
| [`testing.md`](./testing.md) | Testpflicht, Nachweis, Gate vor dem Deploy, Pflege von `tests.md` |
| [`security-and-errors.md`](./security-and-errors.md) | Secrets, personenbezogene Daten, Testdaten, lokale Server, Agenten und Fremdsysteme, Fehlerbehandlung, Fehlerprotokoll, vom Fehler zum Fix |
| [`feature-docs.md`](./feature-docs.md) | Keine Erklärtexte in der App, Anwenderdoku `documentation.md` |
| [`blueprints.md`](./blueprints.md) | Blueprints aus der Vorlage: prüfen, Kopie oder begründeter Neubau, Anschlüsse, Herkunftsvermerk, eigenständige Pflege |
| [`brand.md`](./brand.md) | Designsystem des Projekts |
| [`project-autonomy.md`](./project-autonomy.md) | Projektspezifisch: selbst entscheiden statt nachfragen, Ausnahmen, Protokoll der Entscheidungen |
| [`project-code-style.md`](./project-code-style.md) | Projektspezifisch: Formatierung im Stil des Originals, kleine Änderungen, Updatesicherheit |
| [`project-localization.md`](./project-localization.md) | Projektspezifisch: Deutsch als führende Sprache, Englisch parallel |

## Optionale Normen

Liegen unter [`optional/`](./optional/) und gelten erst, wenn sie aktiviert sind. Sie werden **nicht** in `AGENTS.md` eingebunden, solange sie dort liegen.

| Datei | Gilt für Projekte mit … |
|---|---|
| [`input-validation.md`](./optional/input-validation.md) | Server, API oder anderen Schreibpfaden mit Werten von außen |
| [`output-hardening.md`](./optional/output-hardening.md) | Anzeige, Verlinkung oder Versand gespeicherter oder fremder Inhalte |
| [`invariants.md`](./optional/invariants.md) | eigener Datenbank und gleichzeitigen Schreibzugriffen |
| [`csp.md`](./optional/csp.md) | Webanwendung im Browser mit Content-Security-Policy |
| [`dependency-security.md`](./optional/dependency-security.md) | GitHub-Repository und Paketabhängigkeiten (mit Vorlage `dependabot.yml`) |
| [`data-tables.md`](./optional/data-tables.md) | Datentabellen in der Oberfläche, deren Zeilen sich während der Anzeige ändern (Scrollen, Filtern, Nachladen) |

**Aktivieren** (nur nach Freigabe): Datei eine Ebene höher nach `.ai/standards/` verschieben, Zeile oben in die Tabelle der Normen übernehmen und `@`-Include in `AGENTS.md` ergänzen, alles im selben Commit. Nicht benötigte optionale Normen können beim Projektstart gelöscht werden.

**Prüfen beim Projektstart und bei neuen Bausteinen:** Trifft eine Bedingung aus der Tabelle neu zu (z. B. erste Datenbank, erste API), die passende Norm aktivieren, bevor der Baustein gebaut wird.
