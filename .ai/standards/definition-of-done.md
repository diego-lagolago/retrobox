# Definition of Done

> **Inhalt:** Prüfliste, wann eine Aufgabe fertig ist: Abnahme, Tests, Doku, Ist-Stand, Tracking, Nebenbefunde, Begrenzungen. Normative Datei, einzige Stelle für „fertig“. Andere Normen beschreiben, wie etwas gemacht wird.

Eine Aufgabe (Roadmap-Aufgabe, Aufgabe aus einem Plan oder Bugfix) ist erst fertig, wenn jeder Punkt erfüllt ist. Vor der Meldung „fertig“ die Liste der Reihe nach durchgehen. Die Meldung nennt je Punkt kurz das Ergebnis oder „entfällt“ mit Grund.

1. **Abnahme:** Jedes Abnahmekriterium der Aufgabe ist erfüllt und einzeln bestätigt.
2. **Tests vorhanden:** Neue oder geänderte Logik hat neue oder angepasste Tests, inklusive des Falls, der sie am ehesten bricht (Grenzwert, leere Daten, Fremdsystem nicht erreichbar, wiederholter Aufruf). Bei einem Bugfix gibt es einen Regressionstest, der das Fehlerbild nachstellt und vor dem Fix rot war (oder am Eintrag die Begründung, warum nicht, und die manuelle Prüfung).
3. **Betroffene Tests grün:** Die Tests der geänderten Dateien und ihrer direkten Aufrufer sind ausgeführt und grün. Die volle Prüfung (`check`) ist nicht nötig, sie läuft beim Deploy. Ist ein Test absichtlich rot, weil eine Folgeaufgabe darauf aufbaut, steht er mit Verweis auf diese Aufgabe in der Meldung. Kein `.skip` oder `.only` im Code.
4. **`tests.md`:** Neue, geänderte oder entfernte Tests sind eingetragen, mit abgedeckter Funktion und geprüfter Wirkung.
5. **Anwenderdoku:** In `documentation.md` ist nach jeder geänderten Funktion gesucht und jeder Satz gegen das neue Verhalten gelesen. Was nicht mehr stimmt, ist ersetzt. Neue Funktion hat einen Eintrag, entfernte Funktion keinen mehr. Die Gliederung entspricht dem Navigationsbaum der App. Die Anleitung beschreibt die Neueinrichtung des aktuellen Stands, ohne Hinweise auf frühere Stände. Was bestehende Installationen tun müssen, steht in der Release-Notiz.
6. **Ist-Stand:** `features.md` und bei Bedarf `architecture.md` beschreiben den neuen Stand. Überholte Aussagen sind ersetzt, nicht ergänzt.
7. **Tracking:** Die Zelle des erledigten Schritts in `roadmap.md` trägt das Datum (bei Plan und Code-Review mit Link), offene Aufgaben im Aufgabendokument sind abgehakt (`- [✅] (JJJJ-MM-TT)`). Ein fertiger Roadmap-Abschnitt ist nach `roadmap-done.md` verschoben. Bei einem Bug stehen Fix, Datum und Regressionstest am Eintrag, und der Eintrag ist nach `bugs-done.md` verschoben, mit Referenzzeile in `bugs.md`.
8. **Nebenbefunde:** Was nebenbei aufgefallen ist, steht in `bugs.md` oder `backlog.md` und ist nicht ungefragt miterledigt.
9. **Begrenzungen offen:** Was nicht ausgeführt oder nicht vollständig gelesen wurde, steht ausdrücklich in der Meldung: abgeschnittene Ausgaben, nur teilweise bearbeitete Suchtreffer, ungelesene Dateien, übersprungene Prüfungen. Kein Erfolg melden, wo nur ein Teil geprüft ist.

Danach committet der Agent die Aufgabe (siehe `AGENTS.md` → Git).
