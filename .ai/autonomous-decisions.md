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

## 1.2 Bild wechselt zuverlässig, Plan (2026-12-30)

- **Entscheidung:** „Menü“ in der Abnahme von 1.2 ist das Spielmenü bei laufendem Spiel. Verbinden und Trennen in der Spiel-Bibliothek zählt als „vor dem Spiel“.
- **Grund:** `PlayViewController` und damit `updateAirPlay` existieren nur während eines Spiels. Die Roadmap nennt „vor dem Spiel, im Spiel und im Menü“ als drei Lagen.
- **Verworfen:** Menü als Einstellungen der App. Die Sammlung ohne Spiel ist schon „vor dem Spiel“.
- **Zurücknehmen:** Im Plan `.ai/feature-tasks/airplay-picture-handoff.md` die Begriffsdefinition und die Geräte-Schritte anpassen.

- **Entscheidung:** Auf Verbinden wartet die App auf jeder iOS-Version eine Runde der Hauptschleife und ruft `updateAirPlay` zusätzlich aus `ExternalSceneDelegate.willConnectTo` und `sceneDidDisconnect` auf. Der Rückhol-Zweig prüft `airPlayViewController` nicht mehr. Nach `didActivate` folgt `updateAirPlay`. `PlayViewController` beobachtet `Settings.airPlay`.
- **Grund:** Der Code setzt Delegate-Zustand erst in `willConnectTo` und holt das Bild nur zurück, wenn der schwache Controller noch existiert. Delta wartet ab iOS 27 eine Runde. Die Header sichern keine Reihenfolge. Der Schalter und der Hintergrund rufen `updateAirPlay` heute nicht auf. Die Abnahme verlangt jedes Mal den richtigen Ort, auch nach dem Hintergrund.
- **Verworfen:** Nur auf iOS 27 warten wie Delta; feste Verzögerung in Sekunden; nur die Notification ohne Delegate-Aufruf; Rückholen weiter an den Controller binden; E-7 in 1.2 umsetzen.
- **Zurücknehmen:** Die Tasks T-001 bis T-004 im Plan und später den Code auf den vorherigen Aufrufpfad setzen.

- **Entscheidung:** Ab iOS 27 folgt `UISceneAccessoryRegistration.isEnabled` Mitgliedschaft und Vollbildmodus. Die Registrierung selbst bleibt an Start und Ende des Spiels gebunden. `Info.plist` bleibt.
- **Grund:** Der Code setzt `isEnabled` fest auf `true`. Delta schaltet die Anmeldung mit seiner Einstellung. Ohne Vollbildmodus soll die Spiegelung aus 1.1 möglich bleiben. Unter iOS 27 gibt es diese API nicht.
- **Verworfen:** Weiter immer anmelden; die Registrierung bei jedem Umschalten neu anlegen und abmelden; `Info.plist` schon jetzt umbauen, bevor ein Gerät zeigt, dass die Spiegelung sonst scheitert.
- **Zurücknehmen:** In T-005 wieder fest `isEnabled = true` setzen.

- **Entscheidung:** 1.2 ändert keine Submodule, legt keine neue Swift-Datei an und lässt Bugs 4 und 5 sowie E-7 unberührt.
- **Grund:** Größe, Lage, Verbinden und Trennen gehen laut `architecture.md` in der App. E-7 ist Auftrag von 2.3. Bugs 4 und 5 ändern Cursor und Meldungen.
- **Verworfen:** Fork von Libretro oder DeltaCore; eigene Hilfsdatei; Bug 4 oder 5 in 1.2 mitziehen; iPad im Vollbildmodus schon jetzt das Spiel zeigen lassen.
- **Zurücknehmen:** Plan um die zurückgestellten Punkte erweitern.

## 1.2 Bild wechselt zuverlässig, Plan-Review (2026-12-30)

- **Entscheidung:** Externe Szenen erkennt der Plan über `notification.object as? UIScene` und `session.role`: ab iOS 16 `.windowExternalDisplayNonInteractive`, darunter `.windowExternalDisplay`, dieselbe Verzweigung wie in `AppDelegate.configurationForConnecting`.
- **Grund:** Die Rollen stehen im iOS-27-SDK, in der Apple-Dokumentation und bereits im AppDelegate. `UIWindowScene` hat keine Eigenschaft `role`. Der Delegate-Typ ist beim Verbinden wegen der unsicheren Reihenfolge ungeeignet.
- **Verworfen:** `UIWindowScene.role` lesen; nur den Delegate-Typ prüfen; nur die veraltete Rolle `.windowExternalDisplay`; Erkennung allein über `ExternalSceneDelegate.externalWindow`.
- **Zurücknehmen:** In T-002 und T-004 des Plans die Erkennung ersetzen.

- **Entscheidung:** Connect und Disconnect warten in den Beobachtern je eine Runde der Hauptschleife. `updateAirPlay` darf von Notification und Delegate nacheinander laufen und muss denselben Endzustand setzen.
- **Grund:** Die Header sichern keine Reihenfolge. T-001 macht das Zurückholen unabhängig vom Controller. Der Vollbild-Zweig muss das Bild weiter erneut einsetzen, weil Skalierung und Layout denselben Einstieg nutzen.
- **Verworfen:** Nur Connect verzögern; feste Sekundenwartezeit; den zweiten Aufruf unterdrücken.
- **Zurücknehmen:** In T-001 und T-002 die Idempotenz bzw. die Disconnect-Verzögerung streichen.

- **Entscheidung:** `.ai/features.md` bleibt nach 1.2 unverändert. T-006 schreibt `device-checks.md` und ändert `roadmap.md` nicht.
- **Grund:** `features.md` beschreibt die beiden AirPlay-Modi bereits; 1.2 macht den bestehenden Wechsel zuverlässig, ohne eine Ist-Stand-Aussage falsch zu machen. Eine Chronik gehört nicht in den Ist-Stand. Die Roadmap-Zeile für die Geräteprüfung setzt der Orchestrator.
- **Verworfen:** Einen Satz „wechselt zuverlässig“ in `features.md`; T-006 die Prüfzeile in `roadmap.md` eintragen lassen.
- **Zurücknehmen:** T-006 um die jeweilige Dateiänderung ergänzen.

- **Entscheidung:** Die Geräteprüfung schaltet den Vollbildmodus vor dem Spielstart. Ein Live-Umschalten bei laufendem Spiel bleibt Code-Abnahme von T-003.
- **Grund:** `PlayViewController` wird als Vollbild präsentiert und verdeckt Einstellungen → Erweitert. In `ManicEmuDebug` ist die Mitgliedschaft immer frei, die Nachfrage erscheint nicht. Der Schalter gehört nicht ins Spielmenü.
- **Verworfen:** Den Schalter ins Spielmenü legen; die Prüfung so lassen, als seien die Einstellungen während des Spiels erreichbar.
- **Zurücknehmen:** Schritt 6 in Plan und später in `device-checks.md` anpassen, falls die Oberfläche den Schalter während des Spiels zeigt.

- **Entscheidung:** Offene Plan-Aufgaben bleiben `- [ ]`. `plan-run` setzt `- [✅] (JJJJ-MM-TT)` nach `task-tracking.md`.
- **Grund:** Die Projektnorm geht dem allgemeinen Skill voraus, der `- [x]` nennt. Ohne diese Festlegung kann `plan-run` stocken.
- **Verworfen:** `- [x]` ohne Datum; Checkboxen schon im Review auf erledigt setzen.
- **Zurücknehmen:** Den Abschnitt „Aufgaben-Markierung“ im Plan ändern.

## CR-Review 1.1 (2026-12-30)

- **Entscheidung:** CR-001 fügt in `documentation.md` genau den Satz „Der Schalter ist nach der Einrichtung eingeschaltet.“ ein, im Absatz mit dem Ort des Schalters. `.ai/features.md` bleibt unverändert. Die Anleitung nennt weder das Ausschalten zum Spiegeln noch die Mitgliedschaft.
- **Grund:** `feature-docs.md` verlangt Standardwerte in der Neueinrichtung. Ein gebundener Satz macht die Abnahme eindeutig. Der Ist-Stand beschreibt die beiden AirPlay-Modi bereits; Werte aus dem Code gehören nicht nach `features.md`. Der ausgeschaltete Zustand steht schon in der Anleitung. Debug- und Sideload-Builds schalten die Mitgliedschaft immer frei.
- **Verworfen:** Freie Formulierung; Standard zusätzlich in `features.md`; Hinweis „Zum Spiegeln den Schalter ausschalten“; Mitgliedschaft als Voraussetzung in der Anleitung.
- **Zurücknehmen:** Im Review-Dokument bei CR-001 Wortlaut, Einfügestelle oder Dateiumfang ändern und die CR-Umsetzung danach ausrichten.

## CR-Review 1.2 (2026-12-30)

- **Entscheidung:** Die Bewertung „Keine Findings“ bleibt. Es wird keine CR-ID nachgezogen. Die CR-Umsetzung ändert nichts: Status der Dummy-Zeile bleibt `–`, App-Code und Doku bleiben, die Geräteprüfung 1.2 bleibt außerhalb.
- **Grund:** Gezielter Abgleich gegen Plan-Abnahme T-001 bis T-006, Roadmap-Abnahme 1.2 und Übersetzbarkeit hat keine echte Lücke gefunden. `plan-run` braucht bei 0 Findings die ausdrückliche Aussage, dass nichts umzusetzen ist. Bug 6, E-7, Bugs 4 und 5 sowie die Gerätewirkung gehören nicht in die CR-Umsetzung.
- **Verworfen:** CR-001 für Stil, Duplizierung, Tests oder die verkürzte DEBUG-Formulierung zu `isMember`; Bug 6 oder die Geräteprüfung als Finding; die Dummy-Zeile löschen oder auf `behoben` setzen; Ungeprüft-Punkte in der CR-Umsetzung abarbeiten.
- **Zurücknehmen:** Im Review-Dokument `.ai/code-review-airplay-picture-handoff-2026-12-30.md` eine CR-ID ergänzen oder die Hinweise für die CR-Umsetzung ändern.
