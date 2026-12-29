# Eingabevalidierung an der Vertrauensgrenze

> **Inhalt:** Prüfung aller Werte von außen vor dem Schreiben, erlaubte Werte aus einer Quelle, gemeinsame Bausteine, Fehlerverhalten, Testpflicht. Optionale Norm für Projekte mit Server, API oder anderen Schreibpfaden, die Werte von außen annehmen. Diese Regeln stehen nur hier.

## 1 — Die Oberfläche ist nie die Vertrauensgrenze

Jeder Schreibpfad (Server-Funktion, API-Route, Kommando), der einen Wert von außen übernimmt, prüft ihn **vor** dem schreibenden Teil mit einem Schema oder einem zentralen Parser. Dropdown, Maximalwerte, Client-Regex und deaktivierte Felder begrenzen nur die Oberfläche. Der Schreibpfad ist auch direkt aufrufbar.

## 2 — Erlaubte Werte aus einer Quelle

Erlaubte Werte (Status, Kategorien, Optionen) stehen an genau einer Stelle im Code. Formular und Server nutzen dieselbe Konstante, keine zweite Liste.

## 3 — Gemeinsame Bausteine

Wiederkehrende Prüfungen (Datum, Beträge, URLs, IDs) gibt es je einmal als Baustein. Welche das sind und wo sie liegen, steht in `architecture.md`.

## 4 — Fehlerverhalten

Ungültige Eingabe → Ablehnung mit Fehlermeldung in Klartext. Nie ein Feld still leeren oder kürzen und nie einen rohen Datenbankfehler als normalen Weg für Eingabefehler.

## 5 — Testpflicht

Je neuem oder geändertem Schreibpfad ein Test, der ihn direkt mit einem manipulierten Wert aufruft (nicht über die Oberfläche) und prüft: Ablehnung **und** unveränderte Daten.
