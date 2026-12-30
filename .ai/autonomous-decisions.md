# RetroBox — Autonome Entscheidungen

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

## 2.3 Prototyp: Spielbild auf beiden Geräten, Plan (2026-12-30)

- **Entscheidung:** Der Prototyp lässt `gameMetalView` im Vollbildmodus auf dem iPad und versucht zuerst eine App-Kopie ohne Libretro-Fork. `LibretroCore.snapshot` ist kein Live-Weg. Ein Libretro-Fork wird erst Benutzer-Schritt, wenn die Geräteprüfung zeigt, dass kein App-Kandidat ein laufendes Fernseherbild liefert oder die Kopie das Spiel bremst.
- **Grund:** Eine View kann nicht in zwei Fenstern liegen. `snapshot` pausiert in `ui_cocoatouch.m`. Öffentliche Aufnahme über `asImage` / Layer ist im Code möglich, Sichtbarkeit und Tempo sind ungemessen. Roadmap und Architektur verlangen zuerst die Prüfung in der App. Forks legt nur der Benutzer an.
- **Verworfen:** Sofort einen Fork verlangen; `snapshot` je Frame aufrufen; interne Libretro-Funktionen aus der App aufrufen; das heutige Umhängen der View als Prototypziel lassen.
- **Zurücknehmen:** Im Plan `.ai/feature-tasks/airplay-simultaneous-picture.md` T-003 und T-004 auf den heutigen Umzug bzw. auf einen Fork-Schritt zurücksetzen.

- **Entscheidung:** Citra versucht zuerst den öffentlichen Zweit-Layer `allocateMetalLayer(..., isSecondary: true)`, sonst die Kopie des lebenden iPad-Fensters. Das Citra-Framework wird nicht neu gebaut. Azahar folgt dem Libretro-Weg.
- **Grund:** Citra liegt nur als Framework vor. Der Header nennt einen Zweit-Layer, die App nutzt ihn nicht. `snapShotFor3DS` liest das lebende Fenster ohne Pause. Azahar ist `defaultCore == 1` und Libretro.
- **Verworfen:** Citra wie Libretro über `snapshot`; das Framework in 2.3 neu bauen; Azahar und Citra auf denselben Aufruf legen.
- **Zurücknehmen:** T-005 im Plan auf nur einen der beiden Citra-Wege beschränken.

- **Entscheidung:** Solange das Spielbild auf dem iPad liegt, gilt dort die Skin-Anordnung. Das AirPlay-Layout in `updateDualScreenViews` gilt auf dem iPad dann nicht. Der melonDS-Cursor erscheint im Prototyp nicht allein wegen `isAirPlaying`.
- **Grund:** E-7 verlangt beide Bildschirme und Bedienung auf dem iPad. Das AirPlay-Layout würde die iPad-Anordnung ersetzen. Bug 4 beschreibt den Cursor bei verbundenem AirPlay; auf dem iPad-Touchscreen stört er den Stift.
- **Verworfen:** AirPlay-Layout auf dem iPad lassen; Bug 4 vollständig in 2.3 beheben, auch für die Spiegelung.
- **Zurücknehmen:** In T-003 die Layout- und Cursor-Sätze streichen.

- **Entscheidung:** Tempo misst der Benutzer am Gerät. Der Agent baut nur eine DEBUG-Messhilfe. Fehlende Werte bleiben im Plan `? wartet`. 2.2 und 2.1 passt erst T-008 als Folge an. `.ai/roadmap.md` bleibt in diesem Lauf unverändert.
- **Grund:** Ohne Gerät gibt es keine Messung. Die Roadmap verlangt gemessene Werte, nicht geschätzte. Der Orchestrator setzt die Roadmap-Zellen. Tests sind ausgesetzt.
- **Verworfen:** Tempo aus früherer Recherche übernehmen; 2.2 und 2.1 im Plan vorweg umschreiben; die Roadmap in T-008 ändern.
- **Zurücknehmen:** T-006 bis T-008 und den Abschnitt „Nach dem Prototyp“ im Plan anpassen.

- **Entscheidung:** Neue Dateien für Kopie, Fernseheranzeige und Messhilfe, Eintrag in den fünf iOS-Targets und in `TV_EXCLUDED_BASE`. Submodule unverändert. `plan-run` setzt `- [✅] (JJJJ-MM-TT)`.
- **Grund:** Eigener Code in eigene Dateien. AirPlay-Dateien gehören nicht auf Apple TV. Die Projektnorm geht `- [x]` vor.
- **Verworfen:** Die Kopie nur in `PlayViewController.swift`; neue Dateien auch ins Apple-TV-Target; `- [x]` ohne Datum.
- **Zurücknehmen:** T-002 und den Abschnitt „Aufgaben-Markierung“ im Plan ändern.

## 2.3 Prototyp: Spielbild auf beiden Geräten, Plan-Review (2026-12-30)

- **Entscheidung:** Der ausgelieferte Libretro-Erstweg ist Kandidat 1 (`asImage()` der Spielbild-View bzw. der ersten `MTKView` darin). Kandidat 2 (Layer bzw. Drawable) und Kandidat 3 (`snapshotView`) liegen im selben Code. In `ManicEmuDebug` wechselt eine DEBUG-Einblendung den Kandidaten ohne neuen Bau. Release und Sideload bleiben bei Kandidat 1, bis die Messung einen anderen Weg trägt.
- **Grund:** plan-run kann die Sichtbarkeit am Fernseher nicht prüfen. T-004 hing die Wahl des sichtbaren Kandidaten an T-007. E-7 und die Roadmap verlangen zuerst die App-Kopie. `asImage` ist der öffentliche UIKit-Weg, den die App schon für Screenshots anderer Kerne nutzt, und pausiert das Spiel nicht. Die übrigen Kandidaten bleiben prüfbar, ohne den Benutzer zu einem zweiten Bau zu zwingen.
- **Verworfen:** Alle drei Kandidaten nacheinander im selben Frame versuchen, bis einer nicht schwarz ist (schwarz auf der Kopie ist kein Fernseherbefund, und drei Aufnahmen je Bild bremsen das Spiel). Nur Kandidat 1 fest verdrahten und die übrigen erst nach einem neuen Bau prüfen. Den sichtbaren Kandidaten erst nach T-007 in den Code schreiben.
- **Zurücknehmen:** In T-004, T-006, T-007 und den Geräte-Schritten des Plans Erstweg und DEBUG-Umschalter ändern.

- **Entscheidung:** Der ausgelieferte Citra-Erstweg ist der Zweit-Layer `allocateMetalLayer(..., isSecondary: true)`. Die Fensterkopie liegt im selben Code. Scheitert das Anlegen schon im Code, nutzt der Lauf die Fensterkopie. In `ManicEmuDebug` wechselt dieselbe DEBUG-Einblendung zwischen Zweit-Layer und Fensterkopie. Ob der Zweit-Layer zeichnet, bleibt `? wartet` auf T-007.
- **Grund:** Der Header nennt den Zweit-Layer; die App nutzt ihn nicht. Das ist der einzige belegte Weg, auf dem Citra selbst ein zweites Bild zeichnen könnte. Die Fensterkopie ist der belegte Screenshot-Pfad ohne Pause. Beide Wege müssen ohne Gerät im Code stehen, sonst kann plan-run T-005 nicht abschließen.
- **Verworfen:** Nur den Zweit-Layer bauen und die Fensterkopie erst nach einem Gerätefehlschlag. Citra wie Libretro nur über `asImage`. Das Framework in 2.3 neu bauen.
- **Zurücknehmen:** T-005 und die Citra-Schritte der Geräteprüfung im Plan ändern.

- **Entscheidung:** T-007 bleibt eine Plan-Aufgabe mit `- [ ]` und `? wartet`. `plan-run` schließt sie nicht ab, markiert sie nicht als erledigt und setzt T-008 fort. Die Kette Code-Review und folgende Schritte laufen ohne die Messung weiter. T-007 wird erst nach Bestätigung durch den Benutzer abgehakt.
- **Grund:** `project-autonomy.md` lässt die Kette weiterlaufen, wenn nur die Geräteprüfung fehlt. T-007 verlangt Handgriffe am Gerät des Benutzers. T-008 kann den vorläufigen Stand schreiben, ohne Messwerte zu erfinden.
- **Verworfen:** T-007 aus dem Plan nehmen und nur nach `device-checks.md` legen. `plan-run` an T-007 anhalten. T-007 als erledigt markieren, weil der Code gelesen wurde.
- **Zurücknehmen:** Die Abschnitte „Aufgaben-Markierung“, T-007 und T-008 im Plan ändern.

- **Entscheidung:** T-003 lässt `gameMetalView` für jeden Kern mit dieser View auf dem iPad, nicht nur für Libretro und Citra. Die übrigen Kerne nutzen denselben Kopieweg wie T-004. Es gibt keinen vorübergehenden Umzug zurück auf den Fernseher, auch nicht wenn die Kopie schwarz bleibt. `addLibretroView` bleibt im Code, der Prototyp ruft den Umzug nicht auf.
- **Grund:** `updateAirPlay` verschiebt heute jede `gameMetalView`. E-7 gilt in jedem Modus. Ein Umzug würde E-7 zurücknehmen. 1.2 bleibt erfüllt, weil das Bild die Spielszene nicht verlässt. 1.2-Geräteprüfungen, die das Bild nur auf dem Fernseher erwarten, passt T-008 an, ohne 1.2-Code zurückzudrehen.
- **Verworfen:** Andere Kerne weiter umhängen. Bei schwarzer Kopie den heutigen Umzug vorübergehend wiederherstellen. `addLibretroView` aus dem Code löschen.
- **Zurücknehmen:** T-003, T-004 und T-008 im Plan auf den engeren Kernumfang bzw. den vorübergehenden Umzug setzen.

- **Entscheidung:** Solange T-007 fehlt, beschreibt `documentation.md` das iPad-Verhalten nach T-003 als Tatsache. Die Fernseherwirkung steht dort nur als unbestätigter Prototypstand. `features.md` ebenso. T-008 ersetzt den heutigen Satz, das iPad bleibe im Vollbildmodus ohne Spielbild.
- **Grund:** Nach T-003 wäre der alte Anleitungssatz falsch. Ungemessene Fernseherwirkung darf `feature-docs.md` und die Abnahme von T-008 nicht als Tatsache führen. Der Code allein zeigt nicht, dass `drawHierarchy` auf dem Fernseher ein laufendes Bild liefert.
- **Verworfen:** Die Anleitung unverändert lassen, bis das Gerät misst. Schreiben, der Fernseher zeige das Spielbild, weil der Code eine Kopie versucht. Die AirPlay-Einträge im Spielmenü schon in 2.3 streichen.
- **Zurücknehmen:** T-008 im Plan auf den früheren Doku-Satz setzen.

- **Entscheidung:** Die drei Dateien heißen `AirPlayPictureCopy.swift`, `AirPlayPictureDisplay.swift` und `AirPlayCopyMetrics.swift` und liegen in der Gruppe `Business/AirPlay`. Anschlüsse in `PlayViewController.swift` stehen hinter `#if !os(tvOS)`. Citra-Aufrufe bleiben hinter `#if !SIMULATOR && !os(tvOS)`. Die App sucht die Libretro-Zeichenfläche als erste `MTKView` in der Unteransicht, ohne `metal_common.h` zu importieren.
- **Grund:** T-002 nannte keine Dateinamen. `PlayViewController.swift` baut auch für Apple TV; die neuen Dateien stehen in `TV_EXCLUDED_BASE`. `Bridging-Header.h` importiert nur `LibretroCore.h`. `CocoaView` legt die `MetalView` als Unteransicht an.
- **Verworfen:** Die Dateien in den Unterordner `ViewController` legen. Die neuen Dateien auch ins Apple-TV-Target. `metal_common.h` in den Bridging-Header aufnehmen. Die Kopielogik nur in `PlayViewController.swift`.
- **Zurücknehmen:** T-002, T-003 und den Befund im Plan ändern.

## 2.3 Prototyp: Spielbild auf beiden Geräten, Orchestrator nach Plan-Review (2026-12-30)

- **Entscheidung:** T-008 vergibt für den 2.3-Weg die nächste freie Entscheidungskennung. Ist `E-8` bereits der sichtbare Name RetroBox, wird `E-9` verwendet. `E-8` wird nicht überschrieben und nicht für 2.3 umgewidmet.
- **Grund:** Im Arbeitsbaum steht uncommittiert `E-8 Sichtbarer Name RetroBox`. Kennungen in `architecture.md` werden nie neu vergeben. Der Plan-Review-Worktree sah diesen Stand nicht, weil er von `HEAD` ausging.
- **Verworfen:** `E-8` trotzdem für 2.3 nehmen; die RetroBox-Entscheidung umnummerieren; T-008 ohne Kennung lassen.
- **Zurücknehmen:** In T-008 des Plans wieder eine feste Kennung eintragen, sobald `architecture.md` den freien Stand zeigt.

## 2.3 Prototyp: Spielbild auf beiden Geräten, Umsetzung (2026-12-30)

- **Entscheidung:** Die DEBUG-Zahlen-Einblendung sitzt oben links auf der Spielansicht des iPads, nicht im Fernseherfenster. Tippen wechselt den Weg.
- **Grund:** Das externe AirPlay-Fenster ist nicht interaktiv. Die Geräteprüfung braucht den Umschalter ohne neuen Bau. Die Hilfe bleibt DEBUG-only und ohne Anwendertext.
- **Verworfen:** Einblendung nur auf dem Fernseher; Umschalter in den Einstellungen; Speichern des gewählten Wegs.
- **Zurücknehmen:** Die Einblendung in `AirPlayCopyMetrics.swift` an einen anderen Ort legen.

- **Entscheidung:** Citra-Wege erscheinen in der Messhilfe als Zahl 4 (Zweit-Layer) und 5 (Fensterkopie). Libretro bleibt 1, 2, 3.
- **Grund:** Dieselbe Einblendung schaltet beide Kernfamilien. Die Zahlen brauchen keinen Anwendertext.
- **Verworfen:** Eigene Citra-Zahlen 1 und 2, die mit den Libretro-Kandidaten kollidieren würden.
- **Zurücknehmen:** Die Rohwerte in `AirPlayPictureDisplay.swift` und `AirPlayCopyMetrics.swift` ändern.

- **Entscheidung:** T-008 vergibt `E-9` als vorläufigen Weg. `E-8` bleibt der sichtbare Name RetroBox.
- **Grund:** Kennungen werden nie neu vergeben. Im Arbeitsbaum ist `E-8` bereits RetroBox.
- **Verworfen:** `E-8` für 2.3 nehmen oder die RetroBox-Entscheidung umnummerieren.
- **Zurücknehmen:** `E-9` in `architecture.md` entfernen, falls 2.3 eine andere freie Kennung bekommen soll.

## Code-Review 2.3 (2026-12-31)

- **Entscheidung:** `startCitraSecondaryLayer` mit Rückgabe `true` bei Größe unter 1, ohne `allocateMetalLayer` und ohne Fensterkopie, ist CR-001. Fehlende T-007-Messung ist kein Finding.
- **Grund:** T-005 verlangt die Fensterkopie, wenn das Anlegen schon im Code scheitert. `true` stoppt die Kopie. Ein späteres `updateAirPlay` ist kein eingeplanter Retry. T-007 bleibt `? wartet`.
- **Verworfen:** Den Größenzweig als harmlos werten; die fehlende Geräteprüfung als Finding führen.
- **Zurücknehmen:** CR-001 im Review-Dokument `.ai/code-review-airplay-simultaneous-picture-2026-12-30.md` streichen oder umbewerten.

- **Entscheidung:** Kandidat 2 mit `getBytes` auf der Drawable-Textur ist kein Finding. Der Code liest nur, wenn `storageMode != .private`. Ob der Kandidat ein Bild liefert, bleibt Ungeprüft.
- **Grund:** Libretro setzt auf iOS `framebufferOnly = YES`. Private Drawables sind der erwartete Fall; der Guard verhindert `getBytes` dort. Schwarzes Fernseherbild gehört zu T-007, nicht zu einem Code-Finding.
- **Verworfen:** CR nur wegen möglichem schwarzem Kandidat 2 oder wegen `getBytes` trotz des Private-Guards.
- **Zurücknehmen:** Im Review-Dokument ein Finding zu Kandidat 2 ergänzen, falls die Geräteprüfung oder ein Build zeigt, dass `getBytes` trotzdem läuft und abbricht.

## CR-Review 2.3 (2026-12-31)

- **Entscheidung:** CR-001 wird mit `false` und Fensterkopie umgesetzt, nicht mit einem Layout-Retry. In `startCitraSecondaryLayer` liefert Größe unter 1 `false`. `applyCurrentPath` bleibt und startet die bestehende Fensterkopie; bei Citra setzt der bestehende Zweig `citraPath = .windowCopy`.
- **Grund:** T-005 und E-9 verlangen die Fensterkopie, wenn das Anlegen schon im Code scheitert. `allocateSecondaryAirPlayLayer` lehnt Größe unter 1 bereits mit `false` ab. `false` in `startCitraSecondaryLayer` ist die kleinste Änderung in der eigenen AirPlay-Datei und braucht keinen neuen Layout-Auslöser. Ein Retry hätte keinen vorhandenen Haken; der Kommentar „retry later“ plant keinen.
- **Verworfen:** Die Fernseher-`MTKView` behalten und nach dem nächsten Layout `allocateSecondaryAirPlayLayer` wirklich erneut versuchen. Ebenfalls verworfen: `applyCurrentPath` so ändern, dass Größe unter 1 den Citra-Pfad auf `.secondaryLayer` lässt und ein späteres `updateAirPlay` den Zweit-Layer erneut versucht.
- **Zurücknehmen:** Im Review-Dokument `.ai/code-review-airplay-simultaneous-picture-2026-12-30.md` die CR-Review-Bindung von CR-001 auf den Layout-Retry setzen und die CR-Umsetzung danach ausrichten.

- **Entscheidung:** CR-002 prüft die Zeichenfläche nur in `AirPlayPictureCopy.copyCurrentFrame`, mit derselben Schwelle `> 1` wie für `sourceView`. `UIView.asImage()` bleibt unverändert.
- **Grund:** Die Aufnahme der Kopie liegt in der eigenen Datei. `asImage()` gehört zum Original und wird auch für Screenshots in `PlayViewController` genutzt. Wenig Änderung am Original, ein Guard deckt alle drei Kandidaten.
- **Verworfen:** Einen Größen-Guard in `UIViewExtensions.asImage()`; zusätzliche Guards in `copySnapshotView`; die Schwelle auf `>= 1` ändern.
- **Zurücknehmen:** Die CR-Review-Bindung von CR-002 im Review-Dokument auf den Guard in `asImage()` oder eine andere Schwelle setzen.

- **Entscheidung:** CR-003 ersetzt in `addPictureCopyView` `copyView.snp.makeConstraints` durch `copyView.snp.remakeConstraints`. Die Kanten bleiben `make.edges.equalToSuperview()`. `addLibretroView` bleibt unverändert.
- **Grund:** SnapKit 6.0.0 `makeConstraints` aktiviert neue Constraints und speichert sie an der View, `remakeConstraints` entfernt zuerst. Wiederholtes `updateAirPlay` ruft `addPictureCopyView` erneut. Das ist die kleinere und eindeutige der beiden Review-Empfehlungen.
- **Verworfen:** Constraints nur setzen, wenn die View neu in den Container kommt; `addLibretroView` mitändern.
- **Zurücknehmen:** Die CR-Review-Bindung von CR-003 im Review-Dokument auf die Einsetz-Prüfung setzen.

- **Entscheidung:** Keine neue CR-ID. T-007, Geräteprüfung, Fork, Tempo, Tests und fehlender Build bleiben außerhalb der CR-Umsetzung. Status der drei Findings bleibt im CR-Review `offen`. Doku und Architektur bleiben in der CR-Umsetzung unverändert.
- **Grund:** Die Findings sind Runtime-Lücken im Prototypcode. Sichtbarkeit auf dem Fernseher und Tempo gehören zu T-007. Die Anleitung behauptet keine gemessene Fernseherwirkung.
- **Verworfen:** CR-004 für Stil, Tests, Build oder T-007; Findings im CR-Review auf `behoben` setzen; E-9 oder `documentation.md` in der CR-Umsetzung nachziehen.
- **Zurücknehmen:** Im Review-Dokument eine CR-ID ergänzen oder die Hinweise für die CR-Umsetzung um Doku-Änderungen erweitern.

## 2.3 Prototyp: Spielbild auf beiden Geräten, Abschluss der Prozesskette (2026-12-31)

- **Entscheidung:** 2.3 gilt für Version und `main` als umgesetzt, am Gerät ungeprüft. Die Patch-Version steigt auf `2.1.3`. T-007, Sichtbarkeit, Tempo und ein möglicher Fork bleiben `⏸ wartet`. 2.4 wird nicht eingetragen. 2.2 und 2.1 bleiben unverändert. Die nächste Roadmap-Aufgabe startet erst nach dem Bau und der Freigabe durch den Benutzer.
- **Grund:** Die Prozesskette ist durch. Nur die Geräteprüfung fehlt; die hält die Kette nach `project-autonomy.md` nicht auf. Ohne Messwerte lassen sich 2.2, 2.1 und 2.4 nicht an das Ergebnis anpassen. 1.1 und 1.2 lagen ebenso ungeprüft auf `main`.
- **Verworfen:** Die Version erst nach der Messung erhöhen; 2.3 nicht nach `main` bringen, solange T-007 offen ist; 2.2 schon jetzt planen oder umsetzen.
- **Zurücknehmen:** `APP_VERSION` wieder auf `2.1.2` setzen und den Merge nach `main` nur mit einem neuen Commit rückgängig machen, ohne Force-Push. Den Stand-Satz unter 2.3 in `roadmap.md` entfernen.

- **Entscheidung:** Schritt 5 der Geräteprüfung 2.3 verlangt ohne AirPlay nur das gefühlte Tempo. Die Zahlen der Messhilfe gehören zu Schritt 6.
- **Grund:** Die Messhilfe startet nur mit der Vollbild-Kopie. Ohne AirPlay gibt es keine Kopienzahlen.
- **Verworfen:** Schritt 5 unverändert lassen und vom Benutzer Zahlen verlangen, die die Einblendung nicht zeigt.
- **Zurücknehmen:** Schritt 5 in `.ai/manual-tasks/device-checks.md` wieder auf das Notieren der Messhilfe-Zahlen setzen.

## 2.3 Messung und Folge 2.4 (2026-12-31)

- **Entscheidung:** Die gemeldeten Werte 25–26, 19–21 und 1 sind Weg 1 mit 25–26 Kopien je Sekunde und 19–21 ms je Kopie. 2.3 gilt funktional als abgenommen. Die Kopie bremst das Spiel. Als nächste Arbeit steht 2.4 vor 2.2: zuerst Weg 2 und 3 ohne neuen Bau messen. Danach werden die Ergebnisse vorgelegt, mit Vor- und Nachteilen von Weg 2 und Weg 3 gegen Weg 1. Der Vollbildweg wird erst danach gewählt. Ein Fork bleibt Benutzer-Schritt und ist noch nicht verlangt. 2.4 wird nicht begonnen, bevor der Benutzer die nächste Aufgabe freigibt.
- **Grund:** Die Einblendung zeigt Kopien je Sekunde, Dauer in Millisekunden und die Wegnummer. Weg 1 ist der Libretro-Erstweg. Die Roadmap verlangt, dass die Kopie das Spiel nicht bremst. Weg 2 und 3 sind ohne neuen Bau prüfbar und ungemessen. Der vorherige Auftrag lässt die nächste Aufgabe erst nach der Freigabe beginnen.
- **Verworfen:** Die drei Zahlen als etwas anderes lesen. Sofort einen Fork verlangen. 2.2 auf der langsamen Kopie beginnen. 2.4 sofort umsetzen. Den Vollbildweg ohne Vorlage der Messung wählen.
- **Zurücknehmen:** 2.4 aus der Roadmap nehmen und den Stand unter 2.3 wieder auf die offene Messung setzen. E-10 in `architecture.md` stehen lassen oder als abgelöst markieren, nicht löschen.

## 2.4 DS-Messung Weg 2 und Weg 3 (2026-12-31)

- **Entscheidung:** Für DS ist Weg 2 der gewählte Vollbildweg. Weg 1 bleibt nur der noch ausgelieferte Code, bis 2.4 umstellt. Weg 3 wird für DS nicht verwendet. Citra bleibt ungemessen. Der Code wird in diesem Schritt nicht geändert.
- **Grund:** Der Benutzer hat nur DS gemessen. Weg 2 zeigt das Bild mit perfektem Tempo, 50–60 Kopien je Sekunde, 0 ms. Weg 1 zeigt das Bild und bremst. Weg 3 zeigt kein Bild bei gespiegeltem Gerät. Der Benutzer verlangt, im Projekt festzuhalten, warum welcher Weg gewählt wurde. Siehe `architecture.md` → E-11.
- **Verworfen:** Weg 1 als DS-Weg behalten. Weg 3 trotz fehlendem Bild. Die Wahl auf Citra oder Azahar ausdehnen. Den Code sofort umstellen, ohne Freigabe von 2.4.
- **Zurücknehmen:** E-11 als abgelöst markieren und den gewählten Weg in Roadmap und Geräteprüfung ändern. E-11 nicht löschen.

## 2.4 Weg 2 friert ein (2026-12-31)

- **Entscheidung:** Die neue Messung ersetzt die Wahl von Weg 2 als laufenden DS-Weg. Weg 2 bleibt bevorzugt, erst wenn der Fernseher jedes Bild neu zeigt. Der heutige Weg 2 wird nicht ausgeliefert. Der Code bleibt unverändert, bis die nächste Aufgabe freigegeben ist.
- **Grund:** Der Benutzer meldet: PS1, PS2 und PSP, Weg 1 gut, Weg 2 friert nach dem ersten Bild ein, Weg 3 schwarz. Danach friert Weg 2 auch bei DS ein. Weg 1 bleibt bei DS langsam. Azahar läuft bei AirPlay. Citra stürzt bei AirPlay ab. Siehe `architecture.md` → E-12 und `bugs.md` → Bug 8.
- **Verworfen:** Den heutigen Weg 2 trotzdem umstellen. Die erste DS-Lesung von Weg 2 stehen lassen. Sofort einen Fork verlangen, bevor feststeht, ob die App das laufende Bild selbst lesen kann.
- **Zurücknehmen:** E-12 als abgelöst markieren und Roadmap sowie Geräteprüfung auf die dann bestätigte Messung setzen. E-12 nicht löschen.

## 2.4 Start des Laufs (2026-12-31)

- **Entscheidung:** Der Lauf arbeitet auf dem vorhandenen Branch `agent/roadmap-2026-12-30` weiter, nicht auf einem neuen Branch `agent/2.3`. Der lokale `HEAD` ist `6b26d257` und enthält die Mess-Doku bereits. `origin/main` steht noch auf `44575370`. Es gibt keinen Branch `agent/2.3`.
- **Grund:** Der Auftrag nennt `agent/2.3` und uncommittete Mess-Doku. Im Repo liegt die Doku als Commit `docs(airplay): record path freeze and Citra crash` auf dem bisherigen Arbeitsbranch und auf lokalem `main`. Ein neuer Branch würde denselben Stand nur umbenennen.
- **Verworfen:** Einen Branch `agent/2.3` anlegen. Die bereits committete Mess-Doku erneut als uncommitteten Arbeitsbaum behandeln.
- **Zurücknehmen:** Die 2.4-Commits auf einen anderen Branch legen, ohne Force-Push. Den Mess-Commit nicht umschreiben.

- **Entscheidung:** Der Citra-Absturz bei AirPlay (Bug 8) und der Fehler am oberen 3DS-Bildschirm gehören nicht zu 2.4. Die Roadmap-Abnahme „Citra stürzt bei AirPlay nicht ab“ setzt dieser Lauf nicht um.
- **Grund:** Der Auftrag vom 2026-12-31 nennt beides ausdrücklich als nicht Teil des Scopes. Azahar ist der 3DS-Weg von 2.4.
- **Verworfen:** Bug 8 in 2.4 mitbeheben. Die Roadmap-Zeile vor dem Plan als erfüllt behandeln.
- **Zurücknehmen:** Bug 8 nach Freigabe als eigene Aufgabe oder als Teil von 2.4 aufnehmen und die Abnahme wieder einsetzen.

- **Entscheidung:** Lokale Signatur-, Team-, Bundle-ID-, App-Group- und iCloud-Änderungen bleiben uncommittet, auch `Config-Base.xcconfig` mit `com.lago-it.retrobox`. Beim Versions-Bump am Ende wird nur `APP_VERSION` im committeten Stand von `2.1.3` auf `2.1.4` gesetzt.
- **Grund:** Der Auftrag und `project-code-style.md` verbieten das Committen dieser lokalen Kennungen. Die Patch-Version steigt nach der abgeschlossenen Aufgabe um 1.
- **Verworfen:** Die lokalen Kennungen mitcommitten. Die Version unverändert lassen, weil `AGENTS.md` sie sonst nur beim Deploy erhöht. Der aktuelle Auftrag verlangt die Erhöhung nach 2.4.
- **Zurücknehmen:** `APP_VERSION` wieder auf `2.1.3` setzen. Die lokalen Kennungen unberührt lassen.

## 2.4 Vollbildkopie bremst das Spiel nicht, Plan (2026-12-31)

- **Entscheidung:** Ausgelieferter Code-Stand wird der reparierte Weg 2, nicht Weg 1. Weg 1 bleibt DEBUG und Sitzungsrückfall ohne `CAMetalLayer`.
- **Grund:** E-12 verbietet den heutigen Weg 2. Weg 1 erfüllt das Tempo-Soll nicht. Der Plan muss den reparierten Weg zum Code-Stand machen; die Gerätebestätigung bleibt `? wartet`.
- **Verworfen:** Weg 1 als Dauerweg. Den heutigen Weg 2 ausliefern.
- **Zurücknehmen:** Plan `.ai/feature-tasks/airplay-copy-without-slowdown.md` auf Weg 1 als Erstweg setzen.

- **Entscheidung:** Die Reparatur ist ein App-seitiger Present-Mitschnitt in der neuen Datei `AirPlayMetalFrameTap.swift`. Die Kopie ruft `nextDrawable` und `currentDrawable` nicht auf.
- **Grund:** Nach dem Present gibt es ohne Fork keine öffentliche Textur außer über diese beiden Aufrufe. Ein Hook nur in `metal.m` träfe Vulkan, PS2 und Vita nicht.
- **Verworfen:** `contents` erneut als Live-Quelle. `currentDrawable` nach `framebufferOnly = NO`. Sofortiger Fork. `gameMetalView` umhängen.
- **Zurücknehmen:** T-003 im Plan auf einen anderen App-Weg oder auf einen Fork-Hinweis umstellen.

- **Entscheidung:** Die Flächensuche nimmt `MTKView` und `CAMetalLayer`, einschließlich Unteransichten. `currentDrawable` gilt als Diebstahlrisiko, nicht als allein bewiesene Einfrier-Ursache.
- **Grund:** Die heutige Suche findet nur `MTKView`. Vulkan, PS2 und Vita sind `UIView` mit `CAMetalLayer`. Für PS2 und Vulkan erklärt schon `nil` plus stehengebliebenes letztes Bild das Einfrieren. Der SDK-Header sagt nicht, dass der Getter `nextDrawable` holt.
- **Verworfen:** Nur `MTKView` suchen. Das Einfrieren allein `currentDrawable` zuschreiben.
- **Zurücknehmen:** T-002 und den Befundsatz im Plan ändern.

- **Entscheidung:** Der Fernseher zeigt die eigene Textur auf einer eigenen `MTKView`. Die DEBUG-Messhilfe trennt Erfolg und Fehlschlag. Die Wegnummer des reparierten Wegs bleibt 2.
- **Grund:** Weg 1 bremst über den CPU-Umweg. Die heutige Einblendung ließ 0 ms und hohe Zähler wie ein laufendes Bild wirken.
- **Verworfen:** Blit plus `getBytes` plus `UIImageView` als Erstweg. Die alte Dreizahl-Einblendung.
- **Zurücknehmen:** T-003 und T-004 im Plan auf den alten Anzeigeweg setzen.

- **Entscheidung:** Ein Fork wird jetzt nicht verlangt. `documentation.md` verliert den Langsamer-Satz, sobald der reparierte Weg Code-Stand ist, und schreibt das Tempo nicht als gemessen gut. `E-13` löst `E-12` ab. Citra und Bug 8 bleiben außerhalb. T-006 bleibt `? wartet` und blockiert T-007 nicht.
- **Grund:** Weg 1 liest das laufende Bild ohne Fork. Der Present-Mitschnitt ist ein weiterer App-Weg. Ohne Gerät ist das Tempo unbestätigt. `project-autonomy.md` lässt die Kette weiterlaufen.
- **Verworfen:** Sofort `⏸ wartet` wegen Fork. Den Langsamer-Satz bis zur Messung stehen lassen, obwohl Weg 1 nicht mehr der Regelweg ist. Bug 8 in 2.4 ziehen.
- **Zurücknehmen:** Plan auf Fork-Hinweis, alten Anleitungssatz oder Citra-Abnahme setzen.

## 2.4 Vollbildkopie bremst das Spiel nicht, Plan-Review (2026-12-31)

- **Entscheidung:** Die Zuordnung Drawable zur Spiel-Layer nutzt zuerst `CAMetalDrawable.layer` und zusätzlich die gemerkte Identität nach mithörendem `-[CAMetalLayer nextDrawable]`. `MTLDrawable.layer` wird nicht vorausgesetzt.
- **Grund:** `presentDrawable:` nimmt `id<MTLDrawable>`. Dort gibt es öffentlich keine Layer. `CAMetalDrawable.layer` steht im iOS-SDK dieses Projekts.
- **Verworfen:** Nur die Layer-Eigenschaft ohne Identitätsliste. Private Layer-Selektoren. Sofortiger Fork.
- **Zurücknehmen:** Den Abschnitt „Zuordnung Drawable → Spiel-Layer“ im Plan kürzen.

- **Entscheidung:** Der Hook swizzelt die öffentlichen Present-Selektoren von Befehlspuffer und Drawable sowie `nextDrawable`. Original immer aufrufen. `contents` als `CGImage` gehört nicht zum reparierten Weg. DEBUG-Weg 2 ist nach T-003 der reparierte Mitschnitt, nicht der heutige `currentDrawable`-Weg.
- **Grund:** Libretro-Metal nutzt `presentDrawable:`. MoltenVK, PS2 und Vita sind ohne Lauf nicht auf einen Selektor festzulegen. Ein stehengebliebenes `contents` könnte wieder einfrieren. E-12 verbietet den heutigen Weg 2 auch in DEBUG nach dem Umbau.
- **Verworfen:** Nur `presentDrawable:`. Hook nur in `metal.m`. `contents` als ersten Versuch. Heutigen Weg 2 in DEBUG behalten.
- **Zurücknehmen:** Hook-Liste, `contents`-Satz und Tippzyklus im Plan auf den Stand vor dem Review setzen.

- **Entscheidung:** Nach 30 Spiel-Presents ohne erfolgreichen Blit fällt die Sitzung auf Weg 1 zurück. T-004 zählt beim reparierten Weg gelungene Blits, nicht `copyCurrentFrame`. T-007 ersetzt nur den heutigen Vollbild-Absatz. T-006 ist ohne Gerät nicht abschließbar.
- **Grund:** Ein scharfer Mitschnitt ohne Bild ließe den Fernseher einfrieren. Der Mitschnitt liefert kein `UIImage`. Sonst kann plan-run den ganzen AirPlay-Abschnitt umschreiben oder T-006 als Code-Aufgabe abhaken.
- **Verworfen:** Unbegrenzt das letzte Bild halten. Altes `nil`-Kriterium für Weg 2. Den ganzen AirPlay-Abschnitt neu schreiben. Den Satz „T-001 bis T-006 ohne Gerät abschließbar“ stehen lassen.
- **Zurücknehmen:** Die 30er-Regel, das T-004-Kriterium, den T-007-Zusatz und den Kontextsatz im Plan zurücksetzen.

## 2.4 Vollbildkopie bremst das Spiel nicht, Umsetzung (2026-12-31)

- **Entscheidung:** Der alte Leser mit `contents` und `currentDrawable` ist aus `AirPlayPictureCopy.swift` entfernt. Die Citra-Fensterkopie nutzt intern Weg 1. Die Messhilfe zählt einen Mitschnitt-Erfolg erst nach dem GPU-Abschluss. Die Zieltextur hat `shaderRead` und `shaderWrite`.
- **Grund:** T-003 verbietet den heutigen Weg 2 auch in DEBUG. Citra startet den Present-Mitschnitt nicht. Ein Encode ohne GPU-Ende ist noch kein neues Fernseherbild. `shaderWrite` macht den Blit als Ziel nutzbar; der Plan verlangt mindestens `shaderRead`.
- **Verworfen:** Den alten Leser tot im Code lassen. Citra über denselben Erstweg wie Libretro. Erfolg schon beim Encode zählen. Usage nur `shaderRead`.
- **Zurücknehmen:** Den alten Leser wieder einbauen, ohne ihn zu wählen. Den Citra-Zweig nur über `copy.candidate` laufen lassen. `onBlitSuccess` direkt nach dem Encode aufrufen. Usage auf `shaderRead` setzen.

## Code-Review 2.4 (2026-12-31)

- **Entscheidung:** T-006, fehlende Geräteprüfung, fehlende Unit-Tests, Bug 8 und die Folgeaufgaben 2.2/2.1 sind keine Findings. Der geerbte Befehlspuffer-Swizzle ist kein Finding, solange jeder Ersatz das Original ruft.
- **Grund:** Plan und `AGENTS.md`. Citra bleibt außerhalb. Der Plan verlangt prozessweite Hooks und Filter auf die Spiel-Layer.
- **Verworfen:** CR nur wegen `? wartet`, Testaussetzung, Citra-Absturz, fehlender Fernseher-Anordnung oder `class_getInstanceMethod` ohne belegten Bruch.
- **Zurücknehmen:** Findings nachziehen, falls die Geräteprüfung oder ein iOS-Lauf zeigt, dass fremde Presents brechen.

## CR-Review 2.4 (2026-12-31)

- **Entscheidung:** CR-001 präsentiert das Fernseher-Drawable auf dem Fehlerpfad mit `drawable.present()`. CR-002 wechselt zwei Zieltexturen; sind beide gehalten, entfällt der Kopierversuch. CR-003 verschiebt das Original-`drawable.present` in den Completed-Handler des eigenen Kopier-Puffers, ohne zu warten. CR-004 setzt Aspect-Fit an der Fernseher-View. CR-005 entfernt das ungelesene Feld.
- **Grund:** Present ist der öffentliche Freigabeweg. Eine Textur reicht nicht gegen gleichzeitiges Schreiben und Lesen. Main darf nicht blockieren. Aspect-Fit ist die kleinste Änderung für dasselbe Seitenverhältnis wie Weg 1. 2.2 bleibt draußen.
- **Verworfen:** Drawable ohne Present fallen lassen. Eine Textur plus Extra-Kopie. `waitUntilCompleted` auf Main. Letterbox-Blit. Das tote Feld künstlich lesen.
- **Zurücknehmen:** Die CR-Review-Bindungen im Review-Dokument auf die jeweils verworfenen Wege setzen.

## CR-Umsetzung 2.4 (2026-12-31)

- **Entscheidung:** Der Spiel-Blit entfällt schon, wenn die Schreibtextur noch von der Fernseher-View gehalten wird oder ein Schreib-Blit dieselbe Textur noch beschreibt. Der nächste Kopierversuch wartet nicht.
- **Grund:** Schreiben in eine gehaltene oder noch beschriebene Textur bleibt verboten. Der Schreibindex wechselt erst nach dem GPU-Abschluss.
- **Verworfen:** Trotzdem in die gehaltene Schreibtextur kopieren. Auf die Freigabe warten.
- **Zurücknehmen:** Die beiden Sperren in `blitIfGameDrawable` entfernen und nur den Fall „beide Texturen gehalten“ behalten.

## Review-Check 2.4 (2026-12-31)

- **Entscheidung:** Alle fünf Findings bleiben `behoben`. Ein erneutes Code-Review folgt nicht. Die Prozesskette von 2.4 ist damit ohne Gerätedurchlauf durch.
- **Grund:** Der Review-Check hat jedes Finding am Code nach `58d9dcd2` gegen die CR-Review-Bindung gelesen. Kein Drift, keine Regression, kein neuer Produktcode außerhalb der CR-Fixes.
- **Verworfen:** Review-Check nur auf die Status-Spalte stützen. Wegen `? wartet` an T-006 ein neues Code-Review starten.
- **Zurücknehmen:** Review-Check-Datum in der Roadmap leeren und den Abschnitt Review-Check im Review-Dokument entfernen.

## 2.4 Vollbildkopie bremst das Spiel nicht, Abschluss der Prozesskette (2026-12-31)

- **Entscheidung:** 2.4 gilt für Version und `main` als umgesetzt, am Gerät ungeprüft. Die Patch-Version steigt auf `2.1.4`. T-006, Fernseherbild, Einfrieren, DS-Stift und Tempo bleiben `? wartet`. 2.2, 2.1, 3.1, 4.1, 4.2 und 5.1 beginnen nicht. Die nächste Roadmap-Aufgabe startet erst nach dem Bau und der Freigabe durch den Benutzer.
- **Grund:** Die Prozesskette ist durch. Nur die Geräteprüfung fehlt; die hält die Kette nach `project-autonomy.md` nicht auf. Der Auftrag verlangt die Patch-Erhöhung nach 2.4 und das Warten auf den Benutzer.
- **Verworfen:** Die Version erst nach der Messung erhöhen. 2.4 nicht nach `main` bringen, solange T-006 offen ist. 2.2 schon jetzt planen oder umsetzen.
- **Zurücknehmen:** `APP_VERSION` wieder auf `2.1.3` setzen und den Merge nach `main` nur mit einem neuen Commit rückgängig machen, ohne Force-Push. Den Stand-Satz unter 2.4 in `roadmap.md` auf den Messstand vor der Umsetzung setzen.

## 2.4 Gerätemessung und Bug 8 (2026-12-31)

- **Entscheidung:** Weg 2 gilt als ohne Einfrieren bestätigt. T-006 bleibt offen, weil Tempo-Zahlen, DS-Stift und die übrigen Einzelschritte in der Meldung fehlen. 2.4 wandert nicht nach `roadmap-done.md`. Das Aufräumen von Messhilfe, Weg 3 und totem Code startet in diesem Schritt nicht.
- **Grund:** Der Benutzer bestätigt laufendes Fernseherbild ohne Einfrieren und nennt den Fix stehend. Die 2.4-Abnahme verlangt zusätzlich Tempo. Der vorherige Lauf wartet nach 2.4 auf die Freigabe der nächsten Aufgabe.
- **Verworfen:** T-006 nur wegen des fehlenden Einfrierens abhaken. Sofort 2.2 beginnen. Das Aufräumen ohne Freigabe der nächsten Aufgabe starten.
- **Zurücknehmen:** Den Messstand in `device-checks.md`, Roadmap und E-13 auf `? wartet` zurücksetzen.

- **Entscheidung:** Bug 8 bleibt offen. Der Titel bleibt, das Fehlerbild nimmt den Hänger auf: Citra stürzt nach 2.4 nicht mehr ab, blockiert aber das iPad bis zum Neustart.
- **Grund:** Der Benutzer verlangt das Update an Bug 8. Der Kernablauf Citra mit AirPlay bleibt blockiert.
- **Verworfen:** Bug 8 schließen, weil der Absturz weg ist. Einen neuen Bug 9 nur für den Hänger anlegen.
- **Zurücknehmen:** Das Update in `bugs.md` → Bug 8 entfernen und das Fehlerbild wieder auf den Absturz setzen.

## 2.4 Abnahme nach Stift und Tempo (2026-12-31)

- **Entscheidung:** 2.4 gilt als am Gerät bestätigt. Tempozahlen sind entbehrlich, weil der Benutzer das Bild als flüssig und deutlich besser als Weg 1 meldet. DS-Stift trifft. Die übrigen Geräte-Einzelschritte zu Spiegelung und Bildwechsel gehören zu 1.1 und 1.2, nicht mehr zur 2.4-Abnahme.
- **Grund:** Die Roadmap-Abnahme von 2.4 verlangt laufendes Bild, kein Einfrieren, DS-Stift und Tempo nicht schlechter als ohne die Kopie. Der Benutzer hat das gemeldet.
- **Verworfen:** T-006 offen lassen, nur weil keine Kopienzahlen vorliegen. Die DEBUG-Umschaltprüfung nach dem beschlossenen Rückbau der Messhilfe noch verlangen.
- **Zurücknehmen:** T-006 wieder öffnen und den Stand von 2.4 auf Tempo ohne Zahlen zurücksetzen.

- **Entscheidung:** Die Anordnung vom iPad auf dem Fernseher gilt nach der 1:1-Kopie als vorhanden. Offen an 2.2 bleibt das Entfernen wirkungsloser Menüpunkte und die Doku. Der Benutzer will aus dem iPhone/iPad-Menü entfernen: AirPlay, AirPlay-Skalierung, AirPlay-Layout und Bildskalierung. Apple TV behält TV-Skalierung und TV-Layout.
- **Grund:** Seit 1.1 und 2.3 bleibt `gameMetalView` in der Spielszene. `usesCustomLayout` greift auf iPhone und iPad deshalb nicht. Die Kopie übernimmt das iPad-Bild. Der Benutzer hat am DS geprüft, dass AirPlay-Skalierung, AirPlay-Layout und Bildskalierung das Rendering nicht ändern. 2.2 verlangte schon den Wegfall der beiden AirPlay-Einstellungen.
- **Verworfen:** 2.2 als vollständig erledigt behandeln, solange die Menüpunkte und `documentation.md` noch die alten Einstellungen nennen. 5.1 streichen, weil andere Menüpunkte das Menü weiter schließen. 2.1 streichen, nur weil die Anordnung stimmt.
- **Zurücknehmen:** 2.2 wieder als Layout-Umbau führen und die Menüpunkte stehen lassen.

- **Entscheidung:** 5.1 bleibt. Das Entfernen der AirPlay-Menüpunkte schließt nur deren eigene Dialoge. Andere Einstellungen rufen weiter `hideSheetInGaming` auf.
- **Grund:** Der Code schließt das Menü unter anderem bei Save State, Screenshot, Steuerung ausblenden, Bildschirm wechseln und Bildskalierung.
- **Verworfen:** 5.1 als erledigt behandeln, sobald die AirPlay-Punkte fehlen.
- **Zurücknehmen:** 5.1 wieder als durch das Entfernen der AirPlay-Punkte erledigt markieren.

## 1.1, 1.2 und die Frage zu 2.1 (2026-12-31)

- **Entscheidung:** 1.1 und 1.2 gelten als am Gerät bestätigt. Der abgeschnittene obere DS-Bildschirm gehört zu 2.2, nicht zu 2.1. 2.1 bleibt die Schärfe bzw. die Zeichenauflösung des Fernseherbildes.
- **Grund:** Der Benutzer hat Spiegelung ohne Vollbild sowie Verbinden und Trennen geprüft. Der Befund 256 × 144 statt 256 × 192 steht in der Roadmap unter 2.2 und kam von den alten AirPlay-Layouts. 2.1 beschreibt, dass `addLibretroView` klein zeichnet und danach vergrößert.
- **Verworfen:** 2.1 als erledigt behandeln, nur weil die Screens jetzt wie angereiht erscheinen. 1.1 und 1.2 weiter als ungeprüft führen.
- **Zurücknehmen:** 1.1 und 1.2 wieder unter die fälligen Prüfungen setzen. 2.1 wieder mit dem Abschneiden des oberen DS-Bildschirms vermengen.

## 2.1 entfällt (2026-12-31)

- **Entscheidung:** 2.1 entfällt. Das Fernseherbild wird nicht eigens in Fernseherauflösung neu gezeichnet. Lesbarkeit kommt vom richtigen Seitenverhältnis, nicht von mehr Pixeln auf dem Fernseher.
- **Grund:** Der Benutzer stellt klar: Lesbarkeit am Mac ist optimal. Text ist lesbar, wenn er nicht abgeschnitten ist. Die alte 2.1-Annahme, fehlende Pixel würden Schrift unleserlich machen, trifft nicht zu. Supersampling gehört zum Emulatorkern. Der Fernseher ist dazu nicht eigens geprüft; der Benutzer erwartet dasselbe Ergebnis.
- **Verworfen:** 2.1 als offene Schärfe-Aufgabe behalten. Einen Fork nur für höhere AirPlay-Zeichenauflösung verlangen.
- **Zurücknehmen:** 2.1 in der Roadmap wieder als offene Aufgabe mit leeren Prozesszellen führen.

## Aufräumen 2.4 und Rest 2.2, Start (2026-12-31)

- **Entscheidung:** Ein gemeinsamer Lauf für das vereinbarte Aufräumen von 2.4 und den Rest von 2.2. Die Prozesskette läuft in der Zeile 2.2. 2.4 bleibt abgenommen; das Aufräumen ändert den abgenommenen Present-Mitschnitt nicht, außer Messhilfe, Weg 3 und totem Code. 5.1, Bug 8, 3.1, 4.1, 4.2 und 6.1 beginnen nicht.
- **Grund:** Der Benutzer verlangt die Aufräumarbeiten von 2.4 inklusive 2.2 in einem orchestrierten Lauf. Die Anordnung ist durch die 1:1-Kopie schon da. Übrig sind Menüpunkte, Doku und der Rückbau der Messhilfe.
- **Verworfen:** Zwei getrennte Prozessketten. 2.2 als reinen Layout-Umbau neu bauen. 5.1 in denselben Lauf ziehen.
- **Zurücknehmen:** Den Lauf in zwei Roadmap-Aufgaben teilen und die 2.2-Zelle Plan wieder leeren.

## Aufräumen 2.4 und Rest 2.2, Plan (2026-12-31)

- **Entscheidung:** Gespeicherte Extra-Werte, Kürzel, Sortierung und Mappings der entfallenen Optionen bleiben gespeichert und werden ignoriert. Der Menüpunkt „Bildschirm wechseln“ fällt auf iPhone und iPad weg; die Mapping-Taste `reverseScreens` bleibt wirksam. Apple TV behält neben TV-Skalierung und TV-Layout auch die bisherigen TV-Punkte Bildschirm wechseln, Bildskalierung und Zweiter Bildschirm. Mit dem DEBUG-Umschalter entfällt auch das Citra-Umschalten 4/5. Bug 2 wird geschlossen, weil der iOS-Auslöser entfällt.
- **Grund:** Keine Daten verlieren, leicht rückgängig, wenig Änderung am Original. Die vereinbarte Aufräumliste gilt für iPhone und iPad. Ohne Menüpunkt wäre der Bildschirmwechsel sonst nur noch über den Flex-Editor oder eine unwirksame Skin-Taste möglich.
- **Verworfen:** Gespeicherte Rohwerte migrieren oder löschen. `reverseScreens` mit dem Menüpunkt abschalten. Die drei TV-Punkte auf Apple TV mit entfernen, obwohl der Benutzer sie dort nicht abbestellt hat. Bug 2 offen lassen, obwohl der Menü- und Kürzelweg auf iOS entfällt.
- **Zurücknehmen:** Im Plan `.ai/feature-tasks/airplay-cleanup-and-menu.md` die Abschnitte zu Daten, Mapping und Apple TV ändern und die Umsetzung daran ausrichten.

## Aufräumen 2.4 und Rest 2.2, Plan-Review (2026-12-31)

- **Entscheidung:** Nach dem Ausblenden von `swapScreen` wird `reverseScreens` auf iOS in `MappingOption.availableOptions` angehängt, wenn jedes Spiel `supportSwapScreen` hat. `swapScreen.performAction` bleibt über diese Taste erreichbar; kein iOS-Riegel in `performAction`. Die Sortierseite filtert die sechs Punkte zusätzlich in `sortableCases` und `sortableDefaultGroupAndSort`, nur im iOS-Zweig. `project.pbxproj` verliert nur die Metrics-Zeilen der fünf iOS-Targets. Die ältere 2.2-Abnahme mit Pixelzielen 960 × 720 und dem Menüpunkt „Bildschirm wechseln“ gilt als überholt; maßgeblich ist die 1:1-Skin-Kopie.
- **Grund:** Ohne Nachziehen von `reverseScreens` wären Skin-, Controller- und Trigger-Tasten zum Bildschirmwechsel tot. Ein Riegel auf alle sechs `performAction`-Zweige würde denselben Weg sperren. Die Sortierseite liest `sortableCases`, nicht `availableOptions`. Apple TV darf `swapScreen`, `screenScaling` und `dualScreenPosition` nicht durch einen Filter ohne Compiler-Weiche verlieren.
- **Verworfen:** `PlayViewController` für den Bildschirmwechsel umbauen. Die sechs `performAction`-Zweige auf iOS sperren. Nur `availableOptions` ändern. Die ganze `project.pbxproj` neu erzeugen. Die überholten Pixelziele im Lauf doch umsetzen.
- **Zurücknehmen:** Den Plan auf den Stand vor dem Plan-Review zurücksetzen und die Umsetzung ohne diese Präzisierungen starten.

## Aufräumen 2.4 und Rest 2.2, CR-Review (2026-12-31)

- **Entscheidung:** CR-001 bleibt. Die CR-Umsetzung entfernt in `AirPlayMetalFrameTap.swift` nur `onBlitFailure` und `reportFailure()` und streicht an den vier Blit-Fehlerstellen den Aufruf, mit weiterem `return false`. Present-Hooks, Blit und Fernseheranzeige bleiben. T-008 bleibt Geräteaufgabe und wird nicht als Finding geführt.
- **Grund:** Nach dem Lösen der Messhilfe ist der Fehlschlag-Anschluss tot. Der Plan erlaubte, die Mitschnitt-Datei für einen Messanschluss zu ändern. Ein leeres `return` würde den Abbruch von `blitIfGameDrawable` unsichtbar machen.
- **Verworfen:** CR-001 streichen. Die Datei weiter unangetastet lassen. An den Fehlerstellen sofort auf Weg 1 zurückfallen. T-008 als CR-002 führen.
- **Zurücknehmen:** CR-001 wieder als offen belassen und den Fehlschlag-Anschluss stehen lassen.

