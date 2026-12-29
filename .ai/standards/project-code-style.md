# Code-Stil und Updatesicherheit

> **Inhalt:** Formatierung im Stil von Manic EMU, kleine Änderungen an fremden Dateien, eigener Code in eigenen Dateien, Xcode-Projekt, lokale Signierung. Projektspezifische Norm. Ziel: Updates aus dem Original (`Manic-EMU/ManicEMU`) lassen sich mit wenigen Konflikten übernehmen.

## Formatierung

- **Bestehender Code wird nicht umformatiert.** Einrückung, Leerzeichen, Zeilenumbrüche, Klammern und Kommentare bleiben, auch chinesische Kommentare und Leerzeichen am Zeilenende. Kein Formatierer über bestehende Dateien, kein Formatieren beim Speichern. Das ersetzt für dieses Projekt die Formatprüfung aus `testing.md` → Gate.
- **Neuer Code folgt dem Stil des Originals:** 4 Leerzeichen, keine Tabs, öffnende Klammer in derselben Zeile, frühes `guard`. Kommentare in neuem Code sind Englisch.
- **Neue Dateien** bekommen im Kopf die Zeile `// SPDX-License-Identifier: AGPL-3.0-or-later`, wie im Original.

## Änderungen klein halten

- **Eigene Funktionen liegen in eigenen Dateien.** In einer Datei des Originals steht nur der Anschluss, z. B. ein Aufruf oder ein Eintrag in einer Liste.
- Eine Datei des Originals wird nicht umbenannt, verschoben oder nebenbei aufgeräumt.
- `project.pbxproj`: nur die Zeilen committen, die zur Änderung gehören. Xcode schreibt dort oft Unbeteiligtes um.

## Lokale Signierung

Team, Bundle Identifier, App Group, iCloud-Container und Entitlements, die nur für das Bauen mit dem eigenen Apple-Konto geändert wurden, werden nicht mitcommittet.
