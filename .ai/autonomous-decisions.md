# Retrobox — Autonome Entscheidungen

> **Inhalt:** Von Agenten selbst getroffene Entscheidungen, die der Benutzer noch nicht gesehen hat. Regeln: [`project-autonomy.md`](./standards/project-autonomy.md).

## 1.1 Spiegelung zeigt dieselbe Anordnung wie das iPad (2026-12-30)

- **Entscheidung:** Das AirPlay-Layout in `updateDualScreenViews` gilt auf iPhone und iPad nur, wenn Mitgliedschaft, eingeschalteter Vollbildmodus und ein verbundener externer Bildschirm zusammenkommen. Das ist dieselbe Bedingung, unter der `updateAirPlay` das Spielbild auf den Fernseher legt.
- **Grund:** Das Soll verlangt das AirPlay-Layout nur, wenn das Spielbild wirklich auf dem Fernseher liegt. Ohne Mitgliedschaft bleibt das Fenster versteckt und das Bild auf dem Gerät, auch wenn der Vollbildschalter an ist (Voreinstellung).
- **Verworfen:** Nur den Vollbildschalter prüfen, wie der Befund der Roadmap es nahelegt. Ohne Mitgliedschaft bliebe das fehlerhafte Layout. Ebenfalls verworfen: prüfen, ob die Spielansicht gerade nicht in der Spielszene hängt. Beim Start des Vollbildmodus wäre die Ansicht kurz noch auf dem Gerät, das Layout würde springen.
- **Zurücknehmen:** In `PlayViewController.updateDualScreenViews` die iOS-Zeile wieder auf `ExternalSceneDelegate.isAirPlaying` setzen und Doku sowie Ist-Stand anpassen.

## Code-Review 1.1 (2026-12-30)

- **Entscheidung:** Die dauerhaft eingeschaltete AirPlay-Szene ab iOS 27 (`registerAirPlayScene`) und die Bugs 4 und 5 werden nicht als Review-Findings zu 1.1 geführt.
- **Grund:** Die Roadmap ordnet die Szenen-Anmeldung Aufgabe 1.2 zu. Bugs 4 und 5 ändern Cursor bzw. Meldungen, nicht die Anordnung der beiden Bildschirme. Die 1.1-Abnahme „Fernseher zeigt dasselbe wie das iPad“ bleibt der Geräteprüfung vorbehalten.
- **Verworfen:** Daraus kritische Findings machen, weil ohne Gerät nicht feststeht, ob die Spiegelung am versteckten Fenster scheitert.
- **Zurücknehmen:** Findings im Review-Dokument nachziehen, falls die Geräteprüfung zeigt, dass der Fernseher ohne Vollbildmodus nicht spiegelt.

## CR-Review 1.1 (2026-12-30)

- **Entscheidung:** CR-001 fügt in `documentation.md` genau den Satz „Der Schalter ist nach der Einrichtung eingeschaltet.“ ein, im Absatz mit dem Ort des Schalters. `.ai/features.md` bleibt unverändert. Die Anleitung nennt weder das Ausschalten zum Spiegeln noch die Mitgliedschaft.
- **Grund:** `feature-docs.md` verlangt Standardwerte in der Neueinrichtung. Ein gebundener Satz macht die Abnahme eindeutig. Der Ist-Stand beschreibt die beiden AirPlay-Modi bereits; Werte aus dem Code gehören nicht nach `features.md`. Der ausgeschaltete Zustand steht schon in der Anleitung. Debug- und Sideload-Builds schalten die Mitgliedschaft immer frei.
- **Verworfen:** Freie Formulierung; Standard zusätzlich in `features.md`; Hinweis „Zum Spiegeln den Schalter ausschalten“; Mitgliedschaft als Voraussetzung in der Anleitung.
- **Zurücknehmen:** Im Review-Dokument bei CR-001 Wortlaut, Einfügestelle oder Dateiumfang ändern und die CR-Umsetzung danach ausrichten.
