# Tests gehören zu jeder Änderung

> **Inhalt:** Testpflicht, Fehlerpfade, Nachweis vor „fertig“, Determinismus, Integrität, Bugfix mit rotem Test, Gate vor dem Deploy, Pflege von `tests.md`. Normative Datei. Diese Regeln stehen nur hier.

Tests sind keine Nacharbeit. Sie kommen im selben Commit wie der Code.

## Pflicht

- **Logik geändert → Test geändert oder neu.** Gilt für Geschäftslogik, Datenzugriff, Validierung und Hilfsfunktionen. Wo die Tests liegen und wie sie heißen, steht in `.ai/tests.md` → Konvention.
- **Fehlerpfade mittesten.** Für geänderte Logik mindestens den Fall testen, der sie am ehesten bricht: Grenzwert, leere Daten, Fremdsystem nicht erreichbar oder Zeitüberschreitung, wiederholter Aufruf.
- **Datenschema geändert → Testdaten prüfen.** Fixtures und Factories an das neue Schema anpassen, nicht um den Fehler herum arbeiten. Ein grüner Test gegen veraltete Testdaten ist schlechter als ein roter.
- **Reine Oberflächenänderungen** (Styles, Texte, Layout) brauchen keinen neuen Test, dürfen aber keinen bestehenden brechen.

## Nachweis

- Welche Tests vor „fertig“ laufen müssen, steht in `definition-of-done.md`.
- **Funktioniert = betroffene Tests grün.** Ein Screenshot oder ein Klick in der laufenden App ergänzt den Nachweis, ersetzt ihn aber nicht. Wo sich Verhalten schwer per Unit-Test prüfen lässt, einen Integrationstest schreiben.
- **Umbenennen oder Entfernen:** alle Vorkommen zuerst über Typprüfung oder die Umbenennungsfunktion des Editors finden, danach per Textsuche in Strings, Meldungstexten und Doku.
- **Eine Textsuche im Quellcode** (`expect(src).toContain(…)`) ist kein Verhaltensnachweis. Der Test ruft den Code auf und prüft die Wirkung.

## Determinismus

- **Tests rufen nie echte Fremdsysteme auf und schreiben nie in produktive Konten.** Die Anbindung (z. B. API- oder MCP-Client) liegt hinter einer eigenen Schnittstelle und wird im Test ersetzt.
- Zeit, Zufall und Zeitzone werden im Test fest gesetzt. Tests hängen nicht von ihrer Reihenfolge ab.
- **Wackelnder Test** (mal rot, mal grün ohne Codeänderung): nicht durch Wiederholen grün melden. Ursache beheben oder als Bug in `bugs.md` eintragen.

## Integrität

- **Ein roter Test wird über den Code grün, nicht über den Test.** Assertions lockern, Tests löschen oder überspringen nur, wenn sich das geforderte Verhalten bewusst geändert hat. Die Meldung nennt dann, welcher Test warum angepasst wurde.
- Kein `.skip`, `.only` oder Ähnliches im Commit. Ein absichtlich roter Test, auf den eine Folgeaufgabe aufbaut, bleibt sichtbar rot und wird in der Meldung genannt (siehe Nachweis).
- Produktivcode erkennt keine Testeingaben und enthält keine auf Tests zugeschnittenen Sonderfälle.
- Hält ein Agent einen Test für falsch, fragt er nach, statt ihn umzubauen.

## Bugs

- **Erst reproduzieren, dann beheben:** Vor dem Fix einen Test schreiben, der das Fehlerbild aus `bugs.md` nachstellt und rot ist. Der Fix macht ihn grün. Dieser Test ist der Regressionstest am Eintrag.
- Lässt sich der Fehler nicht automatisiert nachstellen, steht am Eintrag „Regressionstest: keiner, weil …“ und die manuelle Prüfung, mit der der Fix bestätigt wurde.

## Gate

- **`check` ist Pflicht vor jedem Deploy:** Formatprüfung, Lint, Typprüfung, alle Tests, schnelle Prüfungen zuerst. Ausgelöst wird es durch `deploy` (siehe `AGENTS.md` → Versionierung → Deploy): in der CI/CD-Pipeline, ohne CI lokal.
- Ist `check` rot, gibt es kein Deploy.
- Commits und einzelne Aufgaben brauchen kein grünes `check`.
- Formatierung wird nicht von Hand korrigiert, sondern mit dem Formatierer des Projekts.

## `.ai/tests.md`

- Jeder neue oder entfernte Test wird im selben Commit in `.ai/tests.md` eingetragen: (a) welche Funktion er abdeckt, (b) was er prüft, in Klartext (z. B. „Fälligkeit in der Vergangenheit → überfällig“, nicht „testet getStatus“).
- Wird eine getestete Funktion umbenannt oder verschoben, den Eintrag mitziehen.
- Keine Testanzahlen in der Datei. Die Zahl steht im letzten Testlauf.
- Ziel: Wer `tests.md` überfliegt, versteht das Sicherheitsnetz, ohne die Testdateien zu öffnen.
