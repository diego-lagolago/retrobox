# 1.2 Bild wechselt zuverlässig

> **Inhalt:** Plan für Roadmap 1.2: Spielbild beim Verbinden, Trennen, Umschalten des Vollbildmodus und nach dem Hintergrund zuverlässig an den richtigen Ort legen, ohne schwarzen Bildschirm.

## Kontext & Ziel

Roadmap [`../roadmap.md`](../roadmap.md) → „1.2 Bild wechselt zuverlässig“. Größe M, deshalb dieser Plan.

1.1 hat die Skin-Anordnung bei Spiegelung repariert. Der zuverlässige Wechsel des Bildes beim Verbinden, Trennen, Umschalten von „AirPlay-Vollbildmodus“ und nach dem Hintergrund ist 1.2. Bekannte Lücke aus 1.1: Umschalten des Vollbildmodus während des Spiels ruft `updateAirPlay` nicht auf; `PlayViewController` beobachtet `Settings.airPlay` nicht.

**Soll:** In jedem der Abnahmefälle liegt das Bild am richtigen Ort, kein Bildschirm bleibt schwarz. 1.1 bleibt: AirPlay-Layout für zwei Bildschirme nur, wenn Mitgliedschaft, Vollbildmodus und verbundener externer Bildschirm zusammenkommen (`PurchaseManager.isMember && Settings.defalut.airPlay && ExternalSceneDelegate.isAirPlaying`). E-7 (iPad zeigt in jedem Modus das Spiel) gehört zu 2.3, nicht zu 1.2. Im eingeschalteten Vollbildmodus bleibt das bestehende Verhalten: das eine Spielbild liegt auf dem Fernseher, das iPad zeigt es nicht.

**Abgrenzung:** Bugs 4 und 5 (`bugs.md`) ändern Cursor bzw. Meldungen, nicht den Bildwechsel. AirPlay-Skalierung und -Layout, Auflösung des Fernsehers und gleichzeitiges Bild auf iPad und Fernseher gehören zu Abschnitt 2. Apple TV hat keine AirPlay-Szene. Submodule bleiben unverändert. Kein Fork.

Pfade im Code relativ zu `ManicEmu/ManicEmu/Sources/`, außer wo anders angegeben.

## Analyse vor der Umsetzung

1. **Auswirkung auf das Projekt:** `PlayViewController.updateAirPlay`, die Szenen-Beobachter, `registerAirPlayScene` / `unregisterAirPlayScene`, `ExternalSceneDelegate` (Verbinden, Trennen, Fenster ein- und ausblenden). `updateDualScreenViews` behält die 1.1-Bedingung. Keine neuen gespeicherten Daten, keine neue Abhängigkeit, keine neue Swift-Datei, `project.pbxproj` unverändert. Anschlüsse nur in diesen Originaldateien.
2. **Risiken im Betrieb:** Reihenfolge von `UIScene.willConnectNotification` / `didDisconnectNotification` und `ExternalSceneDelegate`; schwache Referenz `airPlayViewController` nach dem Trennen; wiederholtes Verbinden; Verbinden bevor `gameMetalView` existiert; Hintergrund kann die externe Szene trennen oder nur deaktivieren; ab iOS 27 steuert `UISceneAccessoryRegistration.isEnabled`, ob die externe Szene erscheint. Ohne Gerät bleibt die genaue Systemreihenfolge offen; der Plan hängt nicht von einer angenommenen Reihenfolge ab.
3. **Was Anwender wissen müssen:** Verbinden, Trennen, Umschalten des Vollbildmodus und Rückkehr aus dem Hintergrund legen das Bild jedes Mal an den richtigen Ort. Ohne Vollbildmodus spiegelt der Fernseher weiter das Gerät. Mit Vollbildmodus liegt das Spielbild weiter auf dem Fernseher. Keine neue Einstellung, kein unumkehrbarer Schritt. `documentation.md` beschreibt das aktuelle Verhalten.

## Begriffe & Systeme

- **AirPlay:** Verbindung eines Fernsehers oder anderen externen Bildschirms mit dem iPhone oder iPad. In diesem Plan gleichbedeutend mit „externer Bildschirm verbunden“.
- **Vollbildmodus:** Einstellung „AirPlay-Vollbildmodus“ (`Settings.airPlay`, Oberfläche `AirPlayTitle`). Voreinstellung an. Beschreibung in der Oberfläche: „Spielbildschirm wird im Vollbildmodus übertragen“.
- **Spiegelung:** Vollbildmodus aus. Der Fernseher zeigt dasselbe wie das Gerät, einschließlich Skin und Tasten. Das externe Fenster bleibt versteckt (`ExternalSceneDelegate.updateScene`).
- **Spielbild / `gameMetalView`:** Die eine Ansicht, die der Kern zeichnet. `updateAirPlay` verschiebt genau diese Ansicht zwischen Spielszene und Fernseherfenster.
- **Externes Fenster:** `ExternalSceneDelegate.externalWindow` mit `AirPlayViewController`. Sichtbar nur bei Mitgliedschaft, Vollbildmodus, laufendem Spiel.
- **`isAirPlaying`:** `ExternalSceneDelegate.isAirPlaying`. Wird in `scene(_:willConnectTo:)` auf `true` und in `sceneDidDisconnect` auf `false` gesetzt. Heißt nur „externe Szene ist verbunden“, nicht „Vollbildmodus an“.
- **AirPlay-Layout:** Die Anordnung zweier Bildschirme (DS, 3DS) über `Settings.airPlayLayout` und `aiplayScaledDimensions`. 1.1: gilt nur unter derselben Bedingung, unter der `updateAirPlay` das Spielbild auf den Fernseher legt.
- **Richtiger Ort:** Vollbildmodus an, Mitglied, AirPlay verbunden, `gameMetalView` vorhanden: Bild im Fernseherfenster; auf dem Gerät bleibt die Skin-Fläche ohne dieses Bild (bestehendes Vollbildverhalten, E-7 kommt mit 2.3). Sonst: Bild in der Spielszene, bei DS und 3DS beide Bildschirme sichtbar, kein schwarzer Spielbereich.
- **Menü:** Das Spielmenü (`GameOptionsView`) bei laufendem Spiel. Anhalten des Spiels ändert den Bildort nicht.
- **Spiel-Bibliothek:** Kein laufendes Spiel, Sammlung oder Einstellungen. `PlayViewController` existiert dann nicht.
- **Hintergrund:** App wechselt in den Hintergrund und zurück. `PlayViewController` beobachtet `UIScene.willDeactivateNotification` und `didActivateNotification`.
- **Szenen-Anmeldung:** Ab iOS 27 `registerAirPlayScene` mit `UISceneAccessory.externalNonInteractive`. `isEnabled` steuert, ob der Inhalt gezeigt werden soll. Darunter verbindet iOS die externe Szene über `Info.plist` und `AppDelegate.configurationForConnecting`.
- **Mitgliedschaft:** `PurchaseManager.isMember`. In Debug- und Sideload-Builds immer wahr.
- **Delta:** Referenz-Emulator `rileytestut/Delta` (AGPLv3). Nur zum Abgleich gelesen, Commit-Stand `main` `5331b81c593d3fed20acfaea4d4465c993c60f71`. Kein Code daraus übernehmen, außer der Plan nennt es. Dieser Plan übernimmt keinen Delta-Code.

## Befund aus dem Code

Stand nach 1.1, gelesen, nicht am Gerät geprüft.

### 1.1-Verhalten, bleibt

`updateDualScreenViews` (iOS): `usesCustomLayout = PurchaseManager.isMember && Settings.defalut.airPlay && ExternalSceneDelegate.isAirPlaying`. `updateAirPlay` legt das Bild nur unter derselben Bedingung auf den Fernseher. `ExternalSceneDelegate.updateScene` zeigt das Fenster nur bei Mitgliedschaft, Vollbildmodus, `PlayViewController.isGaming` und `enableAirplay`.

### Lücke aus 1.1, belegt

`PlayViewController.settingsUpdateToken` beobachtet nur `Settings.threeDSMode`, nicht `Settings.airPlay`. `ExternalSceneDelegate` beobachtet `Settings.airPlay` und blendet nur das Fenster. `PlayViewController.updateAirPlay` wird beim Umschalten des Schalters nicht aufgerufen. `Settings.defalut.airPlay` wird in `SettingsListView` und in der Mitgliedschafts-Nachfrage in `PlayViewController` geschrieben. Das Spiel liegt als Vollbild über der Sammlung; den Schalter während des Spiels erreicht man in der Praxis über die Einstellungen der App, nicht über das Spielmenü. Die Mitgliedschafts-Nachfrage setzt den Schalter im Spiel.

### Verdacht: Reaktion, bevor `ExternalSceneDelegate` bereit ist

**Belegt im Code:** `PlayViewController` ruft bei `UIScene.willConnectNotification` sofort `updateAirPlay` auf, ohne zu prüfen, ob die Meldung zur externen Szene gehört und ohne zu warten. `isAirPlaying`, `externalWindow` und `airPlayViewController` setzt erst `ExternalSceneDelegate.scene(_:willConnectTo:)`. Fehlt der Controller, tut der Vollbild-Zweig nichts. Die UIKit-Header nennen keine Reihenfolge zwischen dieser Meldung und dem Scene-Delegate.

**Belegt bei Delta:** In `GameViewController.sceneWillConnect` wartet Delta ab iOS 27 ausdrücklich eine Runde der Hauptschleife, mit dem Kommentar, dass `ExternalDisplaySceneDelegate` die Szene noch nicht fertig gespeichert haben kann. Darunter verbindet Delta sofort.

**Unbelegt ohne Gerät:** Ob die Meldung in Retrobox tatsächlich vor `willConnectTo` eintrifft. Der Plan behandelt den Fall trotzdem, weil der Code bei zu frühem Aufruf nichts nachholt, außer einem späteren `updateAirPlay` nach dem Laden des Kerns (je Kern 0 s bis über 3 s).

### Verdacht: Trennen holt das Bild nur zurück, wenn der externe Controller noch existiert

**Belegt im Code:** Der Rückhol-Zweig von `updateAirPlay` lautet `if let _ = ExternalSceneDelegate.airPlayViewController, let gameMetalView`. `airPlayViewController` ist `weak`. `sceneDidDisconnect` setzt `window = nil` und ruft `updateAirPlay` nicht auf. `PlayViewController` ruft bei `didDisconnectNotification` `updateAirPlay` auf, ebenfalls ohne Szenenfilter. Ist der Controller schon weg, bleibt `gameMetalView` ohne Superview in der Spielszene: schwarzer Spielbereich. Dieselbe Sperre verhindert das Zurückholen, wenn der Vollbildmodus ausgeht, während AirPlay verbunden bleibt und der Controller aus anderem Grund fehlt.

**Unbelegt ohne Gerät:** Ob `sceneDidDisconnect` in der Praxis vor der `didDisconnectNotification` läuft. Der Code-Pfad für den schwarzen Bildschirm existiert unabhängig davon, sobald der Controller fehlt.

### Verdacht: `registerAirPlayScene` meldet ab iOS 27 immer an

**Belegt im Code:** `registerAirPlayScene` setzt `registration.isEnabled = true` immer, unabhängig von `Settings.airPlay`. Aufruf in `viewDidLoad`, Abmelden in `viewDidDisappear` beim Schließen des Spiels. Delta setzt `displayRegistration?.isEnabled = Settings.supportsExternalDisplays` und schaltet bei Änderung der Einstellung um. `UISceneAccessoryRegistration.enabled`: „Whether the content defined by this scene accessory should be displayed or not.“

**Unbelegt ohne Gerät:** Ob die dauerhafte Anmeldung die Spiegelung ohne Vollbildmodus verhindert. Das gehört zur Geräteprüfung 1.1 und 1.2. Der Plan schaltet die Anmeldung trotzdem passend zum Vollbildmodus, analog zu Delta und zum Soll der Spiegelung.

### Weitere belegte Lücken, die die Abnahme treffen

- `UIScene.didActivateNotification` setzt nur die Emulation fort, ruft `updateAirPlay` nicht auf. Nach dem Hintergrund kann das Bild am falschen Ort oder ohne Superview liegen.
- Beim Verbinden vor Spielstart existiert `PlayViewController` noch nicht. Nach dem Laden rufen die Kern-Pfade `updateAirPlay` auf; das muss mit T-001 und T-002 zusammen den richtigen Ort treffen.
- `updateLibretroViews` und `updateCitra3DSViews` setzen Constraints nur, wenn `gameMetalView.superview == view`. Nach dem Zurückholen müssen diese Aufrufe weiterlaufen, sonst bleibt das Bild ohne Layout.
- Apple TV: `PlayViewController+tvOS` stubbt `ExternalSceneDelegate`; `updateAirPlay` und `registerAirPlayScene` sind dort durch `#if !os(tvOS)` bzw. den Kommentar ausgeschlossen.

## Relevante Normen

- [`../../AGENTS.md`](../../AGENTS.md) — Analyse, Git, Sprache; Tests ausgesetzt, Prüfung am Gerät
- [`../standards/project-autonomy.md`](../standards/project-autonomy.md)
- [`../standards/project-code-style.md`](../standards/project-code-style.md) — kleine Anschlüsse in Originaldateien, kein Aufräumen
- [`../standards/project-localization.md`](../standards/project-localization.md) — nur falls neue Oberflächentexte; dieser Plan braucht keine
- [`../standards/feature-docs.md`](../standards/feature-docs.md)
- [`../standards/definition-of-done.md`](../standards/definition-of-done.md)
- [`../standards/task-tracking.md`](../standards/task-tracking.md)
- [`../standards/security-and-errors.md`](../standards/security-and-errors.md)
- [`../architecture.md`](../architecture.md) → AirPlay, Neue Dateien, Submodule, E-6, E-7
- [`../features.md`](../features.md), [`../bugs.md`](../bugs.md), [`../../documentation.md`](../../documentation.md)
- [`../manual-tasks/device-checks.md`](../manual-tasks/device-checks.md)

## Globale Abhängigkeiten

- Umsetzung von 1.1 ist im Code (`usesCustomLayout` mit Mitgliedschaft, Vollbildmodus, `isAirPlaying`). 1.1 nicht zurückdrehen.
- Geräteprüfung 1.1 bleibt fällig und unabhängig von diesem Plan.
- E-6 und E-7 in `architecture.md` werden in 1.2 nicht umgesetzt.

## Aufgaben

### T-001: Bild unabhängig vom externen Controller zurückholen

- [ ] Beschreibung: In `PlayViewController.updateAirPlay` den Rückhol-Zweig so ändern, dass `gameMetalView` in die Spielszene kommt, sobald das Bild nicht auf dem Fernseher liegen soll. Die Bedingung `ExternalSceneDelegate.airPlayViewController` im Rückhol-Zweig entfällt. „Nicht auf dem Fernseher“ heißt: mindestens eine der drei 1.1-Bedingungen ist falsch (`PurchaseManager.isMember`, `Settings.defalut.airPlay`, `ExternalSceneDelegate.isAirPlaying`). Liegt `gameMetalView` schon in `self.view`, nur Layout und Cursor nachziehen, nicht erneut umhängen. Liegt es woanders oder nirgends: `removeFromSuperview`, `view.insertSubview(gameMetalView, belowSubview: controllerView)`, danach dieselben Aufrufe wie heute im Rückhol-Zweig: `updateLibretroViews()`, `updateCitra3DSViews()`, `updatePCSX2View()`, `updateNDSCursor()`, `updatePSVView()`. Zusätzlich `updateJGenesisView()`, `updateJ2MEView()` und `updateRuffleView()`, weil diese Constraints nur setzen, wenn `gameMetalView.superview == view`. Der Vollbild-Zweig bleibt: Bild nur verschieben, wenn Controller und `gameMetalView` beide da sind. Die 1.1-Bedingung in `updateDualScreenViews` nicht ändern. tvOS-Zweig nicht ändern. Nur Anschluss in `PlayViewController.swift`, keine neue Datei.
- Abhängigkeiten: keine
- Abnahmekriterium: Im Rückhol-Zweig von `updateAirPlay` kommt `airPlayViewController` nicht mehr vor. Fehlt der Controller und soll das Bild nicht auf dem Fernseher liegen, wird eine vorhandene `gameMetalView` unter `controllerView` in die Spielszene gelegt und die genannten Layout-Aufrufe laufen. Der Vollbild-Zweig verschiebt das Bild weiter nur bei vorhandenem `AirPlayViewController` und `gameMetalView`. Die Zeile `usesCustomLayout` auf iOS ist unverändert die 1.1-Bedingung. Am Gerät, nach T-002 bis T-005: Trennen in jedem Abnahmefall lässt das iPad nicht schwarz.

### T-002: Verbinden erst nach bereitem `ExternalSceneDelegate`

- [ ] Beschreibung: `PlayViewController` reagiert auf `UIScene.willConnectNotification` und `didDisconnectNotification` nur, wenn `notification.object` eine `UIWindowScene` mit Rolle `.windowExternalDisplayNonInteractive` (iOS 16+) oder `.windowExternalDisplay` (älter) ist. Andere Szenen, insbesondere die App-Szene, lösen kein `updateAirPlay` aus. Bei `willConnectNotification` `updateAirPlay` nicht in derselben Runde aufrufen, sondern mit `DispatchQueue.main.async` in der nächsten Runde der Hauptschleife, auf jeder iOS-Version, nicht nur ab iOS 27. Grund: `isAirPlaying` und `airPlayViewController` entstehen in `willConnectTo`; die Header sichern keine Reihenfolge zur Meldung. Zusätzlich am Ende von `ExternalSceneDelegate.scene(_:willConnectTo:)`, nachdem Fenster, Controller und `updateScene()` stehen, `PlayViewController.updateAirPlay()` aufrufen, falls ein Spiel läuft. Dann ist der Delegate sicher bereit, auch wenn die Meldung zu früh kam. Bei `didDisconnectNotification` nach dem bestehenden Setzen durch den Delegate bzw. in der nächsten Hauptschleifen-Runde `updateAirPlay` aufrufen, damit T-001 greift, auch wenn der Controller schon `nil` ist. `ExternalSceneDelegate.sceneDidDisconnect` ruft nach `isAirPlaying = false` ebenfalls `PlayViewController.updateAirPlay()` auf. `PlayViewController.updateAirPlay()` bleibt der einzige öffentliche Einstieg (`static func updateAirPlay()` existiert). Kein Warten mit fester Verzögerung in Sekunden. Kein Delta-Code kopieren.
- Abhängigkeiten: T-001
- Abnahmekriterium: Die beiden Szenen-Beobachter in `PlayViewController` ignorieren Meldungen, deren Objekt keine externe Fenster-Szene ist. Der Connect-Beobachter ruft `updateAirPlay` erst in der nächsten Runde der Hauptschleife auf. `ExternalSceneDelegate.willConnectTo` und `sceneDidDisconnect` rufen `PlayViewController.updateAirPlay()` auf, `willConnectTo` erst nach gesetztem `airPlayViewController` und `isAirPlaying == true`, `sceneDidDisconnect` nach `isAirPlaying == false`. Am Gerät: AirPlay bei laufendem Spiel verbinden, Vollbildmodus an: Bild erscheint auf dem Fernseher, ohne dass das Spiel neu gestartet werden muss. Trennen: Bild zurück auf dem iPad, nicht schwarz.

### T-003: Vollbildmodus während des Spiels umschalten

- [ ] Beschreibung: In `PlayViewController` `Settings.airPlay` beobachten, analog zu `ExternalSceneDelegate` und zum bestehenden `threeDSMode`-Token. Bei Änderung `updateAirPlay()` aufrufen. Den Token in `deinit` auf `nil` setzen, wie die anderen Settings-Token. `ExternalSceneDelegate` blendet das Fenster weiter selbst ein und aus; das Beobachten dort bleibt. Die Mitgliedschafts-Nachfrage, die `Settings.defalut.airPlay = true` setzt und danach `updateAirPlay` aufruft, bleibt. 1.1-Bedingung unverändert: nach dem Ausschalten gilt wieder die Skin-Anordnung, nach dem Einschalten bei verbundenem AirPlay das AirPlay-Layout und das Bild auf dem Fernseher. Den Schalter in der Oberfläche nicht ins Spielmenü legen; das Umschalten meint die vorhandene Einstellung „AirPlay-Vollbildmodus“.
- Abhängigkeiten: T-001, T-002
- Abnahmekriterium: `PlayViewController` besitzt einen Observer auf `Settings.airPlay`, der bei `.change` `updateAirPlay()` aufruft, und gibt ihn in `deinit` frei. `threeDSMode` bleibt beobachtet. Am Gerät, Spiel läuft, AirPlay verbunden: Vollbildmodus aus → an: Bild auf dem Fernseher. An → aus: Bild auf dem iPad in Skin-Anordnung, Fernseher spiegelt, iPad nicht schwarz. Dasselbe bei offenem Spielmenü. `updateDualScreenViews` folgt weiter der 1.1-Bedingung.

### T-004: Nach dem Hintergrund den Bildort neu setzen

- [ ] Beschreibung: Im bestehenden Beobachter von `UIScene.didActivateNotification` in `PlayViewController` nach der Rückkehr in den Vordergrund `updateAirPlay()` aufrufen, zusätzlich zum Fortsetzen der Emulation. Nur reagieren, wenn die Meldung zur Szene des Spiel-Fensters oder zur externen Szene gehört; Meldungen anderer Szenen ignorieren. `willDeactivateNotification` pausiert weiter nur. Kein neues Verhalten für Save States oder Ton.
- Abhängigkeiten: T-001, T-002
- Abnahmekriterium: Der `didActivate`-Beobachter ruft `updateAirPlay()` auf. Am Gerät: Spiel läuft, AirPlay verbunden, App in den Hintergrund, zurück: Bild am richtigen Ort für den aktuellen Vollbildmodus, kein Bildschirm schwarz. Dasselbe mit Vollbildmodus aus. Wenn iOS AirPlay im Hintergrund trennt, gilt nach der Rückkehr der getrennte Zustand aus T-001 und T-002.

### T-005: Szenen-Anmeldung ab iOS 27 folgt dem Vollbildmodus

- [ ] Beschreibung: Ab iOS 27 bleibt `registerAirPlayScene` beim Spielstart. `registration.isEnabled` ist `true` genau dann, wenn `PurchaseManager.isMember && Settings.defalut.airPlay`, sonst `false`. Bei Änderung von `Settings.airPlay` oder der Mitgliedschaft denselben Wert setzen, Registrierung nicht doppelt anlegen (`airPlaySceneRegistration == nil` bleibt die Sperre gegen doppeltes Registrieren). Ausschalten von `isEnabled` ersetzt nicht das Abmelden beim Schließen des Spiels. Auf iOS vor 27 entfällt diese Aufgabe; dort verbindet das System die externe Szene weiter über `Info.plist`. Ziel: Ohne Vollbildmodus soll das System spiegeln können, statt die externe Szene zu zeigen. `Info.plist` und `AppDelegate` bleiben unverändert. Zeigt die Geräteprüfung danach, dass die Spiegelung ohne Vollbildmodus trotzdem scheitert, ist das ein Nebenbefund in `bugs.md`, kein Umbau in dieser Aufgabe. Submodule unverändert.
- Abhängigkeiten: T-003
- Abnahmekriterium: In `registerAirPlayScene` bzw. der Stelle, die `isEnabled` setzt, ist `isEnabled` an Mitgliedschaft und `Settings.defalut.airPlay` gebunden, nicht fest `true`. Spielstart mit Vollbildmodus aus: `isEnabled` ist `false`. Umschalten auf an: `isEnabled` wird `true`. Umschalten auf aus: `isEnabled` wird `false`. Abmelden beim Schließen des Spiels bleibt. Am Gerät auf iOS 27, soweit vorhanden: Vollbildmodus aus, AirPlay verbinden, Spiel starten: Fernseher spiegelt das iPad wie in 1.1. Vollbildmodus an: Fernseher zeigt das Spielbild.

### T-006: Ist-Stand, Architektur, Anleitung und Geräteprüfung

- [ ] Beschreibung: `documentation.md` so anpassen, dass der Abschnitt „AirPlay-Vollbildmodus“ das aktuelle Verhalten nach 1.2 beschreibt: Verbinden und Trennen vor dem Spiel, im Spiel und bei offenem Spielmenü; Umschalten des Schalters; Rückkehr aus dem Hintergrund. Neueinrichtung, keine Upgrade-Sätze, keine Code-Namen. Den Satz zur Voreinstellung aus 1.1 behalten. `.ai/features.md` bleibt unverändert: Der Ist-Stand beschreibt die beiden AirPlay-Modi bereits, den zuverlässigen Wechsel trägt die Anleitung, keine Chronik. `.ai/architecture.md` → AirPlay: die Tabellenzeile zu `updateAirPlay`, `registerAirPlayScene`, `updateDualScreenViews` auf den neuen Stand bringen (warten bis der Delegate bereit ist, Zurückholen ohne Controller, Anmeldung folgt dem Vollbildmodus, Beobachten des Schalters, Abgleich nach dem Hintergrund). Die 1.1-Aussage zum AirPlay-Layout bleibt. Entscheidungen E-6 und E-7 nicht ändern. In `.ai/manual-tasks/device-checks.md` einen Abschnitt „1.2 Bild wechselt zuverlässig“ anlegen, Schritte unten. In `.ai/roadmap.md` → „Fällige manuelle Prüfungen“ die Zeile `- [ ] 1.2 Bild wechselt zuverlässig — [Anleitung](./manual-tasks/device-checks.md)` ergänzen. Schema `ManicEmuDebug`. `roadmap.md` sonst in dieser Plan-Aufgabe nicht umschreiben; die Prozesszellen setzt der jeweilige Lauf.
- Abhängigkeiten: T-001, T-002, T-003, T-004, T-005
- Abnahmekriterium: `documentation.md` beschreibt Verbinden, Trennen, Umschalten und Hintergrund so, wie der Code es nach T-001 bis T-005 tut, und nennt weiter Spiegelung ohne Vollbildmodus und Übertragung mit Vollbildmodus. `architecture.md` → AirPlay entspricht dem neuen Anschluss. `device-checks.md` enthält die Schritte 1.2. `.ai/features.md` ist unverändert. Kein Satz in der Anleitung verlangt E-7 oder ein Bild gleichzeitig auf iPad und Fernseher.

Geräteprüfung 1.2, in `device-checks.md` zu übernehmen. Jeder Schritt: Bild am richtigen Ort, kein Bildschirm schwarz. iPad. Systeme: ein DS-Spiel, ein 3DS-Spiel (Azahar; Citra wenn auf dem Gerät startbar), ein System mit einem Bildschirm (z. B. GBA oder SNES). Vollbildmodus in der Voreinstellung an; für Spiegelung den Schalter vorher ausschalten.

1. Vollbildmodus an. AirPlay in der Spiel-Bibliothek verbinden, dann Spiel starten. Fernseher zeigt das Spielbild.
2. Spiel läuft, Spielmenü zu. AirPlay trennen. iPad zeigt das Spiel wieder.
3. Spiel läuft. AirPlay verbinden. Fernseher zeigt das Spielbild.
4. Spielmenü öffnen, AirPlay verbinden und trennen. Nach jedem Schritt richtiger Ort.
5. Vollbildmodus aus, AirPlay verbinden, Spiel starten. Fernseher spiegelt das iPad, beide DS- bzw. 3DS-Bildschirme sichtbar, 1.1 bleibt.
6. Spiel läuft, AirPlay verbunden. Vollbildmodus an → aus und aus → an. Jeweils richtiger Ort.
7. Spiel läuft, AirPlay verbunden, einmal mit Vollbildmodus an, einmal aus. App in den Hintergrund, zurück. Bild am richtigen Ort.
8. Schritte 1 bis 4 und 6 mit dem System mit einem Bildschirm wiederholen.

## Während des Baus definieren

Keine. Die offenen Laufzeitfragen (Reihenfolge der Szenen-Meldungen, Wirkung der dauerhaften iOS-27-Anmeldung auf die Spiegelung) sind ohne Gerät nicht messbar; der Plan legt das Verhalten trotzdem fest und prüft es in der Geräteanleitung.

## Autonome Entscheidungen zu diesem Plan

Protokoll: [`../autonomous-decisions.md`](../autonomous-decisions.md). Kurz:

- „Menü“ in der Abnahme ist das Spielmenü. Verbinden in der Spiel-Bibliothek ist „vor dem Spiel“.
- Warten auf den Delegate auf jeder iOS-Version, plus Aufruf aus `willConnectTo` / `sceneDidDisconnect`.
- Rückholen ohne Prüfung auf `airPlayViewController`.
- Ab iOS 27 `isEnabled` an Mitgliedschaft und Vollbildmodus, Registrierung selbst bleibt am Spiel-Lebenszyklus.
- `PlayViewController` beobachtet `Settings.airPlay`.
- Nach `didActivate` `updateAirPlay`.
- E-7 und Bugs 4 und 5 gehören nicht zu 1.2.
- Kein Fork, keine neue Datei.
