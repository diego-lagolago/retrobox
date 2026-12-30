# 2.3 Prototyp: Spielbild auf beiden Geräten

> **Inhalt:** Plan für Roadmap 2.3: prüfen, ob das Spielbild ohne Libretro-Fork gleichzeitig auf iPad und Fernseher liegen kann, den Prototyp so bauen, Tempo mit und ohne Kopie messen und den Weg für Libretro und Citra festhalten.

## Kontext & Ziel

Roadmap [`../roadmap.md`](../roadmap.md) → „2.3 Prototyp: Spielbild auf beiden Geräten“. Größe M, deshalb dieser Plan. 2.2 und 2.1 hängen am Ergebnis. Dieser Plan ändert 2.2 und 2.1 nicht vorweg.

**Soll:** Im AirPlay-Vollbildmodus liegt das Spielbild gleichzeitig auf iPad und Fernseher. Das iPad zeigt in jedem Modus das vollständige Spielbild und bleibt per Finger und Stift bedienbar (E-7). Anordnung und Touch auf dem iPad bleiben die Skin-Anordnung. 1.1 und 1.2 bleiben: ohne Vollbildmodus spiegelt der Fernseher das Gerät; Verbinden, Trennen, Umschalten und Hintergrund legen das Bild weiter an den richtigen Ort.

**Ansatz der Roadmap, hier geprüft:** Das eine Spielbild bleibt auf dem iPad. Der Fernseher bekommt eine Kopie. Ob das ohne Libretro-Fork geht, steht unten als Code-Befund. Sichtbarkeit und Tempo sind ohne Gerät ungemessen.

**Abgrenzung:** Keine fertige Übernahme der Skin-Anordnung auf den Fernseher, kein Wegfall von „AirPlay-Skalierung“ und „AirPlay-Layout“ (2.2). Kein Zeichnen in Fernseherauflösung (2.1). Keine Ursachenmessung für Ruckeln über 2.3 hinaus (3.1). Apple TV hat keine AirPlay-Szene. Submodule bleiben unverändert. Citra wird nicht neu gebaut. Forks legt nur der Benutzer an. Spiegelung ohne Vollbildmodus bleibt 1.1. Bugs 2, 4, 5 und 6 gehören nicht zu 2.3. Tests sind ausgesetzt.

Pfade im Code relativ zu `ManicEmu/ManicEmu/Sources/`, außer wo anders angegeben.

## Analyse vor der Umsetzung

1. **Auswirkung auf das Projekt:** `PlayViewController.updateAirPlay`, `updateDualScreenViews`, `updateNDSCursor`, `AirPlayViewController`, `ExternalSceneDelegate.updateScene` unverändert für das Einblenden, `ThreeDSEmulatorBridge` / `CitraCore.allocateMetalLayer`. Eigene Dateien für Kopie, Fernseheranzeige und Messhilfe. Neue Swift-Dateien in den fünf iOS-Targets und in `Config-TV.xcconfig` → `TV_EXCLUDED_BASE`. Keine neuen gespeicherten Daten, keine neue Abhängigkeit, Submodule unverändert.
2. **Risiken im Betrieb:** Die eine `gameMetalView` kann nicht in zwei Fenstern liegen. `LibretroCore.snapshot` pausiert. `asImage` / `drawHierarchy` kann bei Metal schwarz bleiben. Citras Zweit-Layer ist nur im Header belegt. Die Kopie je Frame kann das Spiel bremsen. Verbinden und Trennen müssen 1.2 weiter erfüllen. Ohne Gerät bleiben Sichtbarkeit und Tempo offen.
3. **Was Anwender wissen müssen:** Im Vollbildmodus bleibt das Spiel auf dem iPad sichtbar und bedienbar; der Fernseher soll dasselbe Spielbild zeigen. Keine neue Einstellung. Kein unumkehrbarer Schritt. `documentation.md` beschreibt das Verhalten nach dem Prototyp, einschließlich des gemessenen Stands.

## Begriffe & Systeme

- **AirPlay:** Verbindung eines Fernsehers oder anderen externen Bildschirms mit dem iPhone oder iPad. In diesem Plan gleichbedeutend mit „externer Bildschirm verbunden“.
- **Vollbildmodus:** Einstellung „AirPlay-Vollbildmodus“ (`Settings.airPlay`, Oberfläche `AirPlayTitle`). Voreinstellung an.
- **Spiegelung:** Vollbildmodus aus. Der Fernseher zeigt dasselbe wie das Gerät, einschließlich Skin und Tasten. Unverändert 1.1.
- **Spielbild / `gameMetalView`:** Die eine Ansicht, die der Kern zeichnet. Libretro: die `UIView` von `CocoaView` aus `LibretroCore.start`, darin eine `MetalView` (`MTKView`). Citra: die `MTKView`, die `updateCitra3DSViews` anlegt. Heute verschiebt `updateAirPlay` genau diese Ansicht zwischen Spielszene und Fernseherfenster.
- **App-Kopie:** Das Spielbild bleibt in der Spielszene. Der Fernseher zeigt eine zweite Darstellung derselben Pixel, ohne `gameMetalView` umzuhängen.
- **Bereich mit beiden Bildschirmen:** Bei DS, Azahar und PokeDaisy das Rechteck von `getDualScreenViewFrame()`, zugleich die Lage von `gameMetalView` in der Skin-Anordnung. Bei Citra füllt `gameMetalView` die ganze `controllerView`; beide Bildschirme liegen darin. Die Kopie für den Fernseher nimmt dieses Rechteck, ohne Skin-Tasten und Menü, soweit der Kern sie nicht ins Bild zeichnet.
- **Libretro-`snapshot`:** `LibretroCore.snapshot`, öffentlich. Liest den Viewport und pausiert das Spiel, wenn es lief. Für Save-State-Vorschaubilder und Screenshots, nicht für eine laufende Kopie.
- **Lebendes Fenster (Citra):** Die `MTKView` auf dem iPad, in die Citra weiterzeichnet, während das Spiel läuft. `snapShotFor3DS` liest sie über `view.asImage()`, ohne Citra anzuhalten.
- **Citra-Zweit-Layer:** `CitraCore.allocateMetalLayer(for:with:isSecondary:)`. Die App ruft das heute nur mit `isSecondary: false` für die iPad-`MTKView` auf. Ob `isSecondary: true` ein zweites Bild liefert, ist ohne Gerät ungemessen. Citra liegt nur als `Cores/Citra.framework` vor.
- **Azahar:** 3DS-Kern über Libretro (`Game.isAzahar3DS`, `defaultCore == 1`). Gleicher Bildweg wie andere Libretro-Spiele. Citra ist `defaultCore == 0` (`Game.isCitra3DS`).
- **`asImage`:** `UIView.asImage()` in `Tools/Extensions/UIViewExtensions.swift`. Zeichnet die View mit `drawHierarchy(in:afterScreenUpdates: false)`.
- **Externes Fenster:** `ExternalSceneDelegate.externalWindow` mit `AirPlayViewController`. Sichtbar bei Mitgliedschaft, Vollbildmodus, laufendem Spiel.
- **`isAirPlaying`:** `ExternalSceneDelegate.isAirPlaying`. Heißt „externe Szene ist verbunden“, nicht „Vollbildmodus an“.
- **Skin-Anordnung:** Lage der Bildschirme aus dem Controller-Skin, auf dem iPad über `updateDualScreenViews` ohne AirPlay-Layout. 1.1: AirPlay-Layout nur, wenn das Spielbild wirklich auf dem Fernseher liegt.
- **Mitgliedschaft:** `PurchaseManager.isMember`. In Debug- und Sideload-Builds immer wahr.
- **Vollbild-Bedingung:** `PurchaseManager.isMember && Settings.defalut.airPlay && ExternalSceneDelegate.isAirPlaying`. Dieselbe Bedingung wie 1.1 und 1.2.
- **Fork:** Eigenes Git-Repository eines Submoduls im Konto des Benutzers. Nur der Benutzer legt ihn an. Ohne Fork keine Änderung unter `Dependencies/Libretro`.
- **Tempo:** Ob das Spiel mit laufender Kopie sichtbar langsamer, ruckelnder oder mit höherer Eingabeverzögerung läuft als ohne Kopie. Gemessen am Gerät, nicht aus früherer Recherche.

## Befund aus dem Code

Gelesen am 2026-12-30. Keine Geräteprüfung, keine Messung. Frühere Recherche ist hier neu am Code belegt oder widerlegt.

### Heutiger Bildweg, belegt

`PlayViewController.updateAirPlay` (iOS): Unter der Vollbild-Bedingung hängt es `gameMetalView` aus der Spielszene und legt sie mit `AirPlayViewController.addLibretroView` ins Fernseherfenster. `addLibretroView` entfernt die bisherigen Unteransichten von `gameContainerView`, setzt die View in Originalgröße ein und vergrößert den Container per Transformation nach der Fensterhöhe. Fehlt die Vollbild-Bedingung, holt `updateAirPlay` die View zurück in die Spielszene (1.2). `ExternalSceneDelegate.updateScene` blendet das Fenster nur bei Mitgliedschaft, Vollbildmodus, `PlayViewController.isGaming` und `enableAirplay` ein.

Eine `UIView` hat genau eine Superview. Dieselbe `gameMetalView` kann deshalb nicht gleichzeitig in der Spielszene und im Fernseherfenster liegen. Eine zweite Darstellung ohne Umzug braucht eine Kopie oder bei Citra einen zweiten Layer.

`updateDualScreenViews` setzt auf iOS das AirPlay-Layout, sobald die Vollbild-Bedingung gilt (1.1). Solange das Bild auf dem Fernseher liegt, braucht das Fernseherfenster dieses Layout. Bleibt das Bild auf dem iPad, muss dort die Skin-Anordnung gelten, sonst springt das iPad-Layout und der Touch.

`updateNDSCursor`: Bei melonDS (`defaultCore == 0`) erscheint der Cursor, sobald ein Controller verbunden ist **oder** `isAirPlaying` gilt (Bug 4). Bleibt der Touchscreen auf dem iPad, darf AirPlay allein den Cursor nicht einschalten.

`viewDidDisappear` entfernt `airPlayViewController.libretroView`, wenn es eine Libretro-View ist. Nach dem Prototyp darf das Schließen des Spiels die iPad-`gameMetalView` nicht als Fernseher-View behandeln.

### Fork-Prüfung Libretro: App-Kopie ohne Fork ist als Kandidat möglich, unbewiesen

**Ohne Fork nicht möglich:** Dieselbe `MetalView` auf iPad und Fernseher zeigen. Öffentliche zweite Ausgabe in `LibretroCore.h` fehlt. `startWithCustomSaveDir` liefert nur `CocoaView`.

**Ohne Fork als Kandidat, Sichtbarkeit ungemessen:**

1. `gameMetalView` in der Spielszene lassen. In der App die enthaltene `MetalView` finden (`Dependencies/Libretro/gfx/common/metal_common.h`: `MetalView` ist `MTKView`). Je Frame `asImage()` oder `drawHierarchy` der Spielbild-View, Ergebnis auf eine eigene `UIImageView` im Fernseherfenster legen. `asImage` pausiert das Spiel nicht. Ob `drawHierarchy` den Metal-Inhalt liefert, ist ohne Gerät ungemessen. Häufig bleiben Metal-Views dabei schwarz; das ist ein Verdacht, kein Gerätebefund.
2. `CAMetalLayer` der `MetalView` lesen. In `metal_renderer.m` setzt der iOS-Zweig `framebufferOnly` nicht auf `NO` (nur `#ifdef OSX`). `setCaptureEnabled:` ändert `framebufferOnly` nicht (`#if 0`). Ob `currentDrawable.texture` von der App lesbar ist, ist ungemessen.
3. Citras öffentlichen Zweit-Layer gibt es für Libretro nicht.

**Kein Kandidat für die laufende Kopie:** `LibretroCore.snapshot`. In `ui_cocoatouch.m` pausiert die Methode das Spiel, wenn es nicht pausiert war, ruft `video_driver_cached_frame` und `read_viewport` auf und setzt danach fort. Das bestätigt die frühere Aussage „Libretro-`snapshot` pausiert“. Die Pause sitzt in dieser Hülle. `FrameView.readViewport` in `metal.m` pausiert selbst nicht. `readViewport` und `video_driver_read_viewport` stehen nicht auf `LibretroCore`. Sie aus der App aufzurufen ginge nur über interne Libretro-Symbole oder einen Fork. Dieser Plan ruft sie aus der App nicht auf.

**Libretro-`snapshot` pausiert:** ja, belegt. **App-Kopie ohne Fork:** als Kandidat über View-Aufnahme oder Layer, nicht über `snapshot`. Ob das Bild auf dem Fernseher ankommt und das Spiel nicht bremst: `? wartet` auf das Gerät.

Wenn jeder App-Kandidat am Gerät scheitert oder das Spiel bremst: Fork von Libretro, Benutzer-Schritt. Der Fork bräuchte mindestens einen öffentlichen Weg, das laufende Bild ohne Pause zu lesen oder in einen zweiten Layer zu zeichnen. Diesen Fork legt der Agent nicht an. Bis dahin bleibt das iPad-Bild nach E-7 in der Spielszene.

### Fork-Prüfung Citra: anderer Weg, kein Libretro-Fork, Framework bleibt

Citra ist kein Libretro-Spiel (`isLibretroType` ist für Citra falsch). `LibretroCore.snapshot` gilt hier nicht.

**Lebendes Fenster, belegt im App-Code:** `updateCitra3DSViews` legt eine `MTKView` an und startet Citra mit dieser View. `snapShotFor3DS` nimmt `view.asImage()` der Spielszene und schneidet die Bildschirme aus. Citra wird dafür nicht pausiert. Die frühere Aussage „Citra hat ein lebendes Fenster“ ist damit im App-Code belegt: Screenshots entstehen aus der laufenden View. Ob `asImage` der `MTKView` während AirPlay jedes Frame ein brauchbares Bild liefert, ist ungemessen.

**Zweit-Layer, nur Header:** `Cores/Citra.framework/Headers/CitraCore.h` enthält `allocateMetalLayer:withSize:isSecondary:` und `deallocateMetalLayers`. `ThreeDS.swift` → `start` ruft `allocateMetalLayer(for:with:isSecondary: false)` mit dem Layer der iPad-`MTKView`. `updateViews(..., isAirPlay:)` ruft `orientationChange` nur mit der einen gespeicherten `metalView` auf, verzögert um 0,75 s. Ob ein zweiter Layer auf dem Fernseher zeichnet, lässt sich ohne Gerät und ohne den Binärcode nicht feststellen. Verdacht, kein Befund.

**Citra ohne Neu-Bau des Frameworks:** zuerst Zweit-Layer versuchen, sonst Kopie des lebenden Fensters per `asImage`. Ein Libretro-Fork hilft Citra nicht. Citra-Quellcode neu bauen ist nicht Teil von 2.3.

Azahar läuft über Libretro und folgt dem Libretro-Weg.

### Was frühere Recherche nicht als Messung gilt

- App-Kopie ohne Fork: als Kandidat bestätigt, Sichtbarkeit und Tempo weiter ungemessen.
- Citra lebendes Fenster: Screenshot-Pfad bestätigt, laufende AirPlay-Kopie ungemessen.
- Libretro-`snapshot` pausiert: bestätigt.

### MTKView / Metal, zweite Darstellung

Ein `MTKView` zeichnet in seinen eigenen `CAMetalLayer`. Dieselbe View in zwei Fenstern geht nicht. Eine zweite `MTKView` auf dem Fernseher hat eigene Drawables; sie zeigt das Spiel nur, wenn der Kern in ihren Layer zeichnet (Citra-Zweit-Layer, ungemessen) oder die App Pixel aus der ersten View kopiert. `CAReplicatorLayer` wirkt in einem Layer-Baum, nicht über zwei `UIWindow`. Ob Layer-`contents` der ersten View auf einer zweiten View landet, ist ungemessen und gehört zu den App-Kandidaten in T-004.

### Weitere belegte Stellen

- `updateAirPlay` setzt bei DS, 3DS und PokeDaisy `dimensions.height / 2`. Bei Citra skaliert es zusätzlich mit `hostingWindow.screen.scale`. `aiplayScaledDimensions` speist heute das AirPlay-Layout.
- `updateCitra3DSViews` legt Constraints nur, wenn `gameMetalView.superview == view`. Bleibt die View auf dem iPad, bleibt dieser Zweig gültig. Dasselbe gilt für `updateLibretroViews`.
- 1.2 ruft `updateAirPlay` nach bereitem Delegate, beim Trennen, beim Schalter, nach dem Hintergrund. Der Prototyp muss diese Aufrufe weiter vertragen.
- `addLibretroView` bleibt der heutige Vollbild-Einsatz, falls die App-Kopie am Gerät scheitert und noch kein Fork da ist. Dann widerspricht der Lauf E-7; das Ergebnis hält T-008 fest, ohne 1.2 zurückzudrehen.
- Shader-Vorschau (`getShaderPreviewImage`) nutzt ebenfalls `LibretroCore.snapshot` und pausiert damit. Kein Weg für die laufende Kopie.
- DeltaCore `GameView.snapshot()` und `VideoManager.snapshot()` gelten für Delta-Kerne, nicht für Libretro, Citra oder Azahar.

## Relevante Normen

- [`../../AGENTS.md`](../../AGENTS.md) — Analyse, Git, Sprache; Tests ausgesetzt, Prüfung am Gerät
- [`../standards/project-autonomy.md`](../standards/project-autonomy.md)
- [`../standards/project-code-style.md`](../standards/project-code-style.md) — eigene Dateien, in Originaldateien nur Anschlüsse
- [`../standards/project-localization.md`](../standards/project-localization.md) — nur falls neue Oberflächentexte; die Messhilfe in T-006 ist DEBUG-only und ohne Anwendertext
- [`../standards/feature-docs.md`](../standards/feature-docs.md)
- [`../standards/definition-of-done.md`](../standards/definition-of-done.md)
- [`../standards/task-tracking.md`](../standards/task-tracking.md)
- [`../standards/security-and-errors.md`](../standards/security-and-errors.md)
- [`../standards/brand.md`](../standards/brand.md) — keine neue Bedienoberfläche; die Fernseherkopie nutzt vorhandene Maße nicht als Skin
- [`../architecture.md`](../architecture.md) → AirPlay, Neue Dateien, Submodule, E-6, E-7
- [`../features.md`](../features.md), [`../bugs.md`](../bugs.md), [`../../documentation.md`](../../documentation.md)
- [`../manual-tasks/device-checks.md`](../manual-tasks/device-checks.md)
- [`../autonomous-decisions.md`](../autonomous-decisions.md)

## Globale Abhängigkeiten

- 1.1 und 1.2 sind im Code. 1.1 nicht zurückdrehen: ohne Vollbildmodus bleibt die Skin-Anordnung, der Fernseher spiegelt.
- 1.2 nicht zurückdrehen: Bild unabhängig vom schwachen Controller zurückholen, Delegate-Reihenfolge, Schalter beobachten, Hintergrund, Szenen-Anmeldung.
- E-7 gilt. E-6 (Fernseher übernimmt die Skin-Anordnung, AirPlay-Einstellungen entfallen) setzt 2.3 nicht um; der Prototyp lässt die Skin-Anordnung auf dem iPad und kopiert den Bildbereich.
- Geräteprüfungen 1.1 und 1.2 bleiben fällig und unabhängig.
- 2.2 und 2.1 bleiben unverändert, bis T-008 festhält, welche Anpassung nach dem Ergebnis nötig ist.
- Submodule unverändert. Fork nur durch den Benutzer, und nur wenn T-008 ihn verlangt.

## Aufgaben-Markierung

Offene Aufgaben bleiben `- [ ]`. `plan-run` markiert eine erledigte Aufgabe als `- [✅] (JJJJ-MM-TT)` gemäß [`../standards/task-tracking.md`](../standards/task-tracking.md). Das Format `- [x]` aus dem allgemeinen Skill `plan-run` gilt in diesem Projekt nicht. Task-IDs bleiben unverändert.

Messwerte und Gerätebefunde, die ohne Gerät fehlen, stehen in den Aufgaben als `? wartet`. Sie gelten nicht als erledigt, nur weil der Code gelesen wurde.

## Aufgaben

### T-001: Code-Befund zu View, Snapshot und Citra erneut am Quelltext festziehen

- [ ] Beschreibung: Vor jeder Verhaltensänderung die Stellen in „Befund aus dem Code“ am aktuellen Quelltext erneut lesen: `updateAirPlay`, `addLibretroView`, `ExternalSceneDelegate`, `LibretroCore.snapshot` und `ui_cocoatouch.m` `snapshot:`, `FrameView.readViewport`, `metal_renderer.m` `framebufferOnly` / `setCaptureEnabled:`, `UIView.asImage`, Citra-`start` / `updateViews` / `snapShotFor3DS`, `CitraCore.h` `allocateMetalLayer`, `Game.isCitra3DS` / `isAzahar3DS`. Weicht der Code vom Befund ab, den Befund in diesem Plan ersetzen und den weiteren Weg daran ausrichten. Kein Produktverhalten ändern. Submodule nur lesen.
- Abhängigkeiten: keine
- Abnahmekriterium: Jede der genannten Stellen ist im Umsetzungsstand gelesen. Jede Abweichung steht in diesem Plan unter „Befund aus dem Code“, mit Datei und Aussage. Es gibt keinen Satz, der `snapshot` als pausefreie Live-Kopie behandelt oder Citras Zweit-Layer als gemessenes Zeichnen.

### T-002: Eigene Dateien für Kopie, Fernseheranzeige und Messhilfe anlegen

- [ ] Beschreibung: Drei neue Swift-Dateien unter `Business/AirPlay/`, Kopfzeile `// SPDX-License-Identifier: AGPL-3.0-or-later`, Kommentare Englisch: eine Datei für die laufende App-Kopie (Quelle, Takt, Start, Stopp), eine Datei für die Anzeige im Fernseherfenster (eigene View, kein Umzug von `gameMetalView`), eine Datei für die DEBUG-Messhilfe aus T-006. Jede Datei in `project.pbxproj` als Dateieintrag, in der Gruppe `Business/AirPlay` und in „Sources“ von `ManicEmuDebug`, `ManicEmuRelease`, `ManicEmuSideload`, `ManicEmuSideloadWithWatch` und `ManicEmuSimulator`. Dieselben Dateinamen in `ManicEmu/ManicEmu/Resources/Config-TV.xcconfig` an `TV_EXCLUDED_BASE` anhängen. In Originaldateien noch kein Verhalten ändern, außer später die Anschlüsse in T-003 bis T-006. Muster für `project.pbxproj`: Einträge von `AirPlayViewController.swift`. Lokale Signierungszeilen in `project.pbxproj` nicht anfassen.
- Abhängigkeiten: T-001
- Abnahmekriterium: Die drei Dateien existieren, stehen in den fünf iOS-Targets und fehlen in den Apple-TV-Targets. `TV_EXCLUDED_BASE` nennt sie. `AirPlayViewController.swift` bleibt in denselben fünf Targets wie zuvor. Keine Submodul-Datei ist geändert.

### T-003: Spielbild im Vollbildmodus auf dem iPad lassen

- [ ] Beschreibung: Unter der Vollbild-Bedingung `gameMetalView` nicht mehr nach `addLibretroView` verschieben, solange der Kopie-Weg für diesen Kern in T-004 oder T-005 aktiv ist. Die View bleibt in `self.view` unter `controllerView`. `updateLibretroViews` bzw. `updateCitra3DSViews` und die übrigen Layout-Aufrufe aus dem 1.2-Rückhol-Zweig laufen, damit Constraints gelten. `updateDualScreenViews` auf iOS: Skin-Anordnung (`usesCustomLayout` falsch), solange `gameMetalView.superview == view`. Die 1.1-Bedingung nicht auf die Spiegelung anwenden. Vollbildmodus aus oder AirPlay getrennt: 1.1 und 1.2 unverändert, Kopie und Fernseheranzeige stoppen. `updateNDSCursor`: melonDS-Cursor nur noch bei verbundenem Controller, solange das Spielbild in der Spielszene liegt; `isAirPlaying` allein schaltet ihn nicht ein. `viewDidDisappear` darf `gameMetalView` nicht entfernen, nur die Fernseherkopie. Anschlüsse in `PlayViewController.swift`. Wiederholte Aufrufe von `updateAirPlay` aus 1.2 bleiben erlaubt und lassen die View in der Spielszene. tvOS unverändert. 1.2-Rückholen ohne Controller bleibt.
- Abhängigkeiten: T-002
- Abnahmekriterium: Unter der Vollbild-Bedingung enthält `updateAirPlay` keinen Aufruf, der `gameMetalView` per `addLibretroView` umhängt, solange der Kopie-Weg für den laufenden Kern aktiv ist. `gameMetalView.superview` bleibt die Spielszene. `usesCustomLayout` auf iOS ist falsch, solange die View in der Spielszene liegt. Ohne Vollbildmodus gilt weiter die 1.1-Spiegelung. `updateNDSCursor` setzt den melonDS-Cursor nicht allein wegen `isAirPlaying`, solange das Bild auf dem iPad liegt. Am Gerät, nach T-004 bis T-007: DS-Touchscreen auf dem iPad per Stift treffbar, iPad zeigt beide Bildschirme.

### T-004: Libretro-Kopie in der App versuchen, ohne Fork

- [ ] Beschreibung: Für `manicGame.isLibretroType`, einschließlich Azahar und DS: unter der Vollbild-Bedingung die Fernseheranzeige aus T-002 ins `AirPlayViewController`-Fenster legen. Anschluss in `AirPlayViewController.swift`: eigene Methode zum Einsetzen der Kopien-View, `addLibretroView` nicht zum Umhängen von `gameMetalView` nutzen, solange die Kopie aktiv ist. Quelle der Kopie: die Spielbild-View in der Spielszene, bei DS und Azahar der sichtbare Inhalt von `gameMetalView` (Bereich mit beiden Bildschirmen). Takt: `CADisplayLink` auf dem Hauptthread, ein Versuch je Bild, kein `LibretroCore.snapshot`. Reihenfolge der Kandidaten, jeder Versuch protokolliert im Code-Ergebnis von T-008: (1) `asImage()` bzw. `drawHierarchy` der `gameMetalView` oder der enthaltenen `MetalView`; (2) Inhalt des `CAMetalLayer` bzw. lesbare Drawable-Textur, falls die App sie ohne Libretro-Änderung bekommt; (3) weitere öffentliche UIKit-Aufnahme derselben View (`snapshotView(afterScreenUpdates: false)`). Ein Kandidat gilt als sichtbar, wenn der Fernseher ein laufendes, nicht schwarzes Spielbild zeigt. Der erste sichtbare Kandidat bleibt. Kein Aufruf interner Libretro-C-Funktionen. Keine Änderung unter `Dependencies/Libretro`. `addLibretroView` und die AirPlay-Skalierung bleiben im Code für den Fall, dass T-008 den heutigen Umzug vorübergehend wieder braucht. Ist kein Kandidat sichtbar: Fernseherkopie bleibt schwarz, iPad behält das Bild (T-003), T-008 vermerkt „Libretro-Fork nötig, Benutzer-Schritt“, und der Umzug von `gameMetalView` bleibt aus, außer T-008 begründet den vorübergehenden Umzug als einzigen Weg, 1.2 nicht schwarz zu lassen. In dem Fall E-7 auf dem iPad verletzt; das ist ein Ergebnis, kein stilles Zurückdrehen.
- Abhängigkeiten: T-003
- Abnahmekriterium: Der Libretro-Vollbildweg ruft `LibretroCore.snapshot` nicht in der Kopierschleife auf. `Dependencies/Libretro` ist unverändert. Entweder zeigt der Code den ersten Kandidaten, der am Gerät (T-007) ein laufendes Bild lieferte, oder T-008 hält fest, dass kein App-Kandidat sichtbar war. `? wartet`: Sichtbarkeit am Gerät.

### T-005: Citra über Zweit-Layer, sonst über das lebende Fenster

- [ ] Beschreibung: Für `manicGame.isCitra3DS` unter der Vollbild-Bedingung zuerst den öffentlichen Zweit-Layer: eigene `MTKView` im Fernseherfenster, Anschluss in `ThreeDS.swift` nur als Aufruf, `CitraCore.allocateMetalLayer(..., isSecondary: true)` mit dem Layer dieser View. Die iPad-`MTKView` bleibt die primäre, `isSecondary: false`. `deallocateMetalLayers` beim Beenden bleibt. `updateViews` weiter mit der iPad-View; braucht der Zweit-Layer `orientationChange`, denselben Aufruf mit der Fernseher-View ergänzen, ohne die iPad-View zu ersetzen. Liefert der Zweit-Layer am Gerät (T-007) kein laufendes Bild: Zweit-Layer wieder abbauen und denselben Kopieweg wie T-004 auf die iPad-`MTKView` bzw. den Bereich mit beiden Bildschirmen anwenden, ohne Citra zu pausieren. Citra-Framework nicht ersetzen, nicht neu bauen. Azahar bleibt T-004. Simulator: Citra-Start bleibt hinter `#if !SIMULATOR`; der Prototyp rechnet mit dem Gerät.
- Abhängigkeiten: T-003
- Abnahmekriterium: Citra hängt `gameMetalView` im Vollbildmodus nicht um, solange Zweit-Layer oder Kopie aktiv ist. Der Code enthält den Versuch mit `isSecondary: true` oder den dokumentierten Verzicht, falls T-001 den Header anders liest. `Cores/Citra.framework` ist unverändert. `? wartet`: ob Zweit-Layer oder Fensterkopie auf dem Fernseher zeichnet.

### T-006: DEBUG-Messhilfe für Tempo mit und ohne Kopie

- [ ] Beschreibung: In der Messhilfe aus T-002, nur in DEBUG bzw. Schema `ManicEmuDebug`: Zähler für Kopien je Sekunde und Dauer einer Kopie, ohne Anwendertext und ohne neuen Eintrag in den Übersetzungen. Start und Stopp folgen der Vollbild-Kopie. Die Hilfe schreibt die Werte so, dass der Benutzer sie in der Geräteanleitung ablesen kann, oder sie liegen nur im Protokoll (`Log.debug`), falls eine Einblendung das Spielbild verdecken würde. Release- und Sideload-Oberfläche unverändert. Keine Speicherung in Realm. Keine Secrets im Protokoll.
- Abhängigkeiten: T-004, T-005
- Abnahmekriterium: In `ManicEmuDebug` gibt es einen Weg, Kopien je Sekunde und Kopiedauer zu sehen oder im Protokoll zu lesen, während die Kopie läuft. In nicht-DEBUG-Builds erscheint keine neue Einblendung. `? wartet`: die eigentlichen Messwerte.

### T-007: Geräteprüfung und Tempo-Messung

- [ ] Beschreibung: Nach T-003 bis T-006 die Anleitung unten nach `.ai/manual-tasks/device-checks.md` schreiben, sobald T-008 die Doku zieht; bis zur Messung bleiben die Ergebnisse `? wartet`. Der Agent misst nicht selbst. Ohne Gerät gilt diese Aufgabe nicht als bestätigt. Schema `ManicEmuDebug`. iPad, AirPlay zum Fernseher, Stift. Systeme: ein DS-Spiel (melonDS, `defaultCore == 0`), ein 3DS-Spiel mit Azahar, ein 3DS-Spiel mit Citra soweit startbar, zusätzlich ein System mit einem Bildschirm (GBA oder SNES) für den Libretro-Weg.
- Abhängigkeiten: T-006
- Abnahmekriterium: `? wartet` bis der Benutzer misst. Danach: DS-Spiel gleichzeitig auf iPad und Fernseher, Touchscreen auf dem iPad per Stift bedienbar, iPad zeigt beide Bildschirme. Tempo mit und ohne Kopie ist für DS notiert, soweit Citra und Azahar startbar auch für diese. 1.1-Spiegelung und 1.2-Wechsel sind in der Anleitung mitgeprüft und nicht schlechter als zuvor. Fehlt das Gerät, bleibt die Aufgabe `? wartet`, der übrige Plan darf die Code-Seite von T-008 trotzdem vorbereiten, ohne Messwerte zu erfinden.

Geräteprüfung 2.3, zur späteren Übernahme nach `device-checks.md`. Jeder Schritt, soweit nicht anders gesagt: iPad nicht schwarz, beide DS- bzw. 3DS-Bildschirme auf dem iPad sichtbar. Vollbildmodus in der Voreinstellung an.

1. Vollbildmodus an. DS-Spiel starten, AirPlay verbinden. iPad zeigt Skin und beide Bildschirme. Stift trifft den Touchscreen. `? wartet`: Fernseher zeigt das laufende Spielbild, beide Bildschirme.
2. Dasselbe mit Azahar. `? wartet`: Fernseherbild.
3. Dasselbe mit Citra, soweit das Spiel startet. `? wartet`: Fernseherbild, und ob Zweit-Layer oder Kopie der Weg war.
4. Tempo ohne AirPlay: dasselbe DS-Spiel etwa 30 Sekunden spielen, gefühlt flüssig ja/nein notieren, falls die Messhilfe einen Wert zeigt, den Wert notieren. `? wartet`.
5. Tempo mit Vollbild und Kopie: dasselbe Spiel, dieselben 30 Sekunden. Vergleich zu Schritt 4 notieren. `? wartet`. Dasselbe einmal mit Azahar, einmal mit Citra, soweit startbar.
6. Vollbildmodus aus, AirPlay verbunden, DS-Spiel: Fernseher spiegelt das iPad wie 1.1. `? wartet`.
7. Verbinden, Trennen, Hintergrund wie 1.2, Vollbild an: iPad bleibt mit Bild, kein schwarzer Spielbereich. `? wartet`: Fernseher nach dem erneuten Verbinden.
8. Schritte 1, 4 und 5 mit GBA oder SNES wiederholen.

### T-008: Weg für Libretro und Citra festhalten, Doku, nötige Anpassung von 2.2 und 2.1

- [ ] Beschreibung: `.ai/architecture.md` → AirPlay auf den Prototyp-Stand bringen: Bild bleibt auf dem iPad, Fernseher bekommt Kopie oder Citra-Zweit-Layer, `snapshot` ist kein Live-Weg. Unter Entscheidungen eine neue Kennung `E-8` nur ergänzen: gemessener oder, solange T-007 `? wartet`, vorläufiger Weg getrennt für Libretro (einschließlich Azahar) und Citra, mit Grund und verworfener Möglichkeit. Überholte Sätze ersetzen, keine Chronik. Steht T-007 noch aus, `E-8` als vorläufig kennzeichnen und die Gerätewerte nicht erfinden. `.ai/features.md` den sichtbaren Stand anpassen: Vollbildmodus zeigt das Spiel auf dem iPad; der Fernseher zeigt das Spielbild, soweit T-007 das bestätigt, sonst den unbestätigten Stand nicht als Tatsache schreiben. `documentation.md` Abschnitt „AirPlay-Vollbildmodus“ als Neueinrichtung: iPad zeigt das Spiel und bleibt bedienbar; Fernseher zeigt das Spielbild, soweit belegt. Keine Code-Namen, keine Upgrade-Sätze. Ist der Fernseher nach dem Prototyp schwarz, beschreibt die Anleitung den tatsächlichen Stand. In `device-checks.md` den Abschnitt „2.3 Prototyp: Spielbild auf beiden Geräten“ mit den Schritten aus T-007 anlegen. `.ai/roadmap.md` in dieser Aufgabe nicht ändern. Den Orchestrator-Hinweis für 2.2 und 2.1 in diesem Plan unter „Nach dem Prototyp“ belassen und dort nach dem Ergebnis ausfüllen: ob 2.2 die vorhandene iPad-Anordnung nur noch auf die Kopie legen muss, ob AirPlay-Layout im Kern entfallen kann, ob 2.1 die Kopie oder den Kernpuffer betrifft, ob ein Libretro-Fork Benutzer-Schritt wird. 2.2 und 2.1 selbst nicht umsetzen. Fork-Hinweis, falls nötig: Quelle ist die URL in `.gitmodules`, der Benutzer legt den Fork an, dieser Lauf ändert `.gitmodules` nicht.
- Abhängigkeiten: T-004, T-005, T-006. T-007 liefert die Messwerte; solange T-007 `? wartet`, schreibt T-008 den vorläufigen Stand und erfindet keine Messwerte.
- Abnahmekriterium: `architecture.md` → AirPlay nennt den Bildort auf dem iPad und den Fernseherweg getrennt für Libretro und Citra. `E-8` steht unter Entscheidungen. `documentation.md` entspricht dem Verhalten, das der Code nach T-003 bis T-005 tut. `device-checks.md` enthält die Schritte 2.3. `features.md` widerspricht dem Code nicht und behauptet keine ungemessene Fernseherwirkung als geprüft. `.ai/roadmap.md` ist unverändert. Der Abschnitt „Nach dem Prototyp“ in diesem Plan nennt die nötige Anpassung von 2.2 und 2.1, ohne deren Roadmap-Text zu ändern. Solange T-007 `? wartet`, bleiben Messwerte und die endgültige Wegwahl `? wartet`.

## Nach dem Prototyp

Diesen Abschnitt füllt T-008 nach dem Code und, sobald vorhanden, nach der Messung. 2.2 und 2.1 werden hier nur als nötige Folge beschrieben.

- **Libretro-Weg:** `? wartet` (App-Kopie sichtbar / zu langsam / Fork nötig).
- **Citra-Weg:** `? wartet` (Zweit-Layer / Fensterkopie / kein Bild).
- **Anpassung 2.2, erst nach dem Ergebnis:** `? wartet`. Erwartung, falls die App-Kopie trägt: 2.2 legt die iPad-Skin-Anordnung auf die Fernseherkopie, eigene AirPlay-Layouts im Kern entfallen im Vollbildmodus, Lücken im Skin bleiben 2.2. Trägt die Kopie nicht, bleibt 2.2 am heutigen Fernseherpuffer.
- **Anpassung 2.1, erst nach dem Ergebnis:** `? wartet`. Erwartung, falls die Kopie trägt: 2.1 betrifft die Auflösung der Quelle auf dem iPad oder eine schärfere Kopie, nicht mehr das Umhängen nach `addLibretroView`. Trägt die Kopie nicht, bleibt 2.1 am heutigen `addLibretroView`-Puffer.
- **Benutzer:** Messung T-007. Fork nur, falls der Libretro-Weg ihn verlangt.

## Während des Baus definieren

- **Welcher Libretro-Kandidat ein sichtbares Fernseherbild liefert.** Ohne Gerät und ohne gebaute App nicht feststellbar. T-004 legt die Reihenfolge fest, T-007 entscheidet.
- **Ob Citras Zweit-Layer zeichnet.** Nur Header und ungenutzter Aufruf sind belegt. T-005 versucht ihn zuerst, T-007 entscheidet.
- **Ob `drawHierarchy` Metal-Inhalt liefert.** Ohne Gerät unbekannt.
- **Messwerte Tempo.** `? wartet` auf T-007.

## Autonome Entscheidungen zu diesem Plan

Protokoll: [`../autonomous-decisions.md`](../autonomous-decisions.md). Kurz:

- Zuerst Code-Prüfung, dann Prototyp. `snapshot` ist kein Live-Weg.
- App-Kopie ohne Libretro-Fork zuerst versuchen; Fork nur Benutzer-Schritt, wenn das Gerät die App-Kopie widerlegt oder das Tempo bricht.
- Citra: Zweit-Layer, sonst lebendes Fenster. Kein Neu-Bau des Frameworks.
- iPad behält Skin-Anordnung und Touch. AirPlay-Layout auf dem iPad entfällt, solange das Bild dort bleibt.
- melonDS-Cursor im Prototyp nicht allein wegen AirPlay.
- DEBUG-Messhilfe, Tempo ohne Gerät `? wartet`.
- Eigene Dateien, iOS-Targets, `TV_EXCLUDED_BASE`. Submodule unverändert.
- 2.2 und 2.1 erst nach dem Ergebnis anpassen, Roadmap in diesem Lauf nicht ändern.
- `plan-run` markiert erledigte Aufgaben mit `- [✅] (JJJJ-MM-TT)`.
