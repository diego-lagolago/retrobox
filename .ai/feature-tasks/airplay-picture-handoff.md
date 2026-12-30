# 1.2 Bild wechselt zuverlässig

> **Inhalt:** Plan für Roadmap 1.2: Spielbild beim Verbinden, Trennen, Umschalten des Vollbildmodus und nach dem Hintergrund zuverlässig an den richtigen Ort legen, ohne schwarzen Bildschirm.

## Kontext & Ziel

Roadmap [`../roadmap.md`](../roadmap.md) → „1.2 Bild wechselt zuverlässig“. Größe M, deshalb dieser Plan.

1.1 hat die Skin-Anordnung bei Spiegelung repariert. Der zuverlässige Wechsel des Bildes beim Verbinden, Trennen, Umschalten von „AirPlay-Vollbildmodus“ und nach dem Hintergrund ist 1.2. Bekannte Lücke aus 1.1: Umschalten des Vollbildmodus während des Spiels ruft `updateAirPlay` nicht auf; `PlayViewController` beobachtet `Settings.airPlay` nicht.

**Soll:** In jedem der Abnahmefälle liegt das Bild am richtigen Ort, kein Bildschirm bleibt schwarz. 1.1 bleibt: AirPlay-Layout für zwei Bildschirme nur, wenn Mitgliedschaft, Vollbildmodus und verbundener externer Bildschirm zusammenkommen (`PurchaseManager.isMember && Settings.defalut.airPlay && ExternalSceneDelegate.isAirPlaying`). E-7 (iPad zeigt in jedem Modus das Spiel) gehört zu 2.3, nicht zu 1.2. Im eingeschalteten Vollbildmodus bleibt das bestehende Verhalten: das eine Spielbild liegt auf dem Fernseher, das iPad zeigt es nicht.

**Abgrenzung:** Bugs 4 und 5 (`bugs.md`) ändern Cursor bzw. Meldungen, nicht den Bildwechsel. AirPlay-Skalierung und -Layout, Auflösung des Fernsehers und gleichzeitiges Bild auf iPad und Fernseher gehören zu Abschnitt 2. Apple TV hat keine AirPlay-Szene. Submodule bleiben unverändert. Kein Fork. Dieser Plan setzt E-7 nicht um und lässt das iPad im Vollbildmodus ohne Spielbild, wie heute.

Pfade im Code relativ zu `ManicEmu/ManicEmu/Sources/`, außer wo anders angegeben.

## Analyse vor der Umsetzung

1. **Auswirkung auf das Projekt:** `PlayViewController.updateAirPlay`, die Szenen-Beobachter, `registerAirPlayScene` / `unregisterAirPlayScene`, `ExternalSceneDelegate` (Verbinden, Trennen, Fenster ein- und ausblenden). `updateDualScreenViews` behält die 1.1-Bedingung. Keine neuen gespeicherten Daten, keine neue Abhängigkeit, keine neue Swift-Datei, `project.pbxproj` unverändert. Anschlüsse nur in diesen Originaldateien.
2. **Risiken im Betrieb:** Reihenfolge von `UIScene.willConnectNotification` / `didDisconnectNotification` und `ExternalSceneDelegate`; schwache Referenz `airPlayViewController` nach dem Trennen; wiederholtes Verbinden; doppelte Aufrufe von `updateAirPlay` aus Notification und Delegate; Verbinden bevor `gameMetalView` existiert; Hintergrund kann die externe Szene trennen oder nur deaktivieren; ab iOS 27 steuert `UISceneAccessoryRegistration.isEnabled`, ob die externe Szene erscheint. Ohne Gerät bleibt die genaue Systemreihenfolge offen; der Plan hängt nicht von einer angenommenen Reihenfolge ab.
3. **Was Anwender wissen müssen:** Verbinden, Trennen, Umschalten des Vollbildmodus und Rückkehr aus dem Hintergrund legen das Bild jedes Mal an den richtigen Ort. Ohne Vollbildmodus spiegelt der Fernseher weiter das Gerät. Mit Vollbildmodus liegt das Spielbild weiter auf dem Fernseher. Keine neue Einstellung, kein unumkehrbarer Schritt. `documentation.md` beschreibt das aktuelle Verhalten.

## Begriffe & Systeme

- **AirPlay:** Verbindung eines Fernsehers oder anderen externen Bildschirms mit dem iPhone oder iPad. In diesem Plan gleichbedeutend mit „externer Bildschirm verbunden“.
- **Vollbildmodus:** Einstellung „AirPlay-Vollbildmodus“ (`Settings.airPlay`, Oberfläche `AirPlayTitle`). Voreinstellung an. Beschreibung in der Oberfläche: „Spielbildschirm wird im Vollbildmodus übertragen“.
- **Spiegelung:** Vollbildmodus aus. Der Fernseher zeigt dasselbe wie das Gerät, einschließlich Skin und Tasten. Das externe Fenster bleibt versteckt (`ExternalSceneDelegate.updateScene`).
- **Spielbild / `gameMetalView`:** Die eine Ansicht, die der Kern zeichnet. `updateAirPlay` verschiebt genau diese Ansicht zwischen Spielszene und Fernseherfenster.
- **Externes Fenster:** `ExternalSceneDelegate.externalWindow` mit `AirPlayViewController`. Sichtbar nur bei Mitgliedschaft, Vollbildmodus, laufendem Spiel.
- **`isAirPlaying`:** `ExternalSceneDelegate.isAirPlaying`. Wird in `scene(_:willConnectTo:)` auf `true` und in `sceneDidDisconnect` auf `false` gesetzt. Heißt nur „externe Szene ist verbunden“, nicht „Vollbildmodus an“.
- **Szenen-Rolle:** Die Rolle liegt an `UIScene.session.role`, nicht an `UIWindowScene` selbst. Swift-Namen im iOS-27-SDK und im bestehenden `AppDelegate.configurationForConnecting`: ab iOS 16 `.windowExternalDisplayNonInteractive`, darunter `.windowExternalDisplay`. Apple legt bei `UIScene.willConnectNotification`, `didDisconnectNotification` und `didActivateNotification` die betroffene `UIScene` in `notification.object`.
- **AirPlay-Layout:** Die Anordnung zweier Bildschirme (DS, 3DS) über `Settings.airPlayLayout` und `aiplayScaledDimensions`. 1.1: gilt nur unter derselben Bedingung, unter der `updateAirPlay` das Spielbild auf den Fernseher legt.
- **Richtiger Ort:** Vollbildmodus an, Mitglied, AirPlay verbunden, `gameMetalView` vorhanden: Bild im Fernseherfenster; auf dem Gerät bleibt die Skin-Fläche ohne dieses Bild (bestehendes Vollbildverhalten, E-7 kommt mit 2.3). Sonst: Bild in der Spielszene, bei DS und 3DS beide Bildschirme sichtbar, kein schwarzer Spielbereich.
- **Menü:** Das Spielmenü (`GameOptionsView`) bei laufendem Spiel. Anhalten des Spiels ändert den Bildort nicht. Der Eintrag AirPlay im Spielmenü öffnet nur die Nutzungsanleitung, nicht den Schalter „AirPlay-Vollbildmodus“.
- **Spiel-Bibliothek:** Kein laufendes Spiel, Sammlung oder Einstellungen. `PlayViewController` existiert dann nicht. Das Spiel wird mit `modalPresentationStyle = .fullScreen` präsentiert und verdeckt die Einstellungen.
- **Hintergrund:** App wechselt in den Hintergrund und zurück. `PlayViewController` beobachtet `UIScene.willDeactivateNotification` und `didActivateNotification`.
- **Szenen-Anmeldung:** Ab iOS 27 `registerAirPlayScene` mit `UISceneAccessory.externalNonInteractive`. `isEnabled` steuert, ob der Inhalt gezeigt werden soll. Darunter verbindet iOS die externe Szene über `Info.plist` und `AppDelegate.configurationForConnecting`.
- **Mitgliedschaft:** `PurchaseManager.isMember`. In Debug- und Sideload-Builds immer wahr.
- **`PlayViewController.updateAirPlay()` (static):** Öffentlicher Einstieg in `PlayViewController.swift`, ohne `#if os(tvOS)`. Ruft die private Instanzmethode auf, falls ein Spiel läuft. Die Instanzmethode ist auf tvOS leer (`#if !os(tvOS)`). `ExternalSceneDelegate.swift` liegt nur in den iOS-Targets; der Aufruf von dort braucht kein zusätzliches `#if`. `PlayViewController.swift` wird auch für Apple TV gebaut: neue Rollenprüfungen in den Beobachtern sind auf tvOS gültig; `airPlayViewController` gibt es am tvOS-Stub nicht und bleibt hinter `#if !os(tvOS)`.
- **Delta:** Referenz-Emulator `rileytestut/Delta` (AGPLv3). Gelesen zum Abgleich, Commit `5331b81c593d3fed20acfaea4d4465c993c60f71`. Kein Code daraus übernehmen. Dieser Plan übernimmt keinen Delta-Code.

## Befund aus dem Code

Stand nach 1.1, gelesen, nicht am Gerät geprüft.

### 1.1-Verhalten, bleibt

`updateDualScreenViews` (iOS): `usesCustomLayout = PurchaseManager.isMember && Settings.defalut.airPlay && ExternalSceneDelegate.isAirPlaying`. `updateAirPlay` legt das Bild nur unter derselben Bedingung auf den Fernseher. `ExternalSceneDelegate.updateScene` zeigt das Fenster nur bei Mitgliedschaft, Vollbildmodus, `PlayViewController.isGaming` und `enableAirplay`.

### Lücke aus 1.1, belegt

`PlayViewController.settingsUpdateToken` beobachtet nur `Settings.threeDSMode`, nicht `Settings.airPlay`. `ExternalSceneDelegate` beobachtet `Settings.airPlay` und blendet nur das Fenster. `PlayViewController.updateAirPlay` wird beim Umschalten des Schalters nicht aufgerufen. `Settings.defalut.airPlay` wird in `SettingsListView` und in der Mitgliedschafts-Nachfrage in `PlayViewController` geschrieben. Das Spiel liegt als Vollbild über der Sammlung; der Schalter steht unter Einstellungen → Erweitert und ist während des laufenden Spiels in der Oberfläche nicht erreichbar. Die Mitgliedschafts-Nachfrage setzt den Schalter im Spiel. Der Observer bleibt trotzdem nötig, damit jeder Schreibvorgang bei lebendem `PlayViewController` den Bildort nachzieht.

### UIKit-Rollen, belegt

`UIWindowSceneSessionRoleExternalDisplayNonInteractive` (Swift: `.windowExternalDisplayNonInteractive`, ab iOS 16) und das ältere `.windowExternalDisplay` stehen im iOS-27-SDK, in Apples Dokumentation zu `UISceneSession.Role` und bereits in `AppDelegate.configurationForConnecting`. `UIWindowScene` selbst hat keine Eigenschaft `role`. Erkennung deshalb: `notification.object as? UIScene`, dann `session.role`, dieselbe Verzweigung wie in `AppDelegate`. Den Delegate-Typ der Szene nicht prüfen: beim Verbinden kann `willConnectTo` noch nicht gelaufen sein.

`static func updateAirPlay()` steht in `PlayViewController.swift` und ist von `ExternalSceneDelegate` auf den iOS-Targets aufrufbar.

### Verdacht: Reaktion, bevor `ExternalSceneDelegate` bereit ist

**Belegt im Code:** `PlayViewController` ruft bei `UIScene.willConnectNotification` sofort `updateAirPlay` auf, ohne zu prüfen, ob die Meldung zur externen Szene gehört und ohne zu warten. `isAirPlaying`, `externalWindow` und `airPlayViewController` setzt erst `ExternalSceneDelegate.scene(_:willConnectTo:)`. Die UIKit-Header und Apples Dokumentation nennen keine Reihenfolge zwischen dieser Meldung und dem Scene-Delegate; die Dokumentation sagt nur, dass UIKit zusätzlich die Delegate-Methode aufruft.

**Belegt bei Delta** (Commit oben, `Delta/Emulation/GameViewController.swift`): `sceneWillConnect` filtert `notification.object as? ExternalDisplayScene`. Ab iOS 27 wartet Delta eine Runde der Hauptschleife, Kommentar: der Delegate könne `accessoryIdentifier` noch nicht gespeichert haben. Darunter verbindet Delta sofort. Delta prüft die externe Szene über `session.role == .windowExternalDisplay`.

**Unbelegt ohne Gerät:** Ob die Meldung in Retrobox tatsächlich vor `willConnectTo` eintrifft. Der Plan behandelt den Fall trotzdem, weil der Code bei zu frühem Aufruf nichts nachholt, außer einem späteren `updateAirPlay` nach dem Laden des Kerns (je Kern 0 s bis über 3 s). Retrobox speichert `isAirPlaying` und den Controller auf jeder iOS-Version erst in `willConnectTo`, deshalb gilt das Warten hier auf jeder iOS-Version, nicht nur ab iOS 27.

### Verdacht: Trennen holt das Bild nur zurück, wenn der externe Controller noch existiert

**Belegt im Code:** Der Rückhol-Zweig von `updateAirPlay` lautet `if let _ = ExternalSceneDelegate.airPlayViewController, let gameMetalView`. `airPlayViewController` ist `weak`. `sceneDidDisconnect` setzt `window = nil` und ruft `updateAirPlay` nicht auf. `PlayViewController` ruft bei `didDisconnectNotification` `updateAirPlay` auf, ebenfalls ohne Szenenfilter. Ist der Controller schon weg, bleibt `gameMetalView` ohne Superview in der Spielszene: schwarzer Spielbereich. Dieselbe Sperre verhindert das Zurückholen, wenn der Vollbildmodus ausgeht, während AirPlay verbunden bleibt und der Controller aus anderem Grund fehlt.

**Unbelegt ohne Gerät:** Ob `sceneDidDisconnect` in der Praxis vor der `didDisconnectNotification` läuft. Der Code-Pfad für den schwarzen Bildschirm existiert unabhängig davon, sobald der Controller fehlt.

### Verdacht: `registerAirPlayScene` meldet ab iOS 27 immer an

**Belegt im Code:** `registerAirPlayScene` setzt `registration.isEnabled = true` immer, unabhängig von `Settings.airPlay`. Aufruf in `viewDidLoad`, Abmelden in `viewDidDisappear` beim Schließen des Spiels. Delta setzt `displayRegistration?.isEnabled = Settings.supportsExternalDisplays` und schaltet bei Änderung der Einstellung um. `UISceneAccessoryRegistration.enabled`: „Whether the content defined by this scene accessory should be displayed or not.“

**Unbelegt ohne Gerät:** Ob die dauerhafte Anmeldung die Spiegelung ohne Vollbildmodus verhindert. Das gehört zur Geräteprüfung 1.1 und 1.2. Der Plan schaltet die Anmeldung trotzdem passend zum Vollbildmodus, analog zu Delta und zum Soll der Spiegelung.

### Weitere belegte Lücken, die die Abnahme treffen

- `UIScene.didActivateNotification` setzt nur die Emulation fort, ruft `updateAirPlay` nicht auf. Nach dem Hintergrund kann das Bild am falschen Ort oder ohne Superview liegen.
- Beim Verbinden vor Spielstart existiert `PlayViewController` noch nicht. Nach dem Laden rufen die Kern-Pfade `updateAirPlay` auf; das muss mit T-001 und T-002 zusammen den richtigen Ort treffen.
- `updateLibretroViews`, `updateCitra3DSViews`, `updateJGenesisView`, `updateJ2MEView`, `updateRuffleView`, `updatePCSX2View` und `updatePSVView` setzen Constraints nur, wenn `gameMetalView.superview == view`. Nach dem Zurückholen müssen diese Aufrufe weiterlaufen, sonst bleibt das Bild ohne Layout.
- Apple TV: `PlayViewController+tvOS` stubbt `ExternalSceneDelegate`; `updateAirPlay` und `registerAirPlayScene` sind dort durch `#if !os(tvOS)` bzw. den Kommentar ausgeschlossen.
- `addLibretroView` entfernt die bisherigen Unteransichten und setzt das Bild neu. Ein zweiter Vollbild-Aufruf von `updateAirPlay` ist der bestehende Weg für Skalierung und Layout und muss das Bild erneut einsetzen dürfen.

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

## Aufgaben-Markierung

Offene Aufgaben bleiben `- [ ]`. `plan-run` markiert eine erledigte Aufgabe als `- [✅] (JJJJ-MM-TT)` gemäß [`../standards/task-tracking.md`](../standards/task-tracking.md). Das Format `- [x]` aus dem allgemeinen Skill `plan-run` gilt in diesem Projekt nicht. Task-IDs bleiben unverändert.

## Aufgaben

### T-001: Bild unabhängig vom externen Controller zurückholen

- [✅] (2026-12-30) Beschreibung: In `PlayViewController.updateAirPlay` den Rückhol-Zweig so ändern, dass `gameMetalView` in die Spielszene kommt, sobald das Bild nicht auf dem Fernseher liegen soll. Die Bedingung `ExternalSceneDelegate.airPlayViewController` im Rückhol-Zweig entfällt. „Nicht auf dem Fernseher“ heißt: mindestens eine der drei 1.1-Bedingungen ist falsch (`PurchaseManager.isMember`, `Settings.defalut.airPlay`, `ExternalSceneDelegate.isAirPlaying`). Liegt `gameMetalView` schon in `self.view`, nur Layout und Cursor nachziehen, nicht erneut umhängen. Liegt es woanders oder nirgends: `removeFromSuperview`, `view.insertSubview(gameMetalView, belowSubview: controllerView)`, danach dieselben Aufrufe wie heute im Rückhol-Zweig: `updateLibretroViews()`, `updateCitra3DSViews()`, `updatePCSX2View()`, `updateNDSCursor()`, `updatePSVView()`. Zusätzlich `updateJGenesisView()`, `updateJ2MEView()` und `updateRuffleView()`, weil diese Constraints nur setzen, wenn `gameMetalView.superview == view`. Der Vollbild-Zweig bleibt: Bild nur verschieben, wenn Controller und `gameMetalView` beide da sind. Im Vollbild-Zweig das Bild auch dann erneut einsetzen, wenn es schon im Fernseherfenster liegt; `addLibretroView` und die Aufrufe für Skalierung und Layout brauchen das. `updateAirPlay` muss wiederholte Aufrufe vertragen: Notification und Delegate dürfen nacheinander denselben Endzustand setzen, das Bild darf danach nicht ohne Superview bleiben. Der Rückhol-Zweig darf ein bereits in `self.view` liegendes Bild nicht kurz abhängen. Die 1.1-Bedingung in `updateDualScreenViews` nicht ändern. tvOS-Zweig nicht ändern. E-7 nicht umsetzen: im Vollbildmodus bleibt das Spielbild auf dem Fernseher. Nur Anschluss in `PlayViewController.swift`, keine neue Datei.
- Abhängigkeiten: keine
- Abnahmekriterium: Im Rückhol-Zweig von `updateAirPlay` kommt `airPlayViewController` nicht mehr vor. Fehlt der Controller und soll das Bild nicht auf dem Fernseher liegen, wird eine vorhandene `gameMetalView` unter `controllerView` in die Spielszene gelegt und die genannten Layout-Aufrufe laufen. Liegt das Bild schon in `self.view`, bleibt es dort und die Layout-Aufrufe laufen. Der Vollbild-Zweig verschiebt das Bild weiter nur bei vorhandenem `AirPlayViewController` und `gameMetalView` und setzt es bei wiederholtem Aufruf erneut ein. Zwei aufeinanderfolgende Aufrufe von `updateAirPlay` lassen `gameMetalView` mit Superview am Ort, den die drei 1.1-Bedingungen verlangen. Die Zeile `usesCustomLayout` auf iOS ist unverändert die 1.1-Bedingung. Am Gerät, nach T-002 bis T-005: Trennen in jedem Abnahmefall lässt das iPad nicht schwarz.

### T-002: Verbinden erst nach bereitem `ExternalSceneDelegate`

- [✅] (2026-12-30) Beschreibung: `PlayViewController` reagiert auf `UIScene.willConnectNotification` und `didDisconnectNotification` nur, wenn `notification.object` eine `UIScene` ist, deren `session.role` die externe Anzeige meint: ab iOS 16 `.windowExternalDisplayNonInteractive`, darunter `.windowExternalDisplay`. Dieselbe Verzweigung wie in `AppDelegate.configurationForConnecting`. Nicht `UIWindowScene.role` lesen. Nicht den Delegate-Typ prüfen. Andere Szenen, insbesondere die App-Szene, lösen kein `updateAirPlay` aus. Bei `willConnectNotification` und bei `didDisconnectNotification` `updateAirPlay` nicht in derselben Runde aufrufen, sondern mit `DispatchQueue.main.async` in der nächsten Runde der Hauptschleife, auf jeder iOS-Version, nicht nur ab iOS 27. Grund: `isAirPlaying` und `airPlayViewController` entstehen bzw. fallen in den Delegate-Methoden; die Header sichern keine Reihenfolge zur Meldung. Zusätzlich am Ende von `ExternalSceneDelegate.scene(_:willConnectTo:)`, nachdem Fenster, Controller und `updateScene()` stehen, `PlayViewController.updateAirPlay()` aufrufen. Dann ist der Delegate sicher bereit, auch wenn die Meldung zu früh kam. `ExternalSceneDelegate.sceneDidDisconnect` ruft nach `isAirPlaying = false` ebenfalls `PlayViewController.updateAirPlay()` auf. `PlayViewController.updateAirPlay()` bleibt der einzige öffentliche Einstieg; `static func updateAirPlay()` existiert und ist von `ExternalSceneDelegate` auf den iOS-Targets aufrufbar. Doppelte Aufrufe aus verzögerter Meldung und Delegate sind erlaubt und müssen T-001 erfüllen. Fehlt beim verzögerten Connect-Aufruf noch `gameMetalView`, tun die späteren Kern-Pfade den Rest. Kein Warten mit fester Verzögerung in Sekunden. Kein Delta-Code kopieren. Die Beobachter in `PlayViewController.swift` dürfen auf tvOS weiterlaufen; die Instanzmethode bleibt dort leer.
- Abhängigkeiten: T-001
- Abnahmekriterium: Die beiden Szenen-Beobachter in `PlayViewController` ignorieren Meldungen, deren Objekt keine Szene mit externer Session-Rolle ist. Connect- und Disconnect-Beobachter rufen `updateAirPlay` erst in der nächsten Runde der Hauptschleife auf. `ExternalSceneDelegate.willConnectTo` und `sceneDidDisconnect` rufen `PlayViewController.updateAirPlay()` auf, `willConnectTo` erst nach gesetztem `airPlayViewController` und `isAirPlaying == true`, `sceneDidDisconnect` nach `isAirPlaying == false`. Am Gerät: AirPlay bei laufendem Spiel verbinden, Vollbildmodus an: Bild erscheint auf dem Fernseher, ohne dass das Spiel neu gestartet werden muss. Trennen: Bild zurück auf dem iPad, nicht schwarz.

### T-003: Vollbildmodus während des Spiels umschalten

- [✅] (2026-12-30) Beschreibung: Den bestehenden `settingsUpdateToken` in `PlayViewController` um `Settings.airPlay` erweitern (`keyPaths` enthält weiter `threeDSMode` und zusätzlich `airPlay`). Bei Änderung von `airPlay` `updateAirPlay()` aufrufen und, ab iOS 27, denselben `isEnabled`-Wert wie in T-005 setzen. `deinit` setzt `settingsUpdateToken` schon auf `nil`. `ExternalSceneDelegate` blendet das Fenster weiter selbst ein und aus; das Beobachten dort bleibt. Die Mitgliedschafts-Nachfrage, die `Settings.defalut.airPlay = true` setzt und danach `updateAirPlay` aufruft, bleibt; im selben `MembershipChange`-Zweig ab iOS 27 `isEnabled` nach T-005 setzen. 1.1-Bedingung unverändert: nach dem Ausschalten gilt wieder die Skin-Anordnung, nach dem Einschalten bei verbundenem AirPlay das AirPlay-Layout und das Bild auf dem Fernseher. Den Schalter in der Oberfläche nicht ins Spielmenü legen; das Umschalten meint die vorhandene Einstellung „AirPlay-Vollbildmodus“. Während das Spiel präsentiert ist, verdeckt es die Einstellungen; der Observer gilt für jeden Schreibvorgang bei lebendem Controller, einschließlich der Mitgliedschafts-Nachfrage.
- Abhängigkeiten: T-001, T-002
- Abnahmekriterium: `settingsUpdateToken` beobachtet `Settings.airPlay` und `Settings.threeDSMode`. Eine Änderung von `airPlay` ruft `updateAirPlay()` auf. `threeDSMode` bleibt beobachtet. Am Gerät: Schalter vor dem Spielstart setzen, dann mit verbundenem AirPlay starten, Vollbild an und aus, jeweils richtiger Ort. Setzt die Mitgliedschafts-Nachfrage den Schalter bei laufendem Spiel auf an, folgt der Bildort. `updateDualScreenViews` folgt weiter der 1.1-Bedingung.

### T-004: Nach dem Hintergrund den Bildort neu setzen

- [✅] (2026-12-30) Beschreibung: Im bestehenden Beobachter von `UIScene.didActivateNotification` in `PlayViewController` nach der Rückkehr in den Vordergrund `updateAirPlay()` aufrufen, zusätzlich zum Fortsetzen der Emulation. Nur reagieren, wenn `notification.object` die Szene des Spiel-Fensters ist (`self.hostingWindowScene`) oder eine Szene mit externer Session-Rolle wie in T-002. Meldungen anderer Szenen ignorieren. `willDeactivateNotification` pausiert weiter nur. Kein neues Verhalten für Save States oder Ton. Wiederholter Aufruf von `updateAirPlay` muss T-001 erfüllen.
- Abhängigkeiten: T-001, T-002
- Abnahmekriterium: Der `didActivate`-Beobachter ruft `updateAirPlay()` auf, und zwar nur für die Spielszene oder die externe Szene. Am Gerät: Spiel läuft, AirPlay verbunden, App in den Hintergrund, zurück: Bild am richtigen Ort für den aktuellen Vollbildmodus, kein Bildschirm schwarz. Dasselbe mit Vollbildmodus aus. Wenn iOS AirPlay im Hintergrund trennt, gilt nach der Rückkehr der getrennte Zustand aus T-001 und T-002.

### T-005: Szenen-Anmeldung ab iOS 27 folgt dem Vollbildmodus

- [✅] (2026-12-30) Beschreibung: Ab iOS 27 bleibt `registerAirPlayScene` beim Spielstart. `registration.isEnabled` ist `true` genau dann, wenn `PurchaseManager.isMember && Settings.defalut.airPlay`, sonst `false`. Denselben Wert setzen: in `registerAirPlayScene`, im `Settings.airPlay`-Zweig aus T-003 und im bestehenden `MembershipChange`-Beobachter in `PlayViewController`. Registrierung nicht doppelt anlegen (`airPlaySceneRegistration == nil` bleibt die Sperre gegen doppeltes Registrieren). Ausschalten von `isEnabled` ersetzt nicht das Abmelden beim Schließen des Spiels. Auf iOS vor 27 entfällt diese Aufgabe; dort verbindet das System die externe Szene weiter über `Info.plist`. Ziel: Ohne Vollbildmodus soll das System spiegeln können, statt die externe Szene zu zeigen. `Info.plist` und `AppDelegate` bleiben unverändert. Zeigt die Geräteprüfung danach, dass die Spiegelung ohne Vollbildmodus trotzdem scheitert, ist das ein Nebenbefund in `bugs.md`, kein Umbau in dieser Aufgabe. Submodule unverändert.
- Abhängigkeiten: T-003
- Abnahmekriterium: In `registerAirPlayScene` bzw. der Stelle, die `isEnabled` setzt, ist `isEnabled` an Mitgliedschaft und `Settings.defalut.airPlay` gebunden, nicht fest `true`. Spielstart mit Vollbildmodus aus: `isEnabled` ist `false`. Umschalten auf an: `isEnabled` wird `true`. Umschalten auf aus: `isEnabled` wird `false`. Änderung der Mitgliedschaft bei laufendem Spiel setzt denselben Wert. Abmelden beim Schließen des Spiels bleibt. Am Gerät auf iOS 27, soweit vorhanden: Vollbildmodus aus, AirPlay verbinden, Spiel starten: Fernseher spiegelt das iPad wie in 1.1. Vollbildmodus an: Fernseher zeigt das Spielbild.

### T-006: Ist-Stand, Architektur, Anleitung und Geräteprüfung

- [✅] (2026-12-30) Beschreibung: `documentation.md` so anpassen, dass der Abschnitt „AirPlay-Vollbildmodus“ das aktuelle Verhalten nach 1.2 beschreibt: Verbinden und Trennen vor dem Spiel, im Spiel und bei offenem Spielmenü; Umschalten des Schalters; Rückkehr aus dem Hintergrund. Neueinrichtung, keine Upgrade-Sätze, keine Code-Namen. Den Satz zur Voreinstellung aus 1.1 behalten. `.ai/features.md` bleibt unverändert: Der Ist-Stand beschreibt die beiden AirPlay-Modi bereits; 1.2 macht den bestehenden Wechsel zuverlässig, ohne eine Aussage in `features.md` falsch zu machen und ohne eine neue Anwenderfunktion. Keine Chronik. `.ai/architecture.md` → AirPlay: die Tabellenzeile zu `updateAirPlay`, `registerAirPlayScene`, `updateDualScreenViews` auf den neuen Stand bringen (warten bis der Delegate bereit ist, Zurückholen ohne Controller, Anmeldung folgt dem Vollbildmodus, Beobachten des Schalters, Abgleich nach dem Hintergrund). Die 1.1-Aussage zum AirPlay-Layout bleibt. Entscheidungen E-6 und E-7 nicht ändern. In `.ai/manual-tasks/device-checks.md` einen Abschnitt „1.2 Bild wechselt zuverlässig“ anlegen, Schritte unten. `.ai/roadmap.md` in dieser Aufgabe nicht ändern: die Zeile unter „Fällige manuelle Prüfungen“ und die Prozesszellen setzt der Orchestrator bzw. der jeweilige Lauf. Schema `ManicEmuDebug`.
- Abhängigkeiten: T-001, T-002, T-003, T-004, T-005
- Abnahmekriterium: `documentation.md` beschreibt Verbinden, Trennen, Umschalten und Hintergrund so, wie der Code es nach T-001 bis T-005 tut, und nennt weiter Spiegelung ohne Vollbildmodus und Übertragung mit Vollbildmodus. `architecture.md` → AirPlay entspricht dem neuen Anschluss. `device-checks.md` enthält die Schritte 1.2. `.ai/features.md` ist unverändert. `.ai/roadmap.md` ist in dieser Aufgabe unverändert. Kein Satz in der Anleitung verlangt E-7 oder ein Bild gleichzeitig auf iPad und Fernseher.

Geräteprüfung 1.2, in `device-checks.md` zu übernehmen. Jeder Schritt: Bild am richtigen Ort, kein Bildschirm schwarz. iPad. Systeme: ein DS-Spiel, ein 3DS-Spiel (Azahar; Citra wenn auf dem Gerät startbar), ein System mit einem Bildschirm (z. B. GBA oder SNES). Vollbildmodus in der Voreinstellung an; für Spiegelung den Schalter vorher ausschalten. Schema `ManicEmuDebug`.

1. Vollbildmodus an. AirPlay in der Spiel-Bibliothek verbinden, dann Spiel starten. Fernseher zeigt das Spielbild.
2. Spiel läuft, Spielmenü zu. AirPlay trennen. iPad zeigt das Spiel wieder.
3. Spiel läuft. AirPlay verbinden. Fernseher zeigt das Spielbild.
4. Spielmenü öffnen, AirPlay verbinden und trennen. Nach jedem Schritt richtiger Ort.
5. Vollbildmodus aus, AirPlay verbinden, Spiel starten. Fernseher spiegelt das iPad, beide DS- bzw. 3DS-Bildschirme sichtbar, 1.1 bleibt.
6. Schalter „AirPlay-Vollbildmodus“ unter Einstellungen → Erweitert setzen, danach Spiel starten, AirPlay verbunden: einmal mit Schalter an, einmal aus. Jeweils richtiger Ort. Das Spiel verdeckt die Einstellungen; Umschalten bei laufendem Spiel ist in `ManicEmuDebug` über die Oberfläche nicht möglich. Den Observer prüft T-003 am Code. Erscheint die Mitgliedschafts-Nachfrage und setzt den Schalter auf an, folgt der Bildort.
7. Spiel läuft, AirPlay verbunden, einmal mit Vollbildmodus an, einmal aus. App in den Hintergrund, zurück. Bild am richtigen Ort.
8. Schritte 1 bis 4 und 6 mit dem System mit einem Bildschirm wiederholen.

## Während des Baus definieren

Keine. Die offenen Laufzeitfragen (Reihenfolge der Szenen-Meldungen, Wirkung der dauerhaften iOS-27-Anmeldung auf die Spiegelung) sind ohne Gerät nicht messbar; der Plan legt das Verhalten trotzdem fest und prüft es in der Geräteanleitung.

## Autonome Entscheidungen zu diesem Plan

Protokoll: [`../autonomous-decisions.md`](../autonomous-decisions.md). Kurz:

- „Menü“ in der Abnahme ist das Spielmenü. Verbinden in der Spiel-Bibliothek ist „vor dem Spiel“.
- Warten auf den Delegate auf jeder iOS-Version, plus Aufruf aus `willConnectTo` / `sceneDidDisconnect`. Auch Trennen wartet eine Runde der Hauptschleife.
- Rückholen ohne Prüfung auf `airPlayViewController`. Wiederholte Aufrufe von `updateAirPlay` sind erlaubt.
- Externe Szene über `notification.object` und `session.role`, dieselbe Prüfung wie in `AppDelegate`.
- Ab iOS 27 `isEnabled` an Mitgliedschaft und Vollbildmodus, Registrierung selbst bleibt am Spiel-Lebenszyklus.
- `PlayViewController` beobachtet `Settings.airPlay` über den bestehenden Settings-Token.
- Nach `didActivate` `updateAirPlay`.
- E-7 und Bugs 4 und 5 gehören nicht zu 1.2.
- Kein Fork, keine neue Datei.
- `features.md` bleibt unverändert. T-006 schreibt `device-checks.md` und ändert `roadmap.md` nicht.
- `plan-run` markiert erledigte Aufgaben mit `- [✅] (JJJJ-MM-TT)`.
