# Ausgabe-Härtung

> **Inhalt:** Sichere Ausgabe von HTML, Text, Links, Weiterleitungen und E-Mail-Headern, ein Baustein je Schutz, Ausnahmen. Optionale Norm für Projekte, die gespeicherte oder fremde Inhalte anzeigen, verlinken oder versenden. Diese Regeln stehen nur hier.

## 1 — Jede Ausgabe schützt sich selbst

Die Stelle, die einen Wert ausgibt, macht ihn dort sicher, auch wenn er beim Speichern schon geprüft wurde. Gespeicherte Altwerte werden so bei der Anzeige unschädlich, ohne die Daten nachträglich bereinigen zu müssen.

## 2 — Was abgesichert wird

| Ausgabe | Schutz |
|---|---|
| HTML aus Nutzer- oder Fremdinhalt | Sanitizer mit Positivliste erlaubter Tags und Attribute |
| Text in HTML (Templates, E-Mails) | Escaping jedes eingesetzten Werts |
| Gespeicherte Links (`href`) | nur `http:`/`https:` (und bewusst erlaubte Schemata), alles andere neutralisieren |
| Weiterleitungen nach Login oder aus Parametern | nur app-interne Pfade |
| E-Mail-Header | Steuerzeichen (Zeilenumbrüche) entfernen, Anzeigenamen korrekt quoten |

## 3 — Ein Baustein je Schutz

Jeder Schutz existiert als ein Baustein im Code, der überall genutzt wird. Welche das sind, steht in `architecture.md`. Kein Escaping oder Sanitizing von Hand an einzelnen Stellen.

## 4 — Ausnahmen

Ausnahmen werden mit Ort und Begründung an einer zentralen Stelle festgehalten, nicht als stiller Sonderfall im Code.
