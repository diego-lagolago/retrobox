# Anwenderdoku statt Erklärtexten in der App

> **Inhalt:** Keine Erklärtexte in der App, Bedienbarkeit (Namen, Tastatur, Kontrast), Anwenderdoku `documentation.md`: Umfang, Gliederung nach dem Navigationsbaum der App, Hilfe aus der App, Inhalt je Hilfeseite, Pflicht zum Nachziehen, Schreibweise (immer Neueinrichtung, keine Upgrade-Hinweise). Normative Datei. Diese Regeln stehen nur hier.

## Keine Beschreibungen in der App

Die Oberfläche zeigt Labels, Werte und Aktionen. Keine Erklärtexte, Anleitungen, Hinweisblöcke oder Checklisten zu Funktionen. Das gilt auch für Spikes und Prototypen.

Erlaubt sind: Feldlabels, Platzhalter mit Beispielwert, Fehlermeldungen direkt am Feld, kurze Bestätigungen nach einer Aktion.

## Bedienbarkeit

Ohne Erklärtexte tragen Beschriftung und Tastatur die Bedienung allein.

- **Pflicht:** Jedes Bedienelement hat einen Namen, den auch Hilfsmittel lesen können (sichtbares Label oder `aria-label` bei Icon-Buttons).
- **Pflicht:** Alles ist per Tastatur bedienbar, mit sichtbarem Fokus und sinnvoller Reihenfolge.
- **Leitlinie:** Kontrast nach WCAG 2.2 AA. Abweichungen sind erlaubt, wenn das Designsystem es so vorsieht.

## Was in der App fehlt, steht in `documentation.md`

Jede Erklärung, die sonst in der Oberfläche stünde, wird stattdessen in der Anwenderdoku geschrieben. Die App bleibt schlank, die Funktion bleibt nachvollziehbar.

- **Umfang:** Jede Funktion, die Anwender bedienen, hat einen Eintrag. Ausgenommen sind nur interne Umbauten ohne sichtbare Wirkung.

### Gliederung folgt der App

Die Anwenderdoku bildet den Navigationsbaum der App ab: dieselben Bereiche, dieselbe Verschachtelung, dieselbe Reihenfolge, dieselben Bezeichnungen wie in der Oberfläche. Beispiel: Liegen „Integration“ und „Datenhoheit“ in der App unter „Administration“, liegen sie in der Doku ebenso darunter. Ausnahme sind Tabs in einer Doku mit eigener Navigation (siehe dort).

- **Ablage:** `documentation.md` im Projekt-Root ist der Index und zeigt den Baum. Kleine Apps dürfen alles in dieser Datei führen. Sonst je Navigationsebene ein Ordner unter `docs/`, je Seite eine Datei. Datei- und Ordnernamen sind englisch (siehe `task-tracking.md` → Dateinamen), die Überschrift ist die exakte Bezeichnung aus der App. Beispiel: `docs/administration/data-sovereignty.md` mit der Überschrift „Datenhoheit“.
- **Ohne Navigation** (eine Oberfläche, Kommandozeile, API): Gliederung nach Bereichen der Oberfläche oder nach Arbeitsablauf.
- **Funktionen ohne eigenen Ort in der App** (Einrichtung, Hintergrundabläufe) stehen in einem eigenen Abschnitt „Einrichtung und Betrieb“ am Ende.
- **Tabs und Themen in einer Datei:** Hat eine App-Seite Tabs, sind die Tabs Abschnitte derselben Seitendatei: Tab = zweite Überschriftenebene, Thema im Tab = dritte, die Abschnitte des Themas = vierte. Ohne Tabs stehen Themen auf zweiter und ihre Abschnitte auf dritter Ebene.
- **Doku mit eigener Navigation** (z. B. Doku-Site mit Seitenleiste): Oberste Navigationsbereiche sind dauerhaft offen, tiefere Kategorien einklappbar. Ein Navigationsbereich erscheint, sobald darunter mindestens eine Hilfeseite liegt, auch wenn er selbst keine eigene Seite hat. Eine eigene Seite bekommt er nur mit echtem Inhalt zum Bereich selbst (siehe „Keine Platzhalter“). Jede App-Seite mit Hilfe wird eine einklappbare Kategorie. Ihre **Übersichtsseite** ist die Kategorieseite: Sie erklärt, wofür die App-Seite da ist, beschreibt die Aktionen ihrer Detailseiten mit und verlinkt die Funktions- und Themenseiten der Kategorie. Aktionen von Detailseiten bekommen keine eigene Hilfeseite. **Funktionsseiten** sind eigene Hilfeseiten in der Kategorie für Aufgaben, die von der Liste ausgehen (z. B. anlegen, Massenbearbeitung, Export). Tabs bilden keine eigene Navigationsebene: Jedes Thema eines Tabs ist eine eigene **Themenseite** direkt in der Kategorie. Navigationslabel und Überschrift lauten bei der Übersichtsseite wie die App-Seite, bei einer Funktionsseite wie die Funktion, bei einer Themenseite „‹Tab› • ‹Thema›“, bei einem Tab mit nur einem Thema „‹Tab›“. In der Hilfeseite stehen ihre Abschnitte auf zweiter Ebene. Ablage: Übersichtsseite `docs/<bereich>/<seite>/index.md`, Funktionsseite `docs/<bereich>/<seite>/<funktion>.md`, Themenseite `docs/<bereich>/<seite>/<tab>-<thema>.md`.

**Inhalt je Hilfeseite.** Jede Hilfeseite beantwortet, soweit es für die Funktion zutrifft:

- wofür die Funktion da ist,
- was vorher eingerichtet sein muss, mit Berechtigungen,
- wie sie benutzt wird, mit einem Beispiel,
- welche Fehlermeldungen auftreten können → Bedeutung → was zu tun ist,
- was die App bewusst nicht macht.

Es gibt keine festen Abschnittsnamen und keine feste Reihenfolge. Aufbau und Reihenfolge folgen der Aufgabe der Leser. Überschriften benennen konkret ihren Inhalt, z. B. „App registrieren“, „Verbindung einrichten“, „Verbindungsprobleme beheben“. Was nicht zutrifft, entfällt ohne leere Überschrift.

### Hilfe aus der App

Gilt für Apps mit Oberfläche. Wo Symbol, Eintrag, Zuordnung und Test im Projekt liegen, steht in `architecture.md`.

- **Ein Hilfe-Symbol fest im App-Rahmen** (z. B. Kopfzeile), nicht auf einzelnen Seiten. Hat die App mehrere Rahmen (z. B. Verwaltung und Kundenportal), hat jeder Rahmen sein eigenes Symbol. Es schaut in der Zuordnung nach, ob es für die aktuelle Seite eine Hilfeseite gibt, und wird nur dann eingeblendet. Ohne Hilfeseite bleibt es unsichtbar. Detailseiten erben die Hilfe ihrer Listenseite.
- **Fester Eintrag „Hilfe“** an einer immer sichtbaren Stelle (z. B. Benutzermenü oder Kopfzeile), der den Index der Anwenderdoku öffnet.
- **Keine Platzhalter:** Eine Hilfeseite entsteht nur mit echtem Inhalt, mindestens wofür die Funktion da ist und wie sie benutzt wird. Für eine Seite ohne eigene Hilfe wird keine Hilfeseite angelegt.
- **Feste Zuordnung an einer Stelle im Code.** Wird eine Hilfeseite oder eine App-Seite mit Hilfe angelegt, verschoben, umbenannt oder entfernt, wird die Zuordnung im selben Commit mitgepflegt. Das Ziel kommt nur aus der Zuordnung, nie aus Daten.
- **Mehrere Hilfeseiten je App-Seite:** Die Zuordnung zielt auf die Übersichtsseite der App-Seite.
- **Automatisch geprüft:** Ein Test stellt sicher, dass jedes Ziel existiert und jede Hilfeseite verlinkt ist.

## Doku und Funktion bleiben deckungsgleich

- **Jede Änderung an einer Funktion für Anwender zieht die Anleitung im selben Commit nach.** Gemeint ist alles, was Anwender sehen oder erleben: Abläufe, Felder, Optionen, Standardwerte, Meldungstexte, Tastenkürzel, Voraussetzungen. Das gilt auch für Bugfixes, die sichtbares Verhalten ändern.
- **Neue Funktion → neuer Eintrag. Entfernte Funktion → Eintrag löschen.** Umbenennungen in der Oberfläche werden in der Anleitung übernommen.
- **Navigation geändert** (Seite verschoben, umbenannt, entfernt): Die Doku-Struktur zieht im selben Commit mit.
- **Prüfschritt vor „fertig“:** steht in `definition-of-done.md`, Punkt „Anwenderdoku“.
- **Planung:** Jede Aufgabe, die eine Funktion für Anwender berührt, hat das Abnahmekriterium „`documentation.md` entspricht dem neuen Verhalten“.
- **Code-Review:** Eine Änderung an sichtbarem Verhalten ohne passende Änderung an `documentation.md` ist ein Finding.

## Schreibweise

- Aus Sicht der Anwender, kein Handbuch. Keine Code-Namen (Funktionen, Dateien, Tabellen).
- Meldungstexte und Beschriftungen aus dem Code übernehmen, nicht aus dem Gedächtnis.
- Keine Zähler und Versionsnummern im Text.
- **Immer Neueinrichtung des aktuellen Stands.** Jede Anleitung (Bedienung, Administration, Einrichtung) beschreibt den aktuellen Funktionsumfang so, als würde die App heute vollständig neu eingerichtet. Voraussetzungen, Pflichtfelder und Berechtigungen stehen direkt da.
  - **Nicht erlaubt:** Formulierungen, die einen früheren Stand voraussetzen („wie bisher“, „neu“, „jetzt auch“, „seit Version …“, „nach dem Update …“, „Bestandskunden müssen …“), behobene Fehler und Migrationshistorie.
  - **Erlaubt:** wiederkehrende Betriebsaufgaben wie Secret wechseln oder Fehlersuche, beschrieben als aktuelle Aufgabe.
- **Hinweise für bestehende Installationen** (Umstieg, Migration, geänderte Einstellung) stehen nie in der Anleitung, sondern in einer separaten Ankündigung: der Release-Notiz im annotierten Tag (siehe `AGENTS.md` → Deploy), bei nötigen Handgriffen zusätzlich einer Anleitung unter `.ai/manual-tasks/`. Historische Entscheidungen und Migrationen stehen in `architecture.md` → Entscheidungen oder im Archiv.
