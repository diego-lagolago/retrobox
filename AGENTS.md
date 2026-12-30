# AGENTS.md — Index

Dünner Index für alle Agenten. Hier stehen nur Projekt-Kommandos, Leseleitfaden, Arbeitsweise, Git, Versionierung, Sprache und wie Normen geändert werden. Jede andere Regel steht in genau einer Normdatei unter `.ai/standards/` und wird am Ende per `@` eingebunden. Neue oder geänderte Regeln nur nach Freigabe (siehe Normen ändern).

## Projekt

Retrobox ist ein Fork von Manic EMU (`Manic-EMU/ManicEMU`), einem Emulator für iPhone, iPad und Apple TV. Ziel: Fehler beheben, vor allem bei AirPlay, und fehlende Funktionen ergänzen. Nutzung privat, das Repository ist öffentlich.

**Stack:** Swift und UIKit, Realm, Swift Package Manager, Emulator-Kerne als fertige Frameworks, Abhängigkeiten als Git-Submodule. Versionsnummer: `APP_VERSION` in `ManicEmu/ManicEmu/Resources/Config-Base.xcconfig`.

| Kommando | Zweck |
|---|---|
| `git lfs install && git submodule update --init --recursive` | Kerne und Abhängigkeiten laden (Git LFS muss installiert sein) |
| `open ManicEmu/ManicEmu.xcodeproj` | Projekt in Xcode öffnen, nur auf einem Mac. Welches Schema: `.ai/architecture.md` → Lokaler Build |

**Besonderheiten dieses Projekts**, sie gehen den allgemeinen Normen vor:

- **Autonom arbeiten:** Agenten entscheiden selbst, statt nachzufragen, und legen die Entscheidungen am Ende vor. Das ersetzt die Pflicht zur Nachfrage unter „Analyse vor der Umsetzung“. Ausnahmen und Ablauf: `.ai/standards/project-autonomy.md`.
- **Bauen:** Der Benutzer baut lokal in Xcode. Agenten in einer Linux-Umgebung können nicht kompilieren und melden das unter „Begrenzungen“, mit einer kurzen Liste, was am Gerät zu prüfen ist.
- **Tests ausgesetzt:** Es gibt kein Test-Target. Bis es eingerichtet ist (`.ai/backlog.md`), entfallen Testpflicht, roter Test bei Bugfixes und `check`. An ihre Stelle tritt die Prüfung am Gerät durch den Benutzer.
- **Kein Deploy:** Es gibt keine Kanäle und keine CI. Die Version bleibt die des Originals, bis darüber entschieden ist.
- **Oberfläche ist Deutsch, Englisch wird parallel gepflegt.** Die übrigen Sprachen des Originals bleiben unverändert. Ablauf: `.ai/standards/project-localization.md`.
- **Neue Swift-Dateien** müssen in `project.pbxproj` bei jedem betroffenen Target eingetragen werden. Siehe `.ai/architecture.md` → Neue Dateien.
- **DeltaCore, Libretro und andere Submodule:** Änderungen dort brauchen zuerst einen eigenen Fork. Vorher lesen: `.ai/architecture.md` → Submodule ändern.
- **Cloud-Schlüssel** stehen nur lokal in `Cipher.swift` und werden nie committet. Siehe `.ai/architecture.md` → Cloud-Schlüssel.
- **`README.md`** ist noch die des Originals.

## Leseleitfaden

Vor Beginn einer Aufgabe die passende Pflichtlektüre lesen.

| Aufgabe | Pflichtlektüre |
|---|---|
| Jede Aufgabe | dieser Index, `.ai/features.md` (Ist-Stand), `.ai/roadmap.md` (Auftrag und nächster Prozessschritt, siehe `task-tracking.md` → Roadmap) |
| Architektur, neues Modul | `.ai/architecture.md` |
| AirPlay, Bild- oder Tonausgabe, Skins, Emulator-Kerne | `.ai/architecture.md` → AirPlay, Submodule ändern |
| Texte in der Oberfläche | `.ai/standards/project-localization.md` |
| Code aus einem anderen Projekt übernehmen, z. B. aus Delta | `.ai/architecture.md` → Lizenz |
| Oberfläche, Farben, Layout | `.ai/standards/brand.md` |
| Tests schreiben oder ändern | `.ai/standards/testing.md`, `.ai/tests.md` |
| Bug beheben | `.ai/bugs.md`, `.ai/standards/task-tracking.md` |
| Neue oder geänderte Funktion für Anwender | `.ai/standards/feature-docs.md`, `documentation.md` |
| Secrets, personenbezogene Daten, Fehlerbehandlung, Logs, lokale Server, Fremdsysteme | `.ai/standards/security-and-errors.md` |
| Aufgabe abschließen | `.ai/standards/definition-of-done.md` |

**Leere `brand.md`** (nur Titel und Inhaltszeile, kein Designsystem eingetragen): Vor der ersten Arbeit an der Oberfläche nachfragen, ob ein vorhandenes Designsystem gilt (Name und Ablageort) oder ein neues erstellt werden soll, und ob es Vorgaben zur Barrierefreiheit gibt. Das Ergebnis in `brand.md` eintragen, bevor UI gebaut wird.

**Nicht Teil der Standardlektüre**, nur gezielt bei Bedarf:

- der Abschnitt „Referenzen“ am Ende von `roadmap.md` und `bugs.md`
- `roadmap-done.md`, `bugs-done.md`
- `.ai/archive/`

## Analyse vor der Umsetzung

Betrifft eine Änderung mehr als eine Code-Datei oder ändert sie sichtbares Verhalten, vor der Umsetzung diese drei Fragen kurz beantworten (Doku unter `.ai/` und `documentation.md` zählt nicht):

1. **Auswirkung auf das Projekt:** Welche Module, Daten oder gemeinsamen Bausteine sind betroffen?
2. **Risiken im Betrieb:** Was kann schiefgehen (Fehlerfälle, Last, Nebenläufigkeit, nicht erreichbare Fremdsysteme)?
3. **Was Anwender wissen müssen:** Geändertes Verhalten, nötige Einrichtung, nicht umkehrbare Schritte.

**Nachfragen und auf Bestätigung warten**, wenn mindestens eins zutrifft:

- Datenmodell, gespeicherte Daten oder Migrationen ändern sich, auch eine neue Speicherung personenbezogener Daten (z. B. Zwischenspeicher).
- Schreibende Zugriffe auf ein Fremdsystem kommen hinzu oder ändern sich.
- Ein Schritt ist für Anwender nicht umkehrbar (Löschen, Versand, Überschreiben).
- Eine neue Abhängigkeit kommt hinzu. Vorher prüfen: Name existiert exakt so in der Registry, Paket ist gepflegt und verbreitet, Lizenz passt, keine unerwarteten Install-Skripte.
- Es gibt mehrere Lösungswege mit spürbar anderem Ergebnis für Anwender, Daten oder Architektur.

Nicht nachfragen, wenn der Punkt in `roadmap.md` oder im Aufgabendokument bereits ausdrücklich entschieden ist. Dann die Entscheidung kurz nennen und umsetzen.

## Git

- **Commit nach abgeschlossener Aufgabe:** Ist eine Aufgabe nach `definition-of-done.md` fertig, committet der Agent sie ohne Rückfrage. Er committet nur die Dateien, die er für diese Aufgabe geändert hat (einzeln hinzufügen, nie alles), damit Änderungen anderer Agenten oder des Benutzers draußen bleiben. Ist die Aufgabe nicht fertig oder abgebrochen, gibt es keinen Commit.
- **Push nur auf Anfrage.** Ein `deploy` ist eine solche Anfrage und pusht Release-Commit und Tag.
- Eine Aufgabe = ein Commit.
- **Format nach Conventional Commits:** `<type>(<scope>)!: <subject>`, komplett auf Englisch, Betreff im Imperativ, höchstens 72 Zeichen. Typen: `feat`, `fix`, `refactor`, `perf`, `docs`, `test`, `chore`, `build`, `ci`. `!` markiert eine Änderung, bei der Anwender handeln müssen.
- **Footer `Refs:`** mit der Kennung der Quelle (siehe `task-tracking.md` → Kennungen), z. B. `Refs: 3.2`, `Refs: T-004`, `Refs: Bug 7`, `Refs: CR-003`.
- Commits dürfen rot sein, z. B. wenn eine Aufgabe für die nächste vorarbeitet. Grün sein muss erst ein Deploy (siehe Versionierung).

## Versionierung

- **Semver `MAJOR.MINOR.PATCH`.** Die Schnittstelle der App sind gespeicherte Daten und Dateiformate, Konfiguration und Umgebungsvariablen sowie Anbindungen an Fremdsysteme.
- **Stufen:** Major = Anwender müssen handeln (Daten migrieren, Konfiguration anpassen, entfernte Funktion ersetzen), entspricht `!` im Commit. Minor = `feat`, auch reine Änderungen an der Bedienung. Patch = alles andere. Maßgeblich ist die höchste Stufe aus den Commits seit dem letzten `latest`-Tag.
- **Start mit `0.1.0`.** Solange die Version mit `0.` beginnt, übernimmt Minor die Rolle von Major. `1.0.0`, sobald die App produktiv genutzt wird.
- Die Version wird **nur beim Deploy** erhöht. Feature- und Fix-Commits ändern sie nicht.

### Deploy

`deploy` nimmt immer genau einen Kanal an. Ohne Kanal nicht raten, sondern nachfragen und einen Kanal vorschlagen: betriebskritische Migration seit dem letzten `latest`-Tag → `staging`, andere Major-Kriterien → `beta`, sonst `latest`.

| Kanal | Wofür | Tag | Version im Projekt |
|---|---|---|---|
| `latest` | Produktion | `vX.Y.Z` | `X.Y.Z` |
| `beta` | Testumgebung vor der Freigabe | `vX.Y.Z-beta.N` | `X.Y.Z-beta.N` |
| `staging` | Probelauf einer betriebskritischen Migration auf einer Kopie der Produktion. Nur Tag und `check`, kein automatisches Deploy, keine eigenen Endpunkte. | `vX.Y.Z-staging.N` | `X.Y.Z-staging.N` |

`X.Y.Z` ist die Zielversion nach den Stufen oben, `N` die nächste freie Nummer für diese Zielversion und diesen Kanal.

Ablauf, immer vollständig in dieser Reihenfolge und nie über einzelne Git-Befehle:

1. Arbeitsverzeichnis sauber, sonst abbrechen.
2. Version im Projekt setzen und als Release-Commit `chore(release): vX.Y.Z…` committen.
3. Annotierten Tag mit kurzen Stichpunkten für Anwender anlegen.
4. Commit und Tag pushen. Der Tag löst die CI/CD-Pipeline aus: Sie führt `check` aus und deployt nur bei Grün auf den Kanal (bei `staging` nur `check`). Ohne CI führt `deploy` `check` vor Schritt 2 lokal aus.

Ein Tag wird nie verschoben oder gelöscht. Ein fehlerhaftes Release wird durch ein neues Release korrigiert.

## Sprache

- **Alles am Code ist Englisch:** Code, Kommentare, Commit-Messages, Branch-Namen, Dateinamen.
- **Doku ist Deutsch:** Planung, Doku unter `.ai/`, `README.md` und Anwenderdoku.
- **Oberfläche ist Deutsch:** alle Texte, die Anwender sehen, z. B. Beschriftungen, Platzhalter, Meldungen und E-Mails aus der App. Weicht ein Projekt davon ab oder ist es mehrsprachig, steht das in `AGENTS.md` → Projekt.

## Normen ändern

Die Normen stammen aus einer gemeinsamen Vorlage (`_template`) und gelten in allen Projekten gleich. Damit sie nicht je Projekt auseinanderlaufen:

- **Keine Änderung ohne ausdrückliche Freigabe.** `AGENTS.md`, `CLAUDE.md` und alles unter `.ai/standards/` werden nur geändert, wenn der Benutzer genau diese Änderung freigegeben hat. Das gilt auch für scheinbar kleine Korrekturen und für das Aktivieren optionaler Normen.
- **Stattdessen ein Vorschlag:** betroffene Datei und Abschnitt, Grund, konkreter neuer Text, und ob die Regel allgemein oder projektspezifisch ist.
- **Allgemeine Regeln** werden generisch formuliert: keine Projektnamen, Pfade und Werkzeuge nur als Platzhalter oder Beispiel. Nach Freigabe wird die Änderung zuerst in der Vorlage gemacht und von dort in die Projekte übertragen.
- **Verzeichnis der Projekte:** Welche Projekte die Vorlage nutzen und wo sie bewusst abweichen, steht in der Vorlage in `template-projects.md`. Eine freigegebene allgemeine Änderung wird in alle dort genannten Projekte übertragen, außer eine bewusste Abweichung schließt die Stelle aus. Danach wird dort der letzte Abgleich eingetragen.
- **Projektspezifische Regeln** stehen in eigenen Dateien mit dem Präfix `project-` (z. B. `.ai/standards/project-ui.md`), eingebunden wie jede Norm. Ausnahmen mit festem Ort: `brand.md` und `AGENTS.md` → Projekt. Alle anderen Normdateien bleiben wortgleich mit der Vorlage, außer bei einer bewussten Abweichung, die in `template-projects.md` eingetragen ist.

## Verbindliche Normen

Optionale Normen unter `.ai/standards/optional/` gelten erst nach Aktivierung. Vor dem ersten Baustein mit Server, API, Datenbank, Browser-Auslieferung oder GitHub-Abhängigkeiten prüfen, ob eine davon aktiviert werden muss, und das Aktivieren vorschlagen (Ablauf: `.ai/standards/README.md`).

@.ai/standards/definition-of-done.md
@.ai/standards/task-tracking.md
@.ai/standards/testing.md
@.ai/standards/security-and-errors.md
@.ai/standards/feature-docs.md
@.ai/standards/blueprints.md
@.ai/standards/brand.md
@.ai/standards/project-autonomy.md
@.ai/standards/project-code-style.md
@.ai/standards/project-localization.md
