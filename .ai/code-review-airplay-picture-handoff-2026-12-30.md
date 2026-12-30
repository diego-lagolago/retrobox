# Code-Review 1.2 — Bild wechselt zuverlässig

> **Inhalt:** Findings und Abgleich der Roadmap-Aufgabe 1.2 gegen den Umsetzungsstand, einschließlich Plan-Aufgaben T-001 bis T-006, Abnahmekriterien, Übersetzbarkeit, CR-Review-Entscheidungen und ungeprüfter Punkte.

**Baseline:** Commit `d206296a07c31d7be0767dda020d1d27af45932f` (`fix(airplay): restore the picture after connect and disconnect`, Refs: 1.2). Geprüfte Task-Datei: `.ai/feature-tasks/airplay-picture-handoff.md`. Zusätzlich Roadmap-Abnahme `.ai/roadmap.md` Abschnitt 1.2. Working Tree danach: nur `.ai/roadmap.md` uncommittet (Zelle Code-Review `🚧 WIP 2026-12-30`); die Review bezieht sich auf den Code in `d206296a`. Nur Plan-Aufgaben mit `- [✅]` geprüft: T-001 bis T-006.

| ID | Kategorie | Schweregrad | Status | Kurzbeschreibung |
|----|-----------|-------------|--------|------------------|
| – | – | – | – | Keine Findings |

## Abgleich der Plan-Aufgaben

Geprüft am Code in `d206296a`, nicht am Gerät. Pfade relativ zu `ManicEmu/ManicEmu/Sources/`.

| Aufgabe | Ergebnis aus dem Code |
|---|---|
| T-001 Rückholen ohne externen Controller | Erfüllt. Im Rückhol-Zweig von `updateAirPlay` kommt `airPlayViewController` nicht mehr vor. Liegt das Bild nicht auf dem Fernseher (`PurchaseManager.isMember`, `Settings.defalut.airPlay`, `ExternalSceneDelegate.isAirPlaying` nicht alle wahr) und existiert `gameMetalView`, kommt die Ansicht unter `controllerView` in die Spielszene, sofern sie dort noch nicht hängt. Danach laufen `updateLibretroViews()`, `updateCitra3DSViews()`, `updatePCSX2View()`, `updateNDSCursor()`, `updatePSVView()`, `updateJGenesisView()`, `updateJ2MEView()` und `updateRuffleView()`. Liegt das Bild schon in `self.view`, entfällt das Umhängen. Der Vollbild-Zweig verschiebt weiter nur bei vorhandenem Controller und `gameMetalView` und setzt das Bild bei wiederholtem Aufruf erneut ein. Die iOS-Zeile `usesCustomLayout` ist unverändert die 1.1-Bedingung. tvOS-Zweig von `updateDualScreenViews` unverändert. E-7 nicht umgesetzt: im Vollbildmodus bleibt das Spielbild auf dem Fernseher. |
| T-002 Verbinden nach bereitem Delegate | Erfüllt. Connect- und Disconnect-Beobachter werten `notification.object as? UIScene` und `session.role` aus: ab iOS 16 `.windowExternalDisplayNonInteractive`, darunter `.windowExternalDisplay`, dieselbe Verzweigung wie `AppDelegate.configurationForConnecting`. Andere Szenen lösen kein `updateAirPlay` aus. Beide Beobachter rufen `updateAirPlay` per `DispatchQueue.main.async` in der nächsten Runde der Hauptschleife auf. `ExternalSceneDelegate.scene(_:willConnectTo:)` setzt Fenster, Controller, `isAirPlaying = true` und `updateScene()`, danach `PlayViewController.updateAirPlay()`. `sceneDidDisconnect` setzt `isAirPlaying = false` und ruft denselben Einstieg auf. `static func updateAirPlay()` bleibt der öffentliche Einstieg ohne `#if os(tvOS)`. Die Beobachter laufen auf tvOS weiter; die Instanzmethode ist dort leer. |
| T-003 Vollbildmodus umschalten | Erfüllt. `settingsUpdateToken` beobachtet `Settings.threeDSMode` und `Settings.airPlay`. Eine Änderung von `airPlay` ruft `updateAirPlay()` auf und setzt ab iOS 27 `isEnabled`. `deinit` setzt den Token auf `nil`. `ExternalSceneDelegate` beobachtet den Schalter weiter und blendet nur das Fenster. Die Mitgliedschafts-Nachfrage setzt `Settings.defalut.airPlay = true`, ruft `updateAirPlay` auf und setzt ab iOS 27 `isEnabled`. Der Schalter liegt nicht im Spielmenü. |
| T-004 Hintergrund | Erfüllt. Der `didActivate`-Beobachter setzt die Emulation wie bisher fort und ruft `updateAirPlay()` nur auf, wenn `notification.object` die Spielszene (`hostingWindowScene`) oder eine externe Session-Rolle ist. `willDeactivateNotification` pausiert weiter nur. |
| T-005 Szenen-Anmeldung iOS 27 | Erfüllt. `registerAirPlayScene` bleibt am Spielstart, die Sperre `airPlaySceneRegistration == nil` bleibt. `registration.isEnabled` ist `PurchaseManager.isMember && Settings.defalut.airPlay`, nicht fest `true`. Denselben Wert setzen `updateAirPlaySceneRegistrationEnabled()` im `airPlay`-Zweig und im `MembershipChange`-Beobachter. Abmelden beim Schließen des Spiels bleibt. `Info.plist` und `AppDelegate` unverändert. |
| T-006 Doku und Geräteprüfung | Erfüllt für Anleitung, Architektur, Geräteprüfung und Ist-Stand. `documentation.md` beschreibt Spiegelung, Vollbild, Verbinden und Trennen vor dem Spiel, im Spiel und im Spielmenü, den Schalter vor dem Start und die Rückkehr aus dem Hintergrund. Der Satz zur Voreinstellung aus 1.1 steht weiter. Kein Satz verlangt E-7 oder ein Bild gleichzeitig auf iPad und Fernseher. `.ai/architecture.md` → AirPlay beschreibt den neuen Anschluss; die 1.1-Aussage zum AirPlay-Layout bleibt; E-6 und E-7 unverändert. `.ai/manual-tasks/device-checks.md` enthält die Schritte 1.2. `.ai/features.md` unverändert gegenüber der Baseline. Der Umsetzungs-Commit hat `.ai/roadmap.md` um die Prüfzeile 1.2 und das Umsetzungsdatum ergänzt, obwohl T-006 das dem Orchestrator zuweist. Das ist Prozess-Tracking nach `task-tracking.md`, kein Produktfehler; kein Finding. |

## Abgleich der Roadmap-Abnahme 1.2

| Kriterium | Ergebnis aus dem Code |
|---|---|
| AirPlay vor dem Spiel, im Spiel und im Menü verbinden und trennen: Bild am richtigen Ort, kein Bildschirm schwarz. | Im Code angelegt. Vor dem Spiel existiert `PlayViewController` noch nicht; nach dem Laden rufen die Kern-Pfade `updateAirPlay` auf. Im Spiel und bei offenem Menü setzen Delegate, verzögerte Szenen-Meldung und T-001 denselben Endzustand. Ob jedes Mal der richtige Ort erscheint, bestätigt die Geräteprüfung. |
| Dasselbe beim Umschalten des Vollbildmodus und nach einem Wechsel in den Hintergrund. | Im Code angelegt. Der Settings-Observer und `didActivate` rufen `updateAirPlay` auf. In `ManicEmuDebug` verdeckt das Spiel die Einstellungen; Live-Umschalten über die Oberfläche ist dort nicht möglich, der Observer ist am Code geprüft. Geräteprüfung 1.2 Schritte 6 und 7. |
| Geprüft mit DS, 3DS und einem System mit einem Bildschirm. | Am Code derselbe Bildwechsel für Libretro, Citra, JGenesis, J2ME, Ruffle, PCSX2 und Vita. Die Systemwahl selbst gehört zur Geräteprüfung. |
| `documentation.md` entspricht dem neuen Verhalten. | Erfüllt. Die Anleitung beschreibt den aktuellen Stand als Neueinrichtung, ohne Code-Namen und ohne Upgrade-Sätze. Vollbildmodus an: Spielbild auf dem Fernseher, auf dem Gerät die Skin-Fläche ohne dieses Bild. Vollbildmodus aus: Spiegelung. Hintergrund: Bild bleibt am Ort für den aktuellen Schalter, Trennen im Hintergrund fällt unter den Satz zum Trennen. |
| 1.1-Bedingung nicht zurückgedreht. | Erfüllt. `usesCustomLayout` auf iOS bleibt `PurchaseManager.isMember && Settings.defalut.airPlay && ExternalSceneDelegate.isAirPlaying`. |

Soll der Aufgabe: zuverlässiger Bildwechsel ohne schwarzen Bildschirm. Die gemeldeten Lücken (Rückholen nur bei lebendem Controller, Reaktion vor bereitem Delegate, fehlendes Beobachten von `Settings.airPlay`, fehlendes `updateAirPlay` nach dem Hintergrund, feste iOS-27-Anmeldung) sind im Code geschlossen. Die Gerätewirkung bleibt ungeprüft.

## Prüfbereiche

1. **Sicherheit:** Keine neuen Eingaben, keine Secrets, keine Rechteänderung, keine neue Abhängigkeit.
2. **Runtime-Risiken:** Verzögerte Beobachter nutzen `[weak self]`. `deinit` entfernt Token und Observer. Wiederholte Aufrufe von `updateAirPlay` hängen ein bereits in `self.view` liegendes Bild nicht ab. `sceneDidDisconnect` holt das Bild unabhängig vom schwachen Controller zurück. Bug 6 (Mitgliedschaft endet während des Spiels) bleibt Nebenbefund in `bugs.md`; die Abnahme von 1.2 verlangt diesen Fall nicht.
3. **Toter Code:** Nichts Neues. Der `#available`-Zweig unter iOS 16 bleibt wegen Deployment-Target 15.0 erreichbar. Die tvOS-Stubs bleiben erreichbar.
4. **Duplizierung:** Die drei Flags stehen weiter parallel in `updateAirPlay`, `ExternalSceneDelegate.updateScene` und `updateDualScreenViews`. `isEnabled` wiederholt dieselbe Mitgliedschafts- und Schalterbedingung. Für Anschlüsse in Originaldateien ist das der kleine Weg; kein Finding.
5. **Bad Practices:** Anschlüsse in `PlayViewController.swift` und `ExternalSceneDelegate.swift`, keine neue Datei, kein Aufräumen, englische Kommentare im neuen Code, Stil des Originals.
6. **Lesbarkeit:** `isExternalDisplayScene` und `updateAirPlaySceneRegistrationEnabled` benennen den Zweck. Die Kommentare beschreiben Delegate-Bereitschaft, Rückholen ohne Controller und den Bildort nach dem Hintergrund.
7. **Fehlerbehandlung:** Unverändert. Bugs 4 und 5 (Cursor, Erfolgsmeldungen) stehen in `bugs.md` und gehören nicht zu 1.2.
8. **Performance:** Rückholen und `didActivate` ziehen Layout nach, auch wenn das Bild schon auf dem Gerät liegt. Die Layout-Helfer setzen Constraints nur bei `gameMetalView.superview == view` und starten einen Kern nur, wenn die Ansicht fehlt oder der Start noch aussteht. Kein Finding.
9. **Testabdeckung:** Tests sind im Projekt ausgesetzt, kein Test-Target. Kein Finding.
10. **Aufgaben-Abgleich:** T-001 bis T-006 sind im Code bzw. in der Doku umgesetzt. E-7 nicht mitgezogen. 1.1-Bedingung unverändert. Kein Scope Creep in Submodule oder neue Dateien.

## Übersetzbarkeit

Die App wurde nicht gebaut. Statische Prüfung gegen das iOS-27- und tvOS-27-SDK:

- Geändert sind `PlayViewController.swift` (iOS- und tvOS-Targets) und `ExternalSceneDelegate.swift` (nur iOS, in `Config-TV.xcconfig` unter `TV_EXCLUDED_BASE`). Keine neue Datei, `project.pbxproj` unverändert.
- `updateAirPlay`, `registerAirPlayScene`, `unregisterAirPlayScene` und der Rumpf von `updateAirPlaySceneRegistrationEnabled` stehen in `#if !os(tvOS)`. `airPlayViewController` kommt auf tvOS nicht vor; der Stub in `PlayViewController+tvOS.swift` bleibt `isAirPlaying` und `externalWindow`.
- `registerSceneAccessory` und `UISceneAccessoryRegistration` sind im SDK `API_UNAVAILABLE(tvos)`. Die Aufrufe und der Cast liegen hinter `#if !os(tvOS)`. Die Funktionen selbst sind mit `@available(iOS 27.0, tvOS 27.0, *)` deklariert, damit der tvOS-Build die leeren Rümpfe sieht.
- `isExternalDisplayScene` und die Beobachter kompilieren auf tvOS. `.windowExternalDisplayNonInteractive` steht im tvOS-27-SDK, Verfügbarkeit ab 16.0, abgesichert mit `#available(iOS 16.0, tvOS 16.0, *)`. Deployment-Target iOS und tvOS 15.0.
- `static func updateAirPlay()` bleibt ohne tvOS-Guard, wie im Plan. Auf tvOS ruft sie die leere Instanzmethode auf. `ExternalSceneDelegate.swift` wird für Apple TV nicht übersetzt; der Aufruf von dort braucht kein zusätzliches `#if`.
- `PurchaseManager.isMember` ist unter `DEBUG` ein `static var`. `ManicEmuDebug` setzt `SWIFT_ACTIVE_COMPILATION_CONDITIONS = DEBUG`.
- `Settings.defalut.airPlay` ist `@Persisted var airPlay: Bool`. Realm liefert `property.name == "airPlay"`, analog zum bestehenden `threeDSMode`.
- Übersetzungsrisiko der Änderung: gering. Offenes Risiko unabhängig vom Compiler: Laufzeit von `UISceneAccessoryRegistration.isEnabled` und die Reihenfolge von Szenen-Meldung und Delegate.

## Entscheidungen dieses Reviews

Maßstab: `project-autonomy.md`, Plan 1.2, Roadmap-Abnahme 1.2.

- **Keine Findings.** Die Plan-Abnahme ist am Code erfüllt. Verworfen: Findings zu Stil, Duplizierung der drei Flags oder fehlenden Tests.
- **Bug 6 nicht als Finding.** Der Benutzer hat Bug 6 als Nebenbefund eingeordnet; die Abnahme von 1.2 verlangt den Fall „Mitgliedschaft endet“ nicht. Verworfen: CR-ID für den bestehenden `MembershipChange`-Zweig, der `updateAirPlay` nur bei `isMember` aufruft.
- **E-7 nicht als Finding.** Im Vollbildmodus bleibt das Spielbild auf dem Fernseher, die Anleitung beschreibt das. E-7 gehört zu 2.3.
- **Bugs 4 und 5 nicht erneut als Finding.** Unverändert, außerhalb von 1.2.
- **T-006 und `roadmap.md`.** Der Umsetzungs-Commit hat die Roadmap ergänzt. Das weicht vom Plan-Satz ab, folgt aber `task-tracking.md` und ändert kein Produktverhalten. Kein Finding.
- **Gerätewirkung nicht als Finding.** Schwarzer Bildschirm, Spiegelung bei `isEnabled == false` und Hintergrund-Trennung sind ohne Gerät nicht belegt. Sie stehen unter Ungeprüft und in `device-checks.md`.

## Prioritäten

Keine offenen Findings.

## Ungeprüft

- Kein Build, keine Typprüfung durch den Compiler, kein Lauf auf Simulator oder Gerät.
- Ob Verbinden, Trennen, Hintergrund und Schalterwechsel am iPad jedes Mal den richtigen Ort treffen und kein Bildschirm schwarz bleibt. Geräteprüfung 1.2.
- Ob ohne Vollbildmodus ab iOS 27 bei `isEnabled == false` der Fernseher wirklich spiegelt. Plan T-005: Scheitern wäre Nebenbefund in `bugs.md`.
- Genaue Reihenfolge von `UIScene.willConnectNotification` / `didDisconnectNotification` und den Delegate-Methoden. Der Code wartet eine Hauptschleifen-Runde und ruft zusätzlich aus dem Delegate auf.
- Ob iOS AirPlay im Hintergrund trennt. Nach T-004 gilt dann der getrennte Zustand.
- Citra auf dem Simulator ist nicht verfügbar (`SIMULATOR`); 3DS nur am Gerät.
- Release ohne `DEBUG`/`SIDE_LOAD`: Mitgliedschafts-Nachfrage und Bug 6.
- iPhone nur optional; die Abnahme nennt das iPad in der Geräteanleitung.
- Ob `hostingWindowScene` beim `didActivate` der Spielszene schon gesetzt ist. Bei laufendem, präsentiertem Spiel ist `view.window` zu erwarten.

## CR-Review 2026-12-30

Maßstab: Entscheidungen in `roadmap.md` und `architecture.md`, keine Daten verlieren, leicht rückgängig, wenig Änderung am Original, einfachste Lösung. Es gibt keine CR-ID. Die Tabelle bleibt bei der Zeile „Keine Findings“.

Dieses CR-Review prüft das Review-Dokument als Eingabe für `plan-run` (Spalte CR-Umsetzung). Es ist kein neues Code-Review. Gezielter Abgleich gegen Plan-Abnahme T-001 bis T-006, Roadmap-Abnahme 1.2 und den Übersetzbarkeitsabschnitt: keine übersehene Abnahmelücke und kein übersehenes Übersetzungsrisiko, das eine CR-ID rechtfertigen würde. App-Code seit der Baseline unverändert (`d206296a`). Kein Build, keine Typprüfung durch den Compiler.

Kaltstarttauglichkeit vorher: etwa 60 %. „Keine Findings“ stand fest, die CR-Umsetzung konnte aber die Dummy-Zeile, den Abschnitt Ungeprüft oder die Geräteprüfung als offene Arbeit lesen. `plan-run` sucht Checkboxen und Task-IDs; beides fehlte, ohne zu sagen, dass nichts umzusetzen ist. Nachher: 100 %. Die CR-Umsetzung ist ohne Rückfrage startbar: nichts umsetzen, Status bleibt, Geräteprüfung außerhalb.

### Entscheidungen

- **Keine CR-ID nachziehen.** Stichprobe am Code in `d206296a`: Rückholen ohne `airPlayViewController`, Szenenfilter über `session.role`, verzögerte Beobachter, Delegate-Aufrufe, Beobachten von `Settings.airPlay`, `didActivate`, `isEnabled` an Mitgliedschaft und Vollbildmodus, 1.1-Bedingung unverändert. Anleitung, Architektur und `device-checks.md` entsprechen T-006. Übersetzbarkeit: geänderte Dateien in den genannten Targets, tvOS-Guards, Deployment-Target 15.0. `PurchaseManager.isMember` ist unter `SIDE_LOAD || DEBUG` und sonst als lesbares `Bool` vorhanden; `ManicEmuDebug` setzt `DEBUG`. Das ist keine Übersetzungslücke. Verworfen: CR-001 für Stil, Duplizierung der drei Flags, fehlende Tests oder die verkürzte DEBUG-Formulierung.
- **Bug 6, E-7, Bugs 4 und 5 bleiben außerhalb.** Bug 6 (Mitgliedschaft endet) steht schon in `bugs.md`; die Abnahme von 1.2 verlangt diesen Fall nicht. E-7 gehört zu 2.3. Bugs 4 und 5 ändern Cursor bzw. Meldungen. Verworfen: daraus Findings oder CR-IDs machen.
- **Gerätewirkung bleibt Ungeprüft.** Schwarzer Bildschirm, Spiegelung bei `isEnabled == false`, Reihenfolge der Szenen-Meldungen, Hintergrund-Trennung und `hostingWindowScene` sind ohne Gerät nicht belegt. Sie stehen unter Ungeprüft und in `device-checks.md`. Verworfen: Geräteprüfung als Finding oder als Aufgabe der CR-Umsetzung.
- **Dokumentation.** Die Anleitung beschreibt beide Schalterlagen, den Ort des Schalters vor dem Start, Verbinden und Trennen in den drei Lagen und die Rückkehr aus dem Hintergrund. Das erfüllt die Roadmap-Zeile `documentation.md` und T-006 als Neueinrichtung. Verworfen: einen eigenen Satz nur zum Umschalten nachziehen.
- **Dummy-Zeile.** Die Tabellenzeile mit ID `–` und Text „Keine Findings“ bleibt. Sie ist kein Finding. Die CR-Umsetzung setzt keinen Status `offen` oder `behoben`. Verworfen: die Zeile löschen; eine leere CR-001 anlegen; Checkboxen wie in `plan-run`.
- **Aufgabenkennung.** Keine `T-`-IDs und keine CR-IDs. Verworfen: T-001 für die leere CR-Umsetzung vergeben.
- **Erledigt-Marker.** Die Spalte Status bleibt unverändert. Verworfen: die Dummy-Zeile auf `behoben` setzen; den Status nur im Chat führen.
- **Umfang der CR-Umsetzung.** Nichts umsetzen. App-Code, `documentation.md`, `.ai/features.md`, `architecture.md`, `device-checks.md` und `roadmap.md` bleiben in diesem Schritt unverändert. Verworfen: Ungeprüft-Punkte abarbeiten; die Roadmap-Zelle in der CR-Umsetzung setzen (das macht der Orchestrator).

### Hinweise für die CR-Umsetzung

- Es gibt kein Finding und keine CR-ID. Nichts am Produkt, an der Anleitung oder an der Architektur ändern.
- Die Tracking-Tabelle unverändert lassen: Zeile `–` / „Keine Findings“, Status `–`.
- Keine Checkbox, keinen Status `behoben` und keine neue ID setzen.
- Abschnitt Ungeprüft und die Geräteprüfung 1.2 nicht als umzusetzende Aufgaben behandeln. Die Prüfung bleibt fällig unter `.ai/manual-tasks/device-checks.md`.
- `.ai/roadmap.md` in der CR-Umsetzung nicht ändern.
- Danach endet die CR-Umsetzung. Review-Check folgt als nächster Prozessschritt.

### Verbliebene offene Punkte

_Keine._ Die Geräteprüfung 1.2 bleibt fällig und gehört nicht zur CR-Umsetzung.

## Review-Check 2026-12-30

Geprüfter Stand: Commit `b2f7e3df56e2b9e5c7f694209a0f135721307d3e` (`docs(airplay): record empty 1.2 review implementation`, Refs: 1.2), Working Tree danach nur `.ai/roadmap.md` uncommittet (Zelle Review-Check `🚧 WIP 2026-12-30`). Vergleich gegen Baseline `d206296a07c31d7be0767dda020d1d27af45932f`. Commits dazwischen: `2bd83f37` (Review-Dokument), `6d86f54f` (CR-Review), `b2f7e3df` (CR-Umsetzung, nur Roadmap-Zelle). App-Code seit der Baseline unverändert.

| Finding | Status vorher | Status nachher |
|---|---|---|
| – | – | – |

Zusammenfassung: 0 neu `behoben`, 0 `drift`, 0 Regressionen. Es gibt keine CR-ID. Die Dummy-Zeile blieb `–`. Der CR-Review-Stand „nichts umsetzen“ gilt weiter.

Stichprobe am Code in `b2f7e3df`: Rückhol-Zweig von `updateAirPlay` ohne `airPlayViewController`; Vollbild-Zweig weiter nur bei vorhandenem Controller; `usesCustomLayout` bleibt die 1.1-Bedingung; externe Szenen über `session.role`; `Settings.airPlay` beobachtet; `isEnabled` an Mitgliedschaft und Vollbildmodus. `documentation.md` beschreibt Verbinden, Trennen und Hintergrund.

Nicht abgedeckte Änderungen an ursprünglich betroffenen Dateien: keine. `PlayViewController.swift`, `ExternalSceneDelegate.swift`, `documentation.md`, `.ai/architecture.md`, `.ai/features.md`, `.ai/manual-tasks/device-checks.md`, `.ai/bugs.md` und `.ai/feature-tasks/airplay-picture-handoff.md` sind seit der Baseline unverändert.

Prozessänderungen der Kette, keinem Finding zuzuordnen und ohne Produktwirkung: Review-Dokument inklusive CR-Review, Roadmap-Zellen, Protokoll in `.ai/autonomous-decisions.md`.

Empfehlung erneutes Code-Review: nein. Kein Finding, kein neuer Produktcode, keine Drift.

Ungeprüft wie beim Review: kein Build, keine Typprüfung, kein Lauf auf Simulator oder Gerät; Verbinden, Trennen, Hintergrund und Schalterwechsel, Spiegelung bei `isEnabled == false`, Citra/`SIMULATOR`, Release ohne `DEBUG`/`SIDE_LOAD`, iPhone nur optional. Die Geräteprüfung 1.2 bleibt fällig.
