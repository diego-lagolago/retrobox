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
