# Code-Review 2.3 — Prototyp: Spielbild auf beiden Geräten

> **Inhalt:** Findings und Abgleich der Roadmap-Aufgabe 2.3 gegen den Umsetzungsstand, einschließlich Plan-Aufgaben T-001 bis T-006 und T-008, Abnahmekriterien, Übersetzbarkeit, Review-Entscheidungen, CR-Review-Bindungen 2026-12-31, Review-Check 2026-12-31 und ungeprüfter Punkte.

**Baseline:** Commit `ceb05a8e648c9b6a931a60d2e9696019bc5379f5` (`feat(airplay): keep the game picture on the iPad in fullscreen`, Refs: 2.3). Geprüfte Task-Datei: `.ai/feature-tasks/airplay-simultaneous-picture.md`. Zusätzlich Roadmap-Abnahme `.ai/roadmap.md` Abschnitt 2.3. Working Tree danach: `.ai/roadmap.md` uncommittet (Zelle Code-Review `🚧 WIP 2026-12-30`) sowie lokale Signierungs- und andere fremde Änderungen; der 2.3-Produktcode in den geprüften Dateien entspricht `ceb05a8e`. Nur Plan-Aufgaben mit `- [✅]` geprüft: T-001 bis T-006 und T-008. T-007 bleibt `- [ ]` mit `? wartet` und ist kein Finding.

| ID | Kategorie | Schweregrad | Status | Kurzbeschreibung |
|----|-----------|-------------|--------|------------------|
| CR-001 | Runtime-Risiken | mittel | behoben | Citra-Zweit-Layer gilt bei Größe 0 als gestartet, ohne Layer und ohne Fensterkopie |
| CR-002 | Runtime-Risiken | mittel | behoben | `asImage()` läuft auf der Zeichenfläche, die Größenprüfung gilt nur für `sourceView` |
| CR-003 | Runtime-Risiken | niedrig | behoben | Wiederholtes `updateAirPlay` legt dieselben SnapKit-Kanten erneut an |

## Abgleich der Plan-Aufgaben

Geprüft am Code in `ceb05a8e`, nicht am Gerät. Pfade relativ zu `ManicEmu/ManicEmu/Sources/`.

| Aufgabe | Ergebnis aus dem Code |
|---|---|
| T-001 Code-Befund erneut lesen | Erfüllt als Leseaufgabe. `ui_cocoatouch.m` `snapshot:` pausiert, liest den Viewport und setzt fort. `metal_renderer.m` setzt `framebufferOnly = NO` nur unter `OSX`; `setCaptureEnabled:` ändert `framebufferOnly` nicht (`#if 0`). iOS-`CocoaView` setzt `metal_layer.framebufferOnly = YES`. `UIView.asImage()` nutzt `drawHierarchy(in:afterScreenUpdates: false)`. Citra-Header enthält `allocateMetalLayer:withSize:isSecondary:` und `deallocateMetalLayers`. Plan-Befund und Code widersprechen sich nicht: `snapshot` ist kein Live-Weg, der Zweit-Layer ist nicht als gemessenes Zeichnen beschrieben. |
| T-002 Eigene Dateien | Erfüllt. `AirPlayPictureCopy.swift`, `AirPlayPictureDisplay.swift` und `AirPlayCopyMetrics.swift` liegen unter `Business/AirPlay/`, Kopfzeile SPDX, Kommentare Englisch. Dateieinträge, Gruppe `AirPlay` (nicht `ViewController`) und Sources der fünf iOS-Targets `ManicEmuDebug`, `ManicEmuRelease`, `ManicEmuSideload`, `ManicEmuSideloadWithWatch`, `ManicEmuSimulator`. Dieselben Namen in `TV_EXCLUDED_BASE`. Apple-TV-Targets enthalten die drei Dateien nicht. `AirPlayViewController.swift` bleibt in denselben fünf iOS-Targets. Submodule unverändert. |
| T-003 Spielbild auf dem iPad lassen | Erfüllt am Code, mit Finding CR-002 zur Kopierschleife. Unter der Vollbild-Bedingung ruft `updateAirPlay` `addLibretroView` nicht auf. `addLibretroView` hat keinen Aufrufer mehr. Liegt `gameMetalView` nicht in `self.view`, holt der Vollbild-Zweig sie zurück und ruft Layout plus Kopie. Es gibt keinen vorübergehenden Umzug auf den Fernseher. `usesCustomLayout` auf iOS ist wahr nur, wenn Vollbild gilt und `gameMetalView.superview != view`. Ohne Vollbildmodus bleibt die 1.1-Spiegelung: `usesCustomLayout` falsch, Skin-Anordnung. `updateNDSCursor` setzt den melonDS-Cursor nur bei verbundenem Controller, solange das Bild in der Spielszene liegt. `viewDidDisappear` stoppt die Sitzung und entfernt `gameMetalView` nicht. Anschlüsse stehen hinter `#if !os(tvOS)`. Wiederholte `updateAirPlay`-Aufrufe aus 1.2 lassen die View in der Spielszene. tvOS unverändert. Gerätewirkung `? wartet`. |
| T-004 Libretro-Kopie ohne Fork | Erfüllt am Code, mit Findings CR-002 und CR-003. Die Kopierschleife ruft `LibretroCore.snapshot` nicht auf. `Dependencies/Libretro` unverändert. Erstweg ist Kandidat 1 (`asImage()` der ersten `MTKView` bzw. von `gameMetalView`). Kandidat 2 und 3 liegen im selben Code. `cycleDebugPath` ändert den Weg nur unter `#if DEBUG`. Release und SideloadRelease bleiben bei Kandidat 1. Takt ist `CADisplayLink` auf dem Hauptthread. `gameMetalView` wird nicht umgehängt. Sichtbarkeit je Kandidat `? wartet`. |
| T-005 Citra Zweit-Layer, sonst Fensterkopie | Code enthält den Versuch `isSecondary: true` und die Fensterkopie. Finding CR-001: Größe 0 gilt als Erfolg des Zweit-Layers, die Fensterkopie startet dann nicht. `gameMetalView` bleibt die primäre Citra-View. `updateViews` ruft weiter `orientationChange` mit der iPad-View und zusätzlich `refreshSecondaryAirPlayOrientation`. `deallocateMetalLayers` bleibt in `destory()`. `Cores/Citra.framework` unverändert. Citra-Aufrufe stehen hinter `#if !SIMULATOR && !os(tvOS)`. Azahar bleibt der Libretro-Weg. Gerätewirkung `? wartet`. |
| T-006 DEBUG-Messhilfe | Erfüllt am Code. Einblendung, Zähler, `Log.debug` und Tippen stehen in `#if DEBUG`. `ManicEmuDebug` setzt `DEBUG`. `ManicEmuSideload` startet `SideloadRelease` ohne `DEBUG`. Release ohne `DEBUG`. Keine Realm-Speicherung, Protokoll nur Zahlen. Overlay nur während der Sitzung. Messwerte `? wartet`. |
| T-008 Weg festhalten, Doku | Erfüllt für Architektur, Ist-Stand, Anleitung, Geräteprüfung und den Abschnitt „Nach dem Prototyp“. `architecture.md` → AirPlay nennt Bildort iPad und vorläufigen Fernseherweg getrennt. `E-9` ist vorläufig, `E-8` bleibt RetroBox. `features.md` und `documentation.md` beschreiben das iPad-Verhalten als Code-Stand und die Fernseherwirkung als unbestätigt. `device-checks.md` enthält 2.3; die Sätze 1.1 und 1.2 widersprechen T-003 nicht mehr. `.ai/roadmap.md` hat der Umsetzungs-Commit nur um die Prozesszelle ergänzt; dieses Review ändert sie nicht. Messwerte bleiben `? wartet`. |

## Abgleich der Roadmap-Abnahme 2.3

| Kriterium | Ergebnis aus dem Code |
|---|---|
| Ein DS-Spiel läuft gleichzeitig auf iPad und Fernseher, der Touchscreen ist auf dem iPad per Stift bedienbar. | iPad-Seite im Code angelegt: Bild bleibt in der Spielszene, Skin-Anordnung, Cursor nicht allein wegen AirPlay. Gleichzeitiges Fernseherbild `? wartet` auf T-007. Kein Finding nur wegen der fehlenden Messung. |
| Tempo mit und ohne Kopie ist gemessen, der Weg für Libretro und Citra steht in `architecture.md` → Entscheidungen. | DEBUG-Messhilfe ist gebaut. Tempo `? wartet`. `E-9` hält den vorläufigen Weg. |
| Die Umsetzung ist als 2.4 und folgende mit Größe eingetragen, 2.2 und 2.1 sind an das Ergebnis angepasst. | T-008 lässt 2.2 und 2.1 in der Roadmap unverändert und beschreibt die Folge im Plan unter „Nach dem Prototyp“, Messwerte `? wartet`. 2.4 ist nicht eingetragen, weil T-007 fehlt. Kein Finding dieses Reviews; die Roadmap bleibt dem Orchestrator. |

E-7 gilt im Code: kein Umhängen von `gameMetalView` im Vollbildmodus. 1.1-Spiegelung und 1.2-Rückholen sind im Code weiter angelegt. `documentation.md` behauptet keine gemessene Fernseherwirkung.

## Findings

### CR-001

- **Fundstelle:** `Business/AirPlay/AirPlayPictureDisplay.swift`, `startCitraSecondaryLayer(on:)` Zeilen 127–154, Aufruf in `applyCurrentPath()` Zeilen 108–118
- **Kategorie:** Runtime-Risiken
- **Schweregrad:** mittel
- **Bezug (Task-ID):** T-005
- **Beschreibung:** Ist die Größe der Fernseher-`MTKView` und von `ExternalSceneDelegate.externalWindow` noch unter 1, gibt `startCitraSecondaryLayer` `true` zurück. `allocateSecondaryAirPlayLayer` läuft dann nicht. Der Kommentar spricht von einem späteren Retry, der Code plant keinen. `applyCurrentPath` wertet `true` als Erfolg, stoppt die Kopierschleife und startet die Fensterkopie nicht. Der Plan verlangt: scheitert das Anlegen schon im Code, gilt die Fensterkopie. Ein späteres `updateAirPlay` kann `applyCurrentPath` erneut treffen, ein Layout ohne weiteren Aufruf nicht. In Release bleibt der Citra-Erstweg dann ohne Zweit-Layer und ohne Kopie.
- **Empfehlung:** Bei Größe unter 1 entweder `false` zurückgeben, damit die Fensterkopie startet, oder die View behalten und nach dem nächsten Layout `allocateSecondaryAirPlayLayer` wirklich erneut versuchen, ohne `true` als fertigen Zweit-Layer zu werten.
- **Abnahmekriterium:** Bei Größe unter 1 liefert `startCitraSecondaryLayer` nicht `true` ohne Allokation und ohne Fensterkopie. Entweder startet die Fensterkopie, oder ein Layout-Retry ruft `allocateSecondaryAirPlayLayer` auf, sobald Breite und Höhe mindestens 1 sind. `applyCurrentPath` stoppt die Kopie nur, wenn der Zweit-Layer wirklich angelegt ist.
- **CR-Review-Bindung (2026-12-31):** Nur `ManicEmu/ManicEmu/Sources/Business/AirPlay/AirPlayPictureDisplay.swift`, Methode `startCitraSecondaryLayer(on:)`. Nach den bestehenden Aufrufen `layoutIfNeeded` und dem Fallback auf `ExternalSceneDelegate.externalWindow`: wenn `size.width < 1` oder `size.height < 1`, `return false` statt `return true`. Den Kommentar „Size can still be zero on the first layout pass. Keep the secondary view and retry later.“ ersetzen durch einen englischen Kommentar, dass Größe unter 1 als gescheitertes Anlegen gilt. Keinen Layout-Retry, keinen Beobachter, kein `DispatchQueue.main.async`. `applyCurrentPath` bleibt unverändert: `false` führt über den bestehenden Zweig zur Fensterkopie und setzt bei Citra `citraPath = .windowCopy`. `copy.stop()` in `applyCurrentPath` bleibt nur hinter erfolgreichem `startCitraSecondaryLayer` (`true` nach Allokation). `ThreeDS.swift`, `PlayViewController.swift` und `AirPlayViewController.swift` für dieses Finding nicht ändern. Simulator-Zweig bleibt `return false`.
- **Abnahme der CR-Umsetzung:** Bei Größe unter 1 nach dem Fenster-Fallback liefert `startCitraSecondaryLayer` `false`. Es gibt keinen Zweig, der `true` ohne `allocateSecondaryAirPlayLayer` zurückgibt. `applyCurrentPath` startet dann `startWindowCopy`. Die Kopierschleife stoppt nur, wenn `startCitraSecondaryLayer` nach erfolgreicher Allokation `true` liefert.
- **Review-Check (2026-12-31):** Fundstelle unverändert zuordenbar (`startCitraSecondaryLayer(on:)`). CR-Review-Bindung erfüllt: nach `layoutIfNeeded` und Fenster-Fallback liefert Größe unter 1 `false`; der Kommentar lautet „A size below 1 counts as a failed secondary-layer allocation.“; kein Layout-Retry, kein Beobachter, kein `DispatchQueue.main.async` für einen Retry. `applyCurrentPath` unverändert gegenüber der Baseline; `copy.stop()` nur hinter erfolgreichem `true`. Simulator-Zweig weiter `false`. `ThreeDS.swift`, `PlayViewController.swift` und `AirPlayViewController.swift` für dieses Finding unverändert. Keine Regression. Status bleibt `behoben`.

### CR-002

- **Fundstelle:** `Business/AirPlay/AirPlayPictureCopy.swift`, `copyCurrentFrame()` Zeilen 57–68; `Tools/Extensions/UIViewExtensions.swift`, `asImage()` Zeilen 371–379
- **Kategorie:** Runtime-Risiken
- **Schweregrad:** mittel
- **Bezug (Task-ID):** T-003, T-004
- **Beschreibung:** `copyCurrentFrame` bricht nur ab, wenn `sourceView.bounds` höchstens 1 Punkt groß ist. Danach nimmt Kandidat 1 `drawingSurface(in:)` und ruft dort `asImage()` auf. Die Zeichenfläche ist oft die erste `MTKView` unter `gameMetalView`. Deren `bounds` können noch 0 sein, während die Elternview schon Größe hat. `asImage()` übergibt `bounds.size` an `UIGraphicsImageRenderer`. Eine Größe 0 ist dort ungültig. Die Kopierschleife läuft je Bild. Dasselbe gilt für Kandidat 3, der `snapshotView` und erneut `asImage()` auf der Zeichenfläche nutzt.
- **Empfehlung:** Vor jeder Aufnahme prüfen, dass die tatsächlich kopierte View Breite und Höhe größer 1 hat. Sonst `nil` zurückgeben und das nächste Bild abwarten.
- **Abnahmekriterium:** `copyCurrentFrame` ruft `asImage()` und `snapshotView` nur auf, wenn die kopierte View Breite und Höhe größer 1 hat. Eine noch ungelegte `MTKView` unter einer schon großen `gameMetalView` beendet den Tick ohne Aufnahme und ohne Renderer mit Größe 0.
- **CR-Review-Bindung (2026-12-31):** Nur `ManicEmu/ManicEmu/Sources/Business/AirPlay/AirPlayPictureCopy.swift`, Methode `copyCurrentFrame()`. Unmittelbar nach `let surface = Self.drawingSurface(in: sourceView)` denselben Guard wie für `sourceView` ergänzen: `guard surface.bounds.width > 1, surface.bounds.height > 1 else { return nil }`. Schwelle bleibt `> 1`, nicht `>= 1`. Der Guard gilt für alle drei Kandidaten, bevor `surface.asImage()`, `copyMetalLayer(from: surface)` oder `copySnapshotView(from: surface)` läuft. `Tools/Extensions/UIViewExtensions.swift` `asImage()` nicht ändern. `copySnapshotView` nicht extra umbauen: der Snapshot bekommt `frame = view.bounds` der bereits geprüften Fläche. `PlayViewController.swift` und die übrigen `asImage()`-Aufrufer nicht ändern.
- **Abnahme der CR-Umsetzung:** `copyCurrentFrame` gibt `nil` zurück, wenn `drawingSurface(in:)` eine View mit Breite oder Höhe höchstens 1 liefert, auch wenn `sourceView` schon größer ist. In diesem Tick gibt es kein `asImage()`, kein `snapshotView` und keinen `UIGraphicsImageRenderer` mit Größe 0. `asImage()` in `UIViewExtensions.swift` ist unverändert.
- **Review-Check (2026-12-31):** Fundstelle unverändert zuordenbar (`copyCurrentFrame()`). CR-Review-Bindung erfüllt: unmittelbar nach `drawingSurface` steht `guard surface.bounds.width > 1, surface.bounds.height > 1 else { return nil }`; Schwelle `> 1`; der Guard liegt vor allen drei Kandidaten. `UIViewExtensions.asImage()` und `copySnapshotView` unverändert. Keine Regression. Status bleibt `behoben`.

### CR-003

- **Fundstelle:** `Business/AirPlay/ViewController/AirPlayViewController.swift`, `addPictureCopyView(_:)` Zeilen 92–102; `AirPlayPictureDisplay.swift`, `start(…)` Zeilen 53–55 und `startWindowCopy(on:)` Zeilen 121–124
- **Kategorie:** Runtime-Risiken
- **Schweregrad:** niedrig
- **Bezug (Task-ID):** T-003, T-004
- **Beschreibung:** 1.2 ruft `updateAirPlay` wiederholt auf. Bei gleicher Quelle ruft `start` erneut `applyCurrentPath` und damit `addPictureCopyView`. Die Methode entfernt die Unteransichten und hängt dieselbe Kopien-View wieder ein, setzt die Kanten aber mit `snp.makeConstraints` statt `remakeConstraints`. Jeder weitere Aufruf legt dieselben vier Kanten erneut an. Die alte `addLibretroView` hatte dasselbe Muster; der Prototyp trifft es bei jedem 1.2-Aufruf, während das Bild auf dem iPad bleibt.
- **Empfehlung:** In `addPictureCopyView` `remakeConstraints` verwenden oder Constraints nur setzen, wenn die View neu in den Container kommt.
- **Abnahmekriterium:** Nach mehreren `updateAirPlay`-Aufrufen bei laufender Vollbild-Kopie hat die Kopien-View genau einen Satz Kanten zum Container. `addPictureCopyView` legt bei erneutem Einsetzen keine zweite Constraint-Gruppe an.
- **CR-Review-Bindung (2026-12-31):** Nur `ManicEmu/ManicEmu/Sources/Business/AirPlay/ViewController/AirPlayViewController.swift`, Methode `addPictureCopyView(_:)`. Den Aufruf `copyView.snp.makeConstraints` durch `copyView.snp.remakeConstraints` ersetzen. Die Closure bleibt `make.edges.equalToSuperview()`. Nicht die Variante „Constraints nur setzen, wenn die View neu eingesetzt wird“. `addLibretroView` nicht ändern. `AirPlayPictureDisplay.swift` und `PlayViewController.updateAirPlay` für dieses Finding nicht ändern. SnapKit 6.0.0 `makeConstraints` ruft `NSLayoutConstraint.activate` und hängt die Constraint an die View; `remakeConstraints` entfernt zuerst die gespeicherten SnapKit-Constraints.
- **Abnahme der CR-Umsetzung:** `addPictureCopyView` setzt die Kanten der Kopien-View mit `snp.remakeConstraints` und `make.edges.equalToSuperview()`. Nach wiederholtem Aufruf bleibt genau eine SnapKit-Kantengruppe an der Kopien-View. `addLibretroView` bleibt unverändert.
- **Review-Check (2026-12-31):** Fundstelle unverändert zuordenbar (`addPictureCopyView(_:)`). CR-Review-Bindung erfüllt: `copyView.snp.remakeConstraints` mit unveränderter Closure `make.edges.equalToSuperview()`. `addLibretroView` weiter `snp.makeConstraints`. `AirPlayPictureDisplay.swift` und `PlayViewController.updateAirPlay` für dieses Finding unverändert. Keine Regression. Status bleibt `behoben`.

## Prüfbereiche

1. **Sicherheit:** Keine neuen Eingaben, keine Secrets, keine Rechteänderung, keine neue Abhängigkeit. Das DEBUG-Protokoll schreibt nur Zahlen.
2. **Runtime-Risiken:** CR-001, CR-002, CR-003. `CADisplayLink` hält `DisplayLinkProxy`, der Besitzer ist schwach; `stop()` und `deinit` invalidieren den Link. `onFrame` und der verzögerte Citra-Orientierungsaufruf nutzen `[weak self]`. `AirPlayPictureSession` und `AirPlayCopyMetrics` sind Singletons; `stop()` entfernt Overlay, Kopie und Fernseher-View. Citra `destory()` folgt in `viewDidDisappear` nach dem Sitzungsstopp und ruft `deallocateMetalLayers`.
3. **Toter Code:** `addLibretroView` bleibt ohne Aufrufer, so verlangt der Plan. `aiplayScaledDimensions` wird im Prototyp nicht mehr gesetzt; der iOS-AirPlay-Layoutzweig läuft nicht, solange `gameMetalView` in der Spielszene liegt. Kein Finding. Der alte `libretroView`-Abbau in `viewDidDisappear` bleibt für den ungenutzten Umzug.
4. **Duplizierung:** Die Vollbild-Bedingung steht weiter parallel in `updateAirPlay`, `updateDualScreenViews` und `ExternalSceneDelegate.updateScene`. Für Anschlüsse in Originaldateien ist das der kleine Weg; kein Finding.
5. **Bad Practices:** Eigene Dateien, in Originaldateien nur Anschlüsse, englische Kommentare, Stil des Originals. DEBUG-Zahlen ohne Anwendertext.
6. **Lesbarkeit:** Namen `AirPlayPictureCopy`, `AirPlayPictureDisplay`, `AirPlayPictureSession` und die Kommentare zu E-7 und `snapshot` sind klar. Der Kommentar „retry later“ in CR-001 beschreibt ein Verhalten, das der Code nicht hat.
7. **Fehlerbehandlung:** Fehlende Quelle, fehlender AirPlay-Controller und fehlgeschlagene Citra-Allokation außer CR-001 fallen auf `nil` bzw. die Fensterkopie. Leere `catch`-Blöcke gibt es nicht.
8. **Performance:** Kandidat 1 ruft je Bild `asImage()` auf dem Hauptthread. Ob das bremst, `? wartet` auf T-007. Kein erfundenes Tempo. Kandidat 2 und die Citra-Sekundärfläche siehe Ungeprüft.
9. **Testabdeckung:** Tests sind im Projekt ausgesetzt, kein Test-Target. Kein Finding.
10. **Aufgaben-Abgleich:** T-001 bis T-006 und T-008 sind im Code bzw. in der Doku umgesetzt, mit CR-001 gegen T-005 und CR-002 gegen T-004. T-007 fehlt absichtlich. `documentation.md` und `features.md` schreiben keine gemessene Fernseherwirkung. 1.1 und 1.2 sind im Code nicht zurückgedreht.

## Übersetzbarkeit

Die App wurde nicht gebaut. Statische Prüfung:

- Neue Dateien: Einträge in den fünf iOS-Targets, fehlend in `ManicEmuTV` und `ManicEmuTVSideload`, genannt in `TV_EXCLUDED_BASE`. Die Dateien importieren Metal, MetalKit und UIKit und brauchen auf tvOS nicht zu bauen.
- `PlayViewController.swift` baut für Apple TV. Jede Referenz auf `AirPlayPictureSession` und `startAirPlayPictureCopyIfPossible` steht hinter `#if !os(tvOS)`: `viewDidDisappear` Zeilen 978–987, `updateAirPlay` Zeilen 3005–3027, Helfer Zeilen 3031–3051. Auf tvOS liefert der Stub `ExternalSceneDelegate` `isAirPlaying = false` und `externalWindow = nil`; `airPlayViewController` kommt dort nicht vor.
- `ThreeDS.swift` bleibt auf tvOS baubar. `allocateSecondaryAirPlayLayer` und `refreshSecondaryAirPlayOrientation` sind hinter `#if !SIMULATOR && !os(tvOS)`, sonst `false` bzw. leer. `Game.isCitra3DS` ist auf tvOS `false`.
- `AirPlayPictureDisplay.startCitraSecondaryLayer` gibt auf Simulator `false` zurück; die Fensterkopie bleibt der Simulator-Weg. `ManicEmuSimulator` setzt `SIMULATOR`.
- `#if DEBUG` umschließt Overlay, Tippen und `cycleDebugPath`. `AirPlayCopyMetrics.start/stop/recordCopy` sind in Nicht-DEBUG-Builds leer.
- `Log.debug` ist der bestehende XCGLogger. `CADisplayLink`, `MTKView.currentDrawable`, `MTLTexture.getBytes` und `CitraCore.allocateMetalLayer(for:with:isSecondary:)` passen zu den verwendeten Signaturen.
- `updateNDSCursor` und die iOS-Zeile `usesCustomLayout` nutzen `ExternalSceneDelegate.isAirPlaying`; auf tvOS existiert der Stub.
- Übersetzungsrisiko der Änderung: gering. Offenes Risiko unabhängig vom Compiler: Laufzeit von Citra-Zweit-Layer, `drawHierarchy` auf Metal und Kandidat 2.

## Entscheidungen dieses Reviews

Maßstab: `project-autonomy.md`, Plan 2.3, E-7, E-9, Roadmap-Abnahme 2.3.

- **T-007 und fehlende Messung nicht als Finding.** T-007 ist absichtlich `- [ ]` mit `? wartet`. Sichtbarkeit und Tempo stehen unter Ungeprüft.
- **Citra-Größe 0 ist CR-001.** `true` ohne Allokation und ohne Fensterkopie verletzt den Fallback aus T-005. Verworfen: den Zweig als harmlos zu werten, weil `updateAirPlay` später erneut kommen kann.
- **Kandidat 2 `getBytes` nicht als Finding.** `copyMetalLayer` liest `getBytes` nur, wenn `storageMode != .private`. Libretro setzt auf iOS `framebufferOnly = YES`; die Layer-`contents` sind bei Metal meist leer. Ob Kandidat 2 ein Bild liefert, `? wartet`. Ein Absturz von `getBytes` auf privaten Drawables ist durch den Guard nicht der erwartete Pfad. Verworfen: CR nur deshalb, weil der Kandidat am Gerät schwarz bleiben kann.
- **`PlayViewController` auf tvOS sieht `AirPlayPictureSession` nicht.** Alle Anschlüsse sind hinter `#if !os(tvOS)`. Kein Finding.
- **DEBUG-Overlay nur DEBUG.** Kein Finding.
- **1.1 und 1.2 im Code nicht kaputt.** Kein Finding. Gerätewirkung bleibt Ungeprüft.
- **`documentation.md` behauptet keine gemessene Fernseherwirkung.** Kein Finding.
- **Tests und fehlender Build nicht als Finding.**
- **Working Tree:** Uncommittete Signierung und fremde Dateien gehören nicht zu 2.3. Die Review bezieht sich auf `ceb05a8e`.

## Prioritäten

1. CR-001 — Citra-Zweit-Layer bei Größe 0 nicht als Erfolg werten
2. CR-002 — Aufnahme nur bei gültiger Größe der Zeichenfläche
3. CR-003 — Constraints der Kopien-View nicht vervielfachen

## Ungeprüft

- Kein Build, keine Typprüfung durch den Compiler, kein Lauf auf Simulator oder Gerät.
- Ob Kandidat 1 (`drawHierarchy` / `asImage`) auf dem Fernseher ein laufendes, nicht schwarzes Spielbild zeigt. T-007.
- Ob Kandidat 2 über Layer-`contents` oder Drawable ein Bild liefert. `framebufferOnly` ist auf der iOS-Libretro-Fläche `YES`; `getBytes` läuft nur bei nicht-privatem `storageMode`. Ob `currentDrawable` außerhalb von `draw` überhaupt eine Textur liefert, ist ungemessen.
- Ob Kandidat 3 ein laufendes Bild liefert.
- Ob Citras Zweit-Layer auf dem Fernseher zeichnet, und ob die Fensterkopie das lebende Citra-Fenster trifft. T-007.
- Tempo mit und ohne Kopie. T-007. Ohne AirPlay startet die Messhilfe nicht; Schritt 5 in `device-checks.md` kann nur das gefühlte Tempo ohne die Kopienzahlen notieren.
- 1.1-Spiegelung und 1.2-Wechsel am Gerät nach T-003.
- DS-Touch per Stift, beide Bildschirme auf dem iPad. T-007.
- Citra auf dem Simulator ist nicht verfügbar (`SIMULATOR`).
- Ob `aiplayScaledDimensions` für einen späteren Fernseherweg wieder gesetzt werden muss. Im Prototyp ungenutzt, solange das Bild auf dem iPad bleibt.
- Release ohne `DEBUG`/`SIDE_LOAD`: Mitgliedschaft und verstecktes AirPlay-Fenster.
- Working Tree enthält fremde uncommittete Änderungen außerhalb des 2.3-Codes; die wurden nicht als 2.3-Stand gewertet.

## CR-Review 2026-12-31

Maßstab: Entscheidungen in `roadmap.md` und `architecture.md`, keine Daten verlieren, leicht rückgängig, wenig Änderung am Original, einfachste Lösung. Die Kennungen CR-001, CR-002 und CR-003 bleiben. Es gibt keine neue CR-ID. Der Status in der Tabelle bleibt `offen`.

Dieses CR-Review prüft das Review-Dokument als Eingabe für `plan-run` (Spalte CR-Umsetzung). Es ist kein neues Code-Review. Jedes Finding wurde am genannten Code in `731f8f74` gegengelesen; der 2.3-Produktcode entspricht weiter `ceb05a8e`. Kein Build, keine Typprüfung durch den Compiler, kein Lauf auf Simulator oder Gerät.

Kaltstarttauglichkeit vorher: etwa 40 %. Alle drei Findings nannten Fundstelle und Lücke, ließen aber die Umsetzung offen: CR-001 zwei Wege (`false` und Fensterkopie oder Layout-Retry), CR-002 ohne Datei der Prüfung und ohne Schwelle gegenüber `asImage()`, CR-003 zwei Constraint-Wege. `plan-run` sucht Checkboxen und Task-IDs; beides fehlt, ohne die CR-IDs und den Erledigt-Marker zu binden. Nachher: 100 %. Jedes Finding hat Datei, Prüfung bzw. Rückgabewert und Constraint-Aufruf. Die CR-Umsetzung ist ohne Rückfrage startbar.

### Entscheidungen

- **CR-001 bleibt und ist bestätigt.** `startCitraSecondaryLayer` gibt bei Größe unter 1 nach `layoutIfNeeded` und Fenster-Fallback `true` zurück, ohne `allocateSecondaryAirPlayLayer`. `applyCurrentPath` stoppt dann die Kopie. `allocateSecondaryAirPlayLayer` in `ThreeDS.swift` würde Größe unter 1 selbst mit `false` ablehnen; der frühe `true`-Zweig umgeht das. Verworfen: das Finding streichen, weil `updateAirPlay` später erneut kommen kann.
- **CR-001 Umsetzung: `false` und Fensterkopie.** Größe unter 1 gilt als gescheitertes Anlegen im Sinne von T-005 und E-9. `startCitraSecondaryLayer` liefert `false`. Der bestehende `applyCurrentPath`-Zweig startet `startWindowCopy` und setzt bei Citra `citraPath = .windowCopy`. Kein Layout-Retry. Verworfen: die View behalten und nach dem nächsten Layout wirklich `allocateSecondaryAirPlayLayer` aufrufen. Ein Retry bräuchte einen neuen Auslöser, weil der Kommentar „retry later“ keinen hat, und müsste `true` weiter als unfertigen Zweit-Layer behandeln. Ein späteres `updateAirPlay` in derselben Sitzung versucht den Zweit-Layer nach dem Fallback nicht erneut, weil `applyCurrentPath` den Pfad schon auf Fensterkopie gesetzt hat. `stop()` setzt `citraPath` wieder auf `.secondaryLayer`.
- **CR-002 bleibt und ist bestätigt.** `copyCurrentFrame` prüft nur `sourceView`. `drawingSurface(in:)` kann die erste nested `MTKView` liefern. `asImage()` übergibt `bounds.size` an `UIGraphicsImageRenderer`. Kandidat 3 ruft `snapshotView` und `asImage()` auf derselben Fläche. Verworfen: das Finding streichen, weil die Elternview oft schon Größe hat.
- **CR-002 Umsetzung: Guard in `copyCurrentFrame`.** Nur `AirPlayPictureCopy.swift`. Nach `drawingSurface` derselbe Guard wie für `sourceView`: Breite und Höhe `> 1`, sonst `nil`. Gilt für alle drei Kandidaten. `UIViewExtensions.asImage()` bleibt, weil die Datei zum Original gehört und andere Aufrufer Screenshots darüber machen. Verworfen: Guard in `asImage()`; eigene Guards in `copySnapshotView`; Schwelle `>= 1`.
- **CR-003 bleibt und ist bestätigt.** `addPictureCopyView` hängt dieselbe Kopien-View nach `removeFromSuperview` wieder ein und ruft `snp.makeConstraints`. SnapKit 6.0.0 `makeConstraints` aktiviert neue Layout-Constraints und speichert sie an der View, ohne die vorherigen SnapKit-Constraints zu entfernen. `remakeConstraints` entfernt zuerst. Wiederholtes `updateAirPlay` trifft `start` → `applyCurrentPath` → `addPictureCopyView`. Verworfen: das Finding streichen, nur weil `removeFromSuperview` Layout-Constraints der Hierarchie lösen kann; die SnapKit-Liste an der View bleibt ohne `remakeConstraints` bestehen.
- **CR-003 Umsetzung: `remakeConstraints`.** Nur `AirPlayViewController.addPictureCopyView`, gleicher Kantenblock `make.edges.equalToSuperview()`. Verworfen: Constraints nur setzen, wenn die View neu eingesetzt wird. `addLibretroView` bleibt, der Prototyp ruft den Umzug nicht auf.
- **Keine neue CR-ID.** Stil, fehlende Tests, fehlender Build und die T-007-Messung bleiben außerhalb. Kandidat 2 mit `getBytes` bleibt Ungeprüft, kein Finding. Verworfen: CR-004 für eines dieser Themen.
- **T-007, Geräteprüfung, Fork und Tempo bleiben außerhalb.** Die CR-Umsetzung misst nicht, legt keinen Fork an und trägt 2.4 nicht ein. T-007 bleibt `- [ ]` mit `? wartet`. Verworfen: die Geräteprüfung als Aufgabe der CR-Umsetzung.
- **Doku und Architektur unverändert.** `documentation.md`, `.ai/features.md`, `architecture.md` und `device-checks.md` beschreiben den Prototyp bereits ohne gemessene Fernseherwirkung. Die Findings ändern kein sichtbares Anwenderverhalten. Verworfen: E-9 oder die Anleitung in der CR-Umsetzung nachziehen.
- **Aufgabenkennung.** CR-001 bis CR-003 bleiben. Keine `T-`-IDs. Verworfen: die Findings in T-001 umbenennen.
- **Erledigt-Marker.** Die Spalte Status bleibt. Die CR-Umsetzung setzt jedes umgesetzte Finding auf `behoben`. Verworfen: Checkboxen wie im allgemeinen `plan-run`; den Status nur im Chat führen.
- **Priorität.** CR-001, dann CR-002, dann CR-003, wie im Review.

### Hinweise für die CR-Umsetzung

- CR-001, CR-002 und CR-003 umsetzen, in dieser Reihenfolge, genau nach der CR-Review-Bindung am jeweiligen Finding.
- CR-001: nur `AirPlayPictureDisplay.swift`, `startCitraSecondaryLayer(on:)`, Größe unter 1 liefert `false`. `applyCurrentPath`, `ThreeDS.swift` und `PlayViewController.swift` nicht ändern.
- CR-002: nur `AirPlayPictureCopy.swift`, Guard auf `surface.bounds` mit `> 1` in `copyCurrentFrame()`. `UIViewExtensions.asImage()` nicht ändern.
- CR-003: nur `AirPlayViewController.addPictureCopyView(_:)`, `copyView.snp.makeConstraints` wird `copyView.snp.remakeConstraints`, Closure unverändert. `addLibretroView` nicht ändern.
- Keine neue Swift-Datei, kein Eintrag in `project.pbxproj`, Submodule unverändert, `gameMetalView` nicht umhängen.
- `documentation.md`, `.ai/features.md`, `architecture.md`, `device-checks.md` und `.ai/roadmap.md` nicht ändern.
- Abschnitt Ungeprüft, T-007, Geräteprüfung, Fork und Tempo nicht als umzusetzende Aufgaben behandeln. Die Prüfung bleibt fällig unter `.ai/manual-tasks/device-checks.md`.
- Nach jedem Finding den Status in der Tabelle auf `behoben` setzen.
- `.ai/roadmap.md` in der CR-Umsetzung nicht ändern. Danach endet die CR-Umsetzung. Review-Check folgt als nächster Prozessschritt.
- Die App in diesem Schritt nicht bauen und nichts als gebaut oder getestet melden.

### Verbliebene offene Punkte

_Keine_ für die CR-Umsetzung. Die Geräteprüfung 2.3 und T-007 bleiben fällig und gehören nicht zur CR-Umsetzung. Ob der erste Citra-Layout-Pass am Gerät die Größe unter 1 trifft, und ob `drawHierarchy` ein Fernseherbild liefert, bleibt Ungeprüft.

## Review-Check 2026-12-31

Geprüfter Stand: Commit `59105719051a9cd1a31a5d4ec247fe9472f18d13` (`fix(airplay): fall back from an unsized Citra layer and guard the copy`, Refs: 2.3). Isolierter Working Tree von HEAD, danach nur dieses Review-Dokument. Vergleich gegen Baseline `ceb05a8e648c9b6a931a60d2e9696019bc5379f5`. Commits dazwischen: `731f8f74` (Review-Dokument), `f280fa25` (CR-Review), `59105719` (CR-Umsetzung).

| Finding | Status vorher | Status nachher |
|---|---|---|
| CR-001 | behoben | behoben |
| CR-002 | behoben | behoben |
| CR-003 | behoben | behoben |

Zusammenfassung: 0 neu `behoben` (bereits durch die CR-Umsetzung `behoben`), 0 `drift`, 0 Regressionen. Alle drei Fundstellen zuordenbar; die CR-Review-Bindung am aktuellen Code erfüllt. CR-001: Größe unter 1 liefert `false`, `applyCurrentPath` startet die Fensterkopie. CR-002: Guard auf `surface.bounds` mit `> 1`. CR-003: `snp.remakeConstraints` in `addPictureCopyView`.

Nicht abgedeckte Änderungen an ursprünglich betroffenen Dateien: keine. Seit der Baseline geändert sind in den 2.3-Produktdateien nur die drei CR-Fixes. `AirPlayCopyMetrics.swift`, `PlayViewController.swift`, `ThreeDS.swift`, `UIViewExtensions.swift` (`asImage()`), `documentation.md`, `.ai/features.md`, `.ai/architecture.md`, `.ai/manual-tasks/device-checks.md`, `.ai/feature-tasks/airplay-simultaneous-picture.md`, `project.pbxproj` und `Config-TV.xcconfig` sind seit der Baseline unverändert.

Prozessänderungen der Kette, keinem Finding zuzuordnen und ohne Produktwirkung: Review-Dokument inklusive CR-Review und Status `behoben`, Roadmap-Zellen, Protokoll in `.ai/autonomous-decisions.md`.

Empfehlung erneutes Code-Review: nein. Drei Findings, zuordenbar, behoben ohne Regression, kein neuer Produktcode außerhalb der CR-Umsetzung.

Ungeprüft wie beim Review: kein Build, keine Typprüfung, kein Lauf auf Simulator oder Gerät; Sichtbarkeit von Kandidat 1 bis 3 und vom Citra-Zweit-Layer, Tempo mit und ohne Kopie, 1.1-Spiegelung und 1.2-Wechsel am Gerät, DS-Touch per Stift, Citra/`SIMULATOR`, Release ohne `DEBUG`/`SIDE_LOAD`. T-007 und die Geräteprüfung 2.3 bleiben fällig. Kein Finding nur deshalb.
