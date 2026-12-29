# Invarianten: Die Prüfung im Code ist die Meldung, die Datenbank ist die Garantie

> **Inhalt:** Regeln, die gleichzeitige Anfragen verletzen können, werden in der Datenbank abgesichert. Mittel, Muster bei Nebenläufigkeit, Migrationen. Optionale Norm für Projekte mit eigener Datenbank und gleichzeitigen Schreibzugriffen. Diese Regeln stehen nur hier.

Jede Regel der Form „dieser Zustand darf nicht entstehen“, die zwei gleichzeitige Anfragen verletzen können, braucht eine Absicherung in der Datenbank. Ein Lesen vor dem Schreiben liefert nur die freundliche Fehlermeldung, keine Garantie: Zwei Anfragen sehen beide „frei“ und schreiben beide.

**Kein Ermessen nach Wahrscheinlichkeit.** Entweder die Regel hat eine Absicherung, oder sie gilt als unfertig.

## Wie abgesichert wird

Die härteste passende Variante:

| Mittel | Wann |
|---|---|
| Unique-Constraint (auch partiell) | Dubletten, „höchstens ein offener Eintrag“ |
| Fremdschlüssel mit bewusster Löschregel | Zugehörigkeit, die der Code allein nicht halten kann |
| Check-Constraint | Widersprüche innerhalb einer Zeile |
| Zeilensperre (`SELECT … FOR UPDATE`) in derselben Transaktion | Zählungen und Reihenfolgen, für die kein Constraint greift |

Die Prüfung im Code bleibt daneben und liefert den Klartext. Verletzt eine Anfrage den Constraint, wird das auf eine verständliche Meldung abgebildet, nicht als Serverfehler durchgereicht.

## Was kein Ersatz ist

- Ein Lesen vor dem Schreiben ohne Sperre oder Constraint.
- Eine Sperre in der Oberfläche (deaktivierter Button, Bestätigungsdialog).
- Ein Kommentar ohne Gegenstück im Schema.

## Muster bei Nebenläufigkeit

- **Freigeben nur mit Besitznachweis:** Sperren und Claims speichern einen Zeitstempel. Freigegeben wird nur bei Gleichheit, damit ein abgelöster Lauf nicht den neueren freigibt.
- **Erst anlegen, dann löschen:** Beim Ersetzen zuerst das neue Objekt erzeugen, dann das alte löschen.

## Migrationen

- Die Absicherung kommt in **dieselbe** Migration wie die Tabelle oder Spalte. Ein nachgereichter Constraint lässt das Fenster offen.
- Datenübernahmen sind wiederholbar: Spalte zuerst ohne Pflicht anlegen, nur leere Zeilen befüllen, danach Standardwert und Pflicht setzen.
