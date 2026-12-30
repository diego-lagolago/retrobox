# Autonomes Arbeiten

> **Inhalt:** Agenten entscheiden selbst statt nachzufragen, die wenigen Ausnahmen, Protokoll der Entscheidungen, Umgang mit Blockaden und Prüfungen am Gerät. Projektspezifische Norm. Sie geht den Nachfrage-Regeln in `AGENTS.md`, den übrigen Normen und den Skills vor.

## Grundsatz

- **Der Benutzer wird so wenig wie möglich gefragt.** Alle sieben Schritte der Roadmap laufen ohne ihn, auch Plan-Review, Code-Review und CR-Review.
- **Verlangt ein Skill oder eine Norm eine Rückfrage,** entscheidet der Agent selbst: Möglichkeiten abwägen, die beste wählen, protokollieren, weiterarbeiten.
- **Maßstab, in dieser Reihenfolge:** Entscheidungen des Benutzers in `roadmap.md` und `architecture.md`, keine Daten verlieren, leicht rückgängig zu machen, wenig Änderung am Original, einfachste Lösung.
- Die Analyse vor der Umsetzung (`AGENTS.md`) entfällt nicht. Ihr Ergebnis steht im Plan statt in einer Rückfrage.

## Ausnahmen

Ohne den Benutzer geht nur Folgendes nicht:

- Vorhandene Spiele, Spielstände oder Cloud-Daten würden unwiderruflich gelöscht oder überschrieben, und es gibt keinen Weg mit Sicherung.
- Kosten, neue Konten, Zugangsdaten oder Forks im Konto des Benutzers.
- Handgriffe an seinem Mac oder seinen Geräten.
- Änderungen an Normen (siehe `AGENTS.md` → Normen ändern).

Regeln zu Secrets und zu schreibenden Aktionen in Fremdsystemen (`security-and-errors.md`) gelten unverändert.

## Blockaden

- Eine Ausnahme hält nur den betroffenen Schritt an, nicht den Lauf. Die Zelle bekommt `⏸ wartet`, der Grund steht bei der Aufgabe. Danach geht es mit der nächsten Aufgabe weiter, die nicht davon abhängt.
- Offene Punkte werden gesammelt und einmal am Ende gemeldet.

## Prüfungen am Gerät

- Fehlt nur die Prüfung am Gerät, läuft die Kette weiter. Die Prüfschritte stehen in `.ai/manual-tasks/device-checks.md`, je Aufgabe ein Abschnitt.
- Die Meldung nennt solche Aufgaben „umgesetzt, am Gerät ungeprüft“, nie „bestätigt“.
- Ein Roadmap-Abschnitt wandert erst nach `roadmap-done.md`, wenn seine Prüfungen bestätigt sind.

## Protokoll der Entscheidungen

- Jede selbst getroffene Entscheidung, die der Benutzer vielleicht anders sähe, steht in `.ai/autonomous-decisions.md`: Aufgabe, Datum, Entscheidung, Grund, verworfene Möglichkeit, wie man sie zurücknimmt. Rein technische Kleinigkeiten gehören nicht hinein.
- Architekturentscheidungen stehen wie bisher in `architecture.md`, im Protokoll steht nur ein Verweis.
- **Am Ende jedes Laufs** gibt der Agent die neuen Entscheidungen im Chat aus, die wichtigste zuerst, damit der Benutzer eingreifen kann.
- Hat der Benutzer einen Eintrag bestätigt oder geändert, wird er aus dem Protokoll entfernt.
