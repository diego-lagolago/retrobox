# Datentabellen: Der Inhalt bestimmt nie das Layout

> **Inhalt:** Stabiles Spaltenlayout, bindende Spaltenbreiten, Kürzen überlanger Werte, Teildarstellung (Virtualisierung, Nachladen) ohne Layoutänderung, kein stiller Rückfall, Prüfkriterium und Testpflicht. Optionale Norm für Projekte mit Datentabellen in der Oberfläche. Diese Regeln stehen nur hier.

Gilt für Tabellen, deren Zeilen sich während der Anzeige ändern können: Scrollen mit Teildarstellung, Nachladen, Blättern, Filtern, Sortieren, Live-Aktualisierung, Bearbeiten in der Zeile. Nicht für feste Lese-Tabellen (z. B. Schlüssel-Wert-Tabellen auf Detailseiten), Druck- und E-Mail-Tabellen.

Wie ein Projekt die Regeln technisch umsetzt (Komponente, Bibliothek, Stylesheet), steht in einer Projektnorm, die auf diese Datei verweist.

## Stabiles Spaltenlayout

- **Der Inhalt bestimmt nie das Spaltenlayout.** Jede Spalte hat eine vorgegebene Breite: eine Standardbreite oder die vom Anwender eingestellte. Die Länge der gerade angezeigten Werte ändert weder Spaltenbreiten noch Tabellenbreite.
- **Vorgegebene Breiten sind bindend.** Ändert ein Anwender eine Spalte, behalten alle anderen ihre Breite. Ist die Summe breiter als der verfügbare Platz, scrollt die Tabelle horizontal, statt Spalten zu stauchen. Übriger Platz darf verteilt werden, aber unabhängig vom Inhalt.
- **Überlange Werte werden in der Zelle gekürzt** („…“), nie umbrochen und nie durch eine breitere Spalte aufgefangen. Der vollständige Wert bleibt erreichbar, z. B. über eine breitere Spalte, die Detailansicht oder einen Tooltip.
- **Teildarstellung ändert das Layout nicht.** Wer nur einen Ausschnitt der Zeilen darstellt (Virtualisierung, Nachladen), ändert beim Scrollen weder Spaltenbreiten noch Zeilenhöhen.
- **Kein stiller Rückfall.** Fehlt einer Spalte die vorgegebene Breite, ist das ein Fehler, der im Test oder in der Entwicklung sichtbar wird. Die Tabelle wechselt nicht unbemerkt auf inhaltsabhängige Breiten.

## Nachweis

- **Prüfkriterium im Code-Review:** Kann sich die Breite einer Spalte oder der Tabelle ändern, wenn ein Wert ein- oder ausgeblendet wird (Scrollen, Filtern, Nachladen)? Dann ist das ein Finding.
- **Test:** Mindestens ein Browser-Test lädt eine Tabelle mit einem überlangen Wert außerhalb des sichtbaren Ausschnitts, scrollt ihn hinein und wieder hinaus und prüft, dass Tabellen- und Spaltenbreiten gleich bleiben.
