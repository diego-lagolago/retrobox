# 2.4 Vollbildkopie bremst das Spiel nicht

> **Inhalt:** Plan für Roadmap 2.4: die AirPlay-Vollbildkopie so umbauen, dass der Fernseher jedes Bild neu zeigt, ohne `nextDrawable` zu stehlen und ohne das Spiel stärker zu bremsen als nötig; DEBUG-Messhilfe, Doku und Geräteprüfung.

## Kontext & Ziel

Roadmap [`../roadmap.md`](../roadmap.md) → „2.4 Vollbildkopie bremst das Spiel nicht“. Größe M, deshalb dieser Plan. 2.3 ist funktional abgenommen. Der ausgelieferte Code steht auf Weg 1 (`asImage()`). 2.2 und 2.1 hängen an 2.4 und bleiben in der Roadmap unverändert.

**Soll (Benutzer, 2026-12-31):** Im Vollbildmodus bleibt das Spielbild auf iPad und Fernseher. Der Fernseher zeigt jedes Bild neu und friert nicht ein. Das Tempo ist nicht schlechter als ohne die Kopie. DS, Azahar, PS1, PS2 und PSP erfüllen das. Beim DS trifft der Stift den Touchscreen. Der gewählte Weg steht in [`../architecture.md`](../architecture.md) → Entscheidungen. `documentation.md` sagt nicht mehr, das Spiel laufe im Vollbildmodus langsamer.

**Auftrag der Roadmap, hier umgesetzt:** Zuerst eine Aufnahme, die bei Weg 2 jedes Bild neu liest. Den ausgelieferten Weg erst danach von Weg 1 umstellen. Ein Libretro-Fork bleibt Benutzer-Schritt, falls die App das laufende Bild nicht selbst lesen kann. E-12: den Code nicht auf den heutigen Weg 2 umstellen. Ein reparierter Weg 2 darf ausgeliefert werden, wenn dieser Plan begründet, dass er jedes Bild neu lesen soll. Gerätebestätigung bleibt `? wartet`. Weg 1 als ausgelieferter Stand kann das Tempo-Soll nicht erfüllen; deshalb wird der reparierte Weg der Code-Stand.

**Abgrenzung:** 2.2, 2.1, 3.1, 4.1, 4.2 und 5.1 beginnen nicht. Citra-Absturz bei AirPlay ist Bug 8 und wird nicht behoben, nur FYI. Der Fehler am oberen 3DS-Bildschirm gehört nicht zu AirPlay. Citra-Framework nicht neu bauen. Citra darf erwähnt werden, soweit der bestehende Kopieweg nach der Änderung nicht bricht; der Citra-Absturz ist kein Abnahmekriterium von 2.4. 1.1, 1.2 und E-7 bleiben. Submodule nur lesen. Forks legt nur der Benutzer an. Apple TV hat keine AirPlay-Szene. Tests sind ausgesetzt. Normen bleiben unverändert. `.ai/roadmap.md` ändert dieser Plan nicht.

Pfade im Code relativ zu `ManicEmu/ManicEmu/Sources/`, außer wo anders angegeben.

**plan-run ohne Gerät:** T-001 bis T-006 und die Code-Seite von T-007 sind ohne Gerät abschließbar. Ob der Fernseher jedes Bild neu zeigt und ob das Tempo hält, entscheidet nicht plan-run. T-006 bleibt `- [ ]` mit `? wartet` und blockiert T-007 und die Prozesskette nicht. Ungemessene Fernseherwirkung und Tempo schreibt die Doku nicht als bestätigt.

## Analyse vor der Umsetzung

1. **Auswirkung auf das Projekt:** `Business/AirPlay/AirPlayPictureCopy.swift`, `AirPlayPictureDisplay.swift`, `AirPlayCopyMetrics.swift`, Anschluss `PlayViewController.updateAirPlay` / `startAirPlayPictureCopyIfPossible` unverändert in der Bedingung. Eine neue Datei `AirPlayMetalFrameTap.swift` unter `Business/AirPlay/` für den Present-Mitschnitt. Neue Swift-Datei in den fünf iOS-Targets und in `Config-TV.xcconfig` → `TV_EXCLUDED_BASE`. Keine neuen gespeicherten Daten, keine neue Abhängigkeit, Submodule unverändert. Citra-Zweit-Layer bleibt. `gameMetalView` bleibt in der Spielszene.
2. **Risiken im Betrieb:** Die eine `gameMetalView` darf nicht in zwei Fenstern liegen. `LibretroCore.snapshot` pausiert. Der heutige Weg 2 friert ein. `MTKView.currentDrawable` und `CAMetalLayer.nextDrawable` können dem Spiel ein Drawable nehmen; `nextDrawable` blockiert, bis eines frei ist, Standard höchstens drei Drawables. `framebufferOnly` ist auf iOS standardmäßig `YES`; ein Blit von der Drawable-Textur braucht `NO`. Der Present-Hook hängt an öffentlichen Metal-Selektoren, deren Laufzeitklasse erst beim Bauen sichtbar ist. Fehlt der Hook oder die `CAMetalLayer`, fällt die Sitzung auf Weg 1 zurück und bremst wieder. Citra bei AirPlay stürzt weiter ab (Bug 8). Ohne Gerät bleiben laufendes Fernseherbild und Tempo offen. 1.2 ruft `updateAirPlay` wiederholt auf; Start und Stopp der Kopie müssen das vertragen.
3. **Was Anwender wissen müssen:** Im Vollbildmodus bleibt das Spiel auf dem iPad sichtbar und bedienbar. Der Fernseher soll jedes Bild neu zeigen. Ob Tempo und Fernseherbild halten, ist nach dem Code unbestätigt. Keine neue Einstellung. Kein unumkehrbarer Schritt. Die Anleitung behauptet nach der Code-Änderung nicht mehr, das Spiel laufe im Vollbildmodus langsamer, und schreibt das Tempo nicht als gemessen gut.

## Begriffe & Systeme

- **AirPlay:** Verbindung eines Fernsehers oder anderen externen Bildschirms mit dem iPhone oder iPad. In diesem Plan gleichbedeutend mit „externer Bildschirm verbunden“.
- **Vollbildmodus:** Einstellung „AirPlay-Vollbildmodus“ (`Settings.airPlay`, Oberfläche `AirPlayTitle`). Voreinstellung an.
- **Spiegelung:** Vollbildmodus aus. Der Fernseher zeigt dasselbe wie das Gerät, einschließlich Skin und Tasten. Unverändert 1.1.
- **Spielbild / `gameMetalView`:** Die eine Ansicht, die der Kern zeichnet. Libretro: `CocoaView.view` aus `LibretroCore.start`, darin je nach Treiber `MetalView`, `MetalLayerView` oder eine `GLKView`. Citra: die iPad-`MTKView`. PS2: `PCSX2MetalView`. Vita: `PSVMetalView`. E-7: diese View bleibt in jedem Modus in der Spielszene.
- **Zeichenfläche:** Die View, deren Layer das laufende Spielbild trägt. Nicht immer `gameMetalView` selbst und nicht immer eine `MTKView`.
- **Weg 1:** `asImage()` der Zeichenfläche, intern `drawHierarchy(in:afterScreenUpdates: false)`. Ausgeliefert seit 2.3. Zeigt ein laufendes Bild, bremst bei DS.
- **Weg 2, heute:** Lesen von `layer.contents` als `CGImage` oder von `MTKView.currentDrawable?.texture`. Zeigt zuerst ein Bild und friert dann ein. Wird nicht ausgeliefert.
- **Weg 2, repariert:** Present-Mitschnitt der gefundenen `CAMetalLayer`. Der Kern behält sein `nextDrawable`. Die App kopiert die Drawable-Textur vor dem Present in eine eigene Textur und zeigt diese auf dem Fernseher. Ausgelieferter Code-Stand nach diesem Plan.
- **Weg 3:** `snapshotView(afterScreenUpdates: false)`. Am Gerät schwarz. Scheidet aus.
- **Weg 4 / 5:** Citra-Zweit-Layer und Citra-Fensterkopie. Unverändert. Kein Abnahmekriterium von 2.4.
- **Present-Mitschnitt / Frame-Tap:** App-seitiges Mithören von `presentDrawable:` auf Befehlspuffern, deren Drawable zur gefundenen Spiel-`CAMetalLayer` gehört. Kein Fork, keine Änderung unter `Dependencies/`.
- **`nextDrawable`:** `CAMetalLayer.nextDrawable`. Holt das nächste freie Drawable. Die Kopie darf das nicht aufrufen.
- **`currentDrawable`:** `MTKView.currentDrawable`. Laut SDK „The drawable to be used for the current frame“, aktualisiert am Ende von `-draw`. Ob der Getter bei `nil` selbst `nextDrawable` holt, steht nicht im Header. Der heutige Weg 2 liest die Eigenschaft trotzdem. Die reparierte Kopie liest sie nicht.
- **`framebufferOnly`:** `CAMetalLayer.framebufferOnly` und `MTKView.framebufferOnly`. Standard `YES`. Dann darf die Textur nur als Bildziel dienen, nicht als Blit-Quelle und nicht für `getBytes`.
- **Libretro-`snapshot`:** `LibretroCore.snapshot`. Pausiert in `ui_cocoatouch.m` und ist kein Live-Weg.
- **Azahar:** 3DS-Kern über Libretro (`Game.isAzahar3DS`, `defaultCore == 1`). Gleicher Bildweg wie andere Libretro-Spiele.
- **Citra:** 3DS-Kern `defaultCore == 0`, kein Libretro. Framework bleibt. Bug 8.
- **DEBUG-Messhilfe:** Nur in Builds mit `DEBUG`. Zahlen-Einblendung. Unterscheidet erfolgreiche Kopien und fehlgeschlagene Versuche. Kein Anwendertext.
- **Vollbild-Bedingung:** `PurchaseManager.isMember && Settings.defalut.airPlay && ExternalSceneDelegate.isAirPlaying`.
- **Fork:** Eigenes Git-Repository eines Submoduls im Konto des Benutzers. Nur der Benutzer legt ihn an.
- **Tempo:** Ob das Spiel mit laufender Kopie sichtbar langsamer, ruckelnder oder mit höherer Eingabeverzögerung läuft als ohne Kopie. Gemessen am Gerät.
- **`? wartet`:** Gerätebefund, den der Agent nicht selbst erhebt. Gilt nicht als bestätigt.

## Befund aus dem Code

Gelesen am 2026-12-31 für diesen Plan. Keine Geräteprüfung in diesem Lauf. Messung des Benutzers vom selben Tag, Schema `ManicEmuDebug`: Weg 1 zeigt bei PS1, PS2, PSP, DS und Azahar ein laufendes Bild und bremst bei DS (erste Werte 25–26 Kopien je Sekunde, 19–21 ms). Weg 2 zeigt zuerst ein Bild und friert dann ein, für dieselben Systeme. Weg 3 ist schwarz. Azahar läuft bei AirPlay. Ohne Vollbildmodus spiegeln die geprüften Emulatoren.

### Heutiger Bildweg, belegt

`PlayViewController.updateAirPlay` lässt `gameMetalView` unter der Vollbild-Bedingung in der Spielszene und ruft `startAirPlayPictureCopyIfPossible`. Die Sitzung `AirPlayPictureSession` legt eine `UIImageView` ins Fernseherfenster und startet `AirPlayPictureCopy`. Takt ist `CADisplayLink` auf dem Hauptthread. `copy.candidate` startet bei `.asImage`. `stop()` setzt den Kandidaten zurück auf Weg 1.

`AirPlayPictureCopy.tick` ruft immer `onCopyAttempt` auf, auch wenn `copyCurrentFrame()` `nil` liefert. `onFrame` läuft nur bei einem Bild. `AirPlayPictureDisplay` setzt `imageView.image` nur in `onFrame`. Schlägt die Kopie fehl, bleibt das letzte Bild auf dem Fernseher stehen. `AirPlayCopyMetrics.recordCopy` zählt jeden Versuch. Die Einblendung zeigt Kopien je Sekunde, letzte Dauer und Wegnummer. Deshalb können hohe Zahlen und 0 ms neben einem eingefrorenen Bild stehen. Das erklärt die zurückgezogene DS-Lesung von Weg 2.

`drawingSurface(in:)` nimmt `gameMetalView`, wenn sie selbst `MTKView` ist, sonst die erste verschachtelte `MTKView`, sonst `gameMetalView`. Eine `UIView` mit `CAMetalLayer`, die keine `MTKView` ist, wird nicht als eigene Fläche erkannt.

Weg 1 ruft `surface.asImage()` auf. `UIView.asImage()` zeichnet mit `drawHierarchy`. Das pausiert das Spiel nicht und liefert am Gerät ein laufendes Bild. Die 19–21 ms bei DS sind der CPU-Umweg über ein `UIImage`.

Weg 3 baut eine `snapshotView` und ruft erneut `asImage()`. Am Gerät schwarz.

### Flächensuche je Kern, belegt

**Libretro Metal.** `gameMetalView = vc.view` ist die Wurzel von `CocoaView`, keine `MTKView`. `metal_init` setzt `APPLE_VIEW_TYPE_METAL`. `setViewType:` legt `MetalView` als Unteransicht der Wurzel an, Kanten an die Wurzel. `MetalView` ist Unterklasse von `MTKView` (`metal_common.h`). `paused = YES`, `enableSetNeedsDisplay = NO`. `drawInMTKView:` ist leer. Der Metal-Treiber zeichnet nicht über den `MTKView`-Zeichentakt, sondern über `Context` und `CAMetalLayer.nextDrawable` in `metal_renderer.m`. Die heutige Suche findet diese `MetalView` als erste `MTKView`. E-12s Satz, die übliche Libretro-Fläche sei keine `MTKView`, trifft auf den Metal-Treiber so nicht zu. `setVideoMode:` castet `_renderView` fest auf `MetalView`; das ist nur für den Metal-Typ gültig.

**Libretro Vulkan.** `cocoa_vk_ctx.m` setzt `APPLE_VIEW_TYPE_VULKAN`. `setViewType:` legt `MetalLayerView` an: `UIView` mit `layerClass` `CAMetalLayer`, Unteransicht der Wurzel. Die heutige Suche findet keine `MTKView` und fällt auf `gameMetalView` zurück, deren Layer keine `CAMetalLayer` ist. Weg 2 findet die Vulkan-Fläche heute nicht.

**Libretro OpenGL ES.** `cocoa_gl_ctx.m` setzt `APPLE_VIEW_TYPE_OPENGL_ES` und legt eine `GLKView` an. Keine `CAMetalLayer`. PSP darf den Renderer wählen: `ExtraKey.pspRenderer`, `0` auto, `1` vulkan, `2` opengl (`PlayViewController`, Zweig `gameType == .psp`). Welcher Treiber bei auto und bei PS1, DS und Azahar wirklich läuft, steht nicht als Messung in diesem Plan. Die Flächensuche muss alle drei Libretro-Typen finden.

**PS2.** `PS2EmulatorBridge.makeGameView()` gibt `PCSX2MetalView` zurück. Header `Cores/PCSX2.framework/Headers/PCSX2Core.h`: `PCSX2MetalView` ist `UIView`, Kommentar „CAMetalLayer-backed view PCSX2 renders into“. Keine `MTKView`. `layerClass` und Swift-`layer`-Typ stehen nicht im Header. Framework-Binärcode wird nicht geraten. Laufzeitprüfung: `gameMetalView.layer as? CAMetalLayer`.

**Vita, nicht in der 2.4-Abnahme, gleicher Kopieweg.** `Vita3KMetalView` ist laut Header `UIView`, Kommentar „CAMetalLayer-backed view“. `PSVMetalView` ist Unterklasse davon. Dieselbe Laufzeitprüfung.

**Citra.** `updateCitra3DSViews` legt eine `MTKView` an. Eigene Wege 4 und 5. `drawingSurface` trifft die `MTKView`, weil `gameMetalView` selbst `MTKView` ist.

### Einfrieren von Weg 2, Code-Befund

`copyMetalLayer(from:)`:

1. Liest `layer.contents` und nimmt es nur, wenn es ein `CGImage` ist. Eine live präsentierende `CAMetalLayer` legt das Bild nicht als `CGImage` in `contents`. Dieser Zweig liefert im laufenden Spiel in der Regel `nil`.
2. Ist der Layer eine `CAMetalLayer`, liest er `contents` erneut. Dasselbe Ergebnis.
3. Nur wenn die View eine `MTKView` ist, liest er `metalView.currentDrawable?.texture` und ruft `getBytes`, sofern `storageMode != .private`.

Folgen, getrennt nach Fläche:

- **PS2, und Libretro ohne gefundene `MTKView`:** Schritt 3 läuft nicht. Weg 2 liefert `nil`. Der Fernseher behält das letzte Bild. Nach einem DEBUG-Wechsel von Weg 1 ist das oft das letzte Weg-1-Bild und wirkt wie „erstes Bild, dann eingefroren“. Ob Weg 2 ohne vorherigen Weg 1 schwarz bleibt, ist ohne Gerät ungemessen. Der Code allein erklärt das Stehenbleiben.
- **Libretro Metal und Citra-`MTKView`:** Schritt 3 liest `currentDrawable`. Der Metal-Treiber hält `MetalView` pausiert und zeichnet über `layer.nextDrawable`, nicht über `MTKView.draw`. `currentDrawable` ist dann oft `nil` oder gehört nicht zum zuletzt präsentierten Kernbild. Zusätzlich: `getBytes` auf einer privaten Textur unterbleibt; `framebufferOnly` bleibt auf iOS `YES`, weil `metal_renderer.m` `framebufferOnly = NO` nur unter `#ifdef OSX` setzt und `setCaptureEnabled:` die Zuweisung in `#if 0` lässt. `ui_cocoatouch.m` setzt `framebufferOnly` nicht. Standard von `CAMetalLayer` und `MTKView` ist `YES`.
- **`currentDrawable` als Diebstahl:** Der SDK-Header sagt nicht, dass der Getter `nextDrawable` aufruft. Viele `MTKView`-Fassungen tun das, wenn noch kein Drawable für den aktuellen Zug da ist. `nextDrawable` blockiert, bis ein Drawable frei ist. Der Layer hält standardmäßig zwei bis drei Drawables. Ein gestohlenes, nie präsentiertes Drawable kann den Kern nach wenigen Bildern anhalten. Das iPad-Bild fröre dann mit ein. Gemessen ist: der Fernseher friert, Weg 1 auf dem iPad weiterläuft. Deshalb ist `currentDrawable` ein belegtes Risiko und ein verbotener Aufruf der reparierten Kopie, nicht die allein bewiesene Einfrier-Ursache für jedes System.
- **Erstes sichtbares Weg-2-Bild:** Entweder ein einmal gelungenes `contents`/`CGImage`, ein einmal lesbares Drawable, oder das stehengebliebene Bild von Weg 1 nach dem DEBUG-Wechsel. Der Plan braucht die genaue Erstquelle nicht, weil der heutige Weg 2 unabhängig davon kein Folgebild liefert.

`CAMetalLayer` veröffentlicht kein `presentedDrawable` auf iOS. Nach `present` gehört das Drawable wieder dem Layer. Ohne Mitschnitt des Present gibt es keine öffentliche Textur des gerade gezeigten Bildes, außer über `nextDrawable` oder `currentDrawable`. Beide sind für die Kopie verboten.

### Drawable-Diebstahl und Tempo von Weg 1

Weg 1 stiehlt kein Drawable. Er ist am Gerät der einzige gemessene Live-Weg und bei DS zu langsam für das Soll. `drawHierarchy` je Bild auf dem Hauptthread ist der teure Teil.

Weg 3 scheidet aus.

`LibretroCore.snapshot` pausiert (`ui_cocoatouch.m`, `snapshot:`). Kein Live-Weg. Unverändert.

### App-Weg ohne Fork

Ohne Fork kann die App das laufende Metal-Bild lesen, ohne selbst `nextDrawable` zu holen: den Present des Kerns mithören, die bereits geholte Drawable-Textur vor dem Present in eine eigene Textur blitten, den Present unverändert an den Kern zurückgeben. Dafür `framebufferOnly = NO` auf der Spiel-`CAMetalLayer`, gemerkt und beim Stopp zurückgesetzt. `contents` als `CGImage` bleibt der erste billige Versuch, falls ein Layer das doch setzt.

MoltenVK und PCSX2/Vita präsentieren nicht über den Libretro-Metal-Treiber. Ein Hook nur in `metal.m` bräuchte einen Fork und träfe PS2 und Vita nicht. Der App-Hook sitzt an `presentDrawable:` und filtert auf die gefundene Spiel-`CAMetalLayer`.

OpenGL-`GLKView` und eine PS2/Vita-View, deren Layer zur Laufzeit keine `CAMetalLayer` ist: Present-Mitschnitt unmöglich. Dann Weg 1 für diese Sitzung, damit der Fernseher weiter jedes Bild von Weg 1 bekommt. Tempo dieser Sitzung `? wartet`. Das ist Rückfall, nicht der ausgelieferte Erstweg für Metal.

Ein Fork ist nach diesem Befund nicht der erste Schritt. Er wird Benutzer-Schritt nur, wenn T-003 den Present-Hook mit öffentlichen Selektoren nicht setzen kann oder die Geräteprüfung zeigt, dass der reparierte Weg kein laufendes Fernseherbild liefert. Diesen Fork legt der Agent nicht an.

### Weitere belegte Stellen

- `addPictureCopyView` setzt die Kopien-View auf die Kanten des Containers. Eine Fernseher-`MTKView` für den reparierten Weg nutzt denselben Anschluss.
- `viewDidDisappear` stoppt die Sitzung und entfernt `gameMetalView` nicht.
- 1.2 ruft `updateAirPlay` wiederholt. Dieselbe Quelle startet die Sitzung nicht neu, ruft aber `applyCurrentPath` erneut.
- `PlayViewController.swift` baut auch für Apple TV. AirPlay-Dateien stehen in `TV_EXCLUDED_BASE`. Neue iOS-Datei ebenso. Anschlüsse in `PlayViewController.swift` bleiben hinter `#if !os(tvOS)`.
- Citra-Aufrufe bleiben hinter `#if !SIMULATOR && !os(tvOS)`.
- `ManicEmuDebug` setzt `DEBUG`.
- `Bridging-Header.h` importiert `LibretroCore.h` und `MetalToyView.h`, nicht `metal_common.h`. Die Flächensuche bleibt bei `MTKView`, `CAMetalLayer` und Unteransichten, ohne privaten Libretro-Header.

## Festgelegter technischer Weg

**Ausgelieferter Code-Stand nach T-003:** reparierter Weg 2, Present-Mitschnitt. Weg 1 bleibt im selben Bau als DEBUG-Weg und als Sitzungsrückfall ohne `CAMetalLayer`. Der heutige einfrierende Weg 2 wird nicht ausgeliefert. Weg 3 bleibt DEBUG-only und ist kein Vollbildweg.

Begründung gegen E-12 und den Auftrag: E-12 verbietet den heutigen Weg 2. Der reparierte Weg soll jedes Bild neu lesen, weil der Mitschnitt an jedem `presentDrawable:` der Spiel-`CAMetalLayer` hängt. Gerätebestätigung bleibt `? wartet`. Weg 1 als ausgelieferter Stand ließe 2.4 das Tempo-Soll verfehlen.

Ablauf einer Metal-Sitzung:

1. Zeichenfläche suchen, siehe T-002.
2. `framebufferOnly` der Spiel-`CAMetalLayer` merken und auf `false` setzen.
3. Present-Mitschnitt starten. Die Kopie ruft weder `nextDrawable` noch `currentDrawable` auf und präsentiert das Spiel-Drawable nicht selbst.
4. Bei `presentDrawable:` eines Drawables dieser Layer: vor dem Original-Present die Drawable-Textur in eine eigene Textur gleicher Größe und gleichen Formats blitten, auf demselben Befehlspuffer, ohne `waitUntilCompleted` auf dem Hauptthread. Schlägt der Blit fehl, Original-Present trotzdem ausführen, Kopie als Fehlschlag zählen, letztes Fernseherbild behalten.
5. Fernseher: eigene `MTKView` in `addPictureCopyView`. Sie zeichnet nur die eigene Textur in ihr eigenes Drawable. Sie liegt nicht in der Spielszene. `gameMetalView` bleibt unbewegt.
6. Stopp bei Vollbild aus, Trennen, Spielende: Mitschnitt lösen, `framebufferOnly` zurücksetzen, Fernseher-View entfernen.

`CADisplayLink` bleibt für Weg 1, Weg 3 und den DEBUG-Zähler. Der reparierte Weg braucht ihn nicht als Bildquelle.

Öffentliche Selektoren: `-[CAMetalLayer nextDrawable]` nur mithören, falls der Hook das Drawable der Layer zuordnen muss, und dabei das Original aufrufen und dessen Ergebnis unverändert zurückgeben, niemals ein zweites Mal `nextDrawable` für die Kopie. `presentDrawable:` auf der Laufzeitklasse eines `MTLCommandBuffer`. Die konkrete Klasse holt T-003 über `MTLCreateSystemDefaultDevice()?.makeCommandQueue()?.makeCommandBuffer()` und hängt den Hook nur, wenn `presentDrawable:` dort eine Objective-C-Methode ist. Scheitert das, T-003 den Orchestrator-Hinweis „Fork oder anderer App-Hook“ in diesen Plan unter „Während des Baus definieren“ schreiben, Weg 1 als Sitzungsrückfall lassen, iPad-Bild nach E-7 halten, keinen Fork anlegen.

## Relevante Normen

- [`../../AGENTS.md`](../../AGENTS.md) — Analyse, Git, Sprache; Tests ausgesetzt, Prüfung am Gerät
- [`../standards/project-autonomy.md`](../standards/project-autonomy.md)
- [`../standards/project-code-style.md`](../standards/project-code-style.md) — eigene Dateien, in Originaldateien nur Anschlüsse
- [`../standards/project-localization.md`](../standards/project-localization.md) — keine neuen Oberflächentexte; Messhilfe ist DEBUG-only
- [`../standards/feature-docs.md`](../standards/feature-docs.md)
- [`../standards/definition-of-done.md`](../standards/definition-of-done.md)
- [`../standards/task-tracking.md`](../standards/task-tracking.md)
- [`../standards/security-and-errors.md`](../standards/security-and-errors.md)
- [`../standards/brand.md`](../standards/brand.md) — keine neue Bedienoberfläche für Anwender
- [`../architecture.md`](../architecture.md) → AirPlay, Neue Dateien, Submodule ändern, E-7, E-9 bis E-12
- [`../features.md`](../features.md), [`../bugs.md`](../bugs.md) → Bug 8 nur Abgrenzung, [`../../documentation.md`](../../documentation.md)
- [`../manual-tasks/device-checks.md`](../manual-tasks/device-checks.md)
- [`../autonomous-decisions.md`](../autonomous-decisions.md)

## Globale Abhängigkeiten

- 2.3 ist im Code. 1.1 nicht zurückdrehen: ohne Vollbildmodus bleibt die Skin-Anordnung, der Fernseher spiegelt.
- 1.2 nicht zurückdrehen: Bild unabhängig vom schwachen Controller zurückholen, Delegate-Reihenfolge, Schalter beobachten, Hintergrund, Szenen-Anmeldung.
- E-7 gilt. `gameMetalView` nicht umhängen.
- E-12 gilt: heutigen Weg 2 nicht ausliefern.
- Geräteprüfungen 1.1, 1.2 und 2.3 bleiben fällig und unabhängig.
- 2.2 und 2.1 bleiben unverändert.
- Submodule unverändert. Fork nur durch den Benutzer, und nur wenn T-003 oder T-006 ihn verlangt.
- Bug 8 bleibt offen und außerhalb dieses Plans.

## Aufgaben-Markierung

Offene Aufgaben bleiben `- [ ]`. `plan-run` markiert eine erledigte Aufgabe als `- [✅] (JJJJ-MM-TT)` gemäß [`../standards/task-tracking.md`](../standards/task-tracking.md). Das Format `- [x]` gilt in diesem Projekt nicht. Task-IDs bleiben unverändert.

Messwerte und Gerätebefunde, die ohne Gerät fehlen, stehen in den Aufgaben als `? wartet`. Sie gelten nicht als erledigt, nur weil der Code gelesen wurde.

T-006 ist eine Geräteaufgabe. `plan-run` lässt sie `- [ ]` mit `? wartet` und geht zu T-007 weiter. T-006 wird erst `- [✅]`, wenn der Benutzer die Messung bestätigt. Fehlt nur die Geräteprüfung, läuft die Kette nach `project-autonomy.md` weiter.

## Aufgaben

### T-001: Code-Befund zu Weg 2, Fläche, Drawable und Weg 1 erneut festziehen

- [ ] Beschreibung: Vor jeder Verhaltensänderung die Stellen in „Befund aus dem Code“ am aktuellen Quelltext erneut lesen: `AirPlayPictureCopy.swift` (`drawingSurface`, `copyMetalLayer`, `currentDrawable`, `onCopyAttempt`/`onFrame`), `AirPlayPictureDisplay.swift`, `AirPlayCopyMetrics.swift`, `AirPlayViewController.addPictureCopyView`, `PlayViewController.updateAirPlay` und `startAirPlayPictureCopyIfPossible`, Libretro-Start `gameMetalView = vc.view`, `updatePCSX2View` / `updatePSVView`, `Dependencies/Libretro/ui/drivers/ui_cocoatouch.m` (`MetalView`, `MetalLayerView`, `setViewType`), `gfx/common/metal_common.h`, `gfx/drivers/metal.m` (`drawInMTKView`, `paused`), `gfx/common/metal/metal_renderer.m` (`framebufferOnly`, `nextDrawable`, `presentDrawable`), `cocoa_vk_ctx.m`, `cocoa_gl_ctx.m`, `UIView.asImage()`, `PCSX2Core.h` `PCSX2MetalView`, `Vita3KCore.h` `Vita3KMetalView`, PSP-Rendererwahl, `LibretroCore.snapshot` / `ui_cocoatouch.m` `snapshot:`, SDK `MTKView.h` `currentDrawable`, SDK `CAMetalLayer.h` `nextDrawable` und `framebufferOnly`, `TV_EXCLUDED_BASE`, die fünf iOS-Targets. Weicht der Code vom Befund ab, den Befund in diesem Plan ersetzen und den weiteren Weg daran ausrichten. Kein Produktverhalten ändern. Submodule nur lesen. Framework-Binärcode nicht raten.
- Abhängigkeiten: keine
- Abnahmekriterium: Jede der genannten Stellen ist im Umsetzungsstand gelesen. Jede Abweichung steht in diesem Plan unter „Befund aus dem Code“, mit Datei und Aussage. Es gibt keinen Satz, der den heutigen Weg 2 als Live-Weg behandelt, `snapshot` als pausefreie Live-Kopie behandelt, `currentDrawable` als bewiesene alleinige Einfrier-Ursache ohne Codebeleg behandelt oder PS2/Vita-`layerClass` als gelesenen Binärbefund ausgibt.

### T-002: Zeichenfläche finden und Drawable-Diebstahl aus der Kopie nehmen

- [ ] Beschreibung: In `AirPlayPictureCopy.swift` die Flächensuche ersetzen. Reihenfolge: ist `gameMetalView` selbst `MTKView`, diese View; sonst die erste verschachtelte `MTKView`; sonst wenn `gameMetalView.layer` eine `CAMetalLayer` ist, `gameMetalView`; sonst die erste verschachtelte Unteransicht, deren `layer` eine `CAMetalLayer` ist; sonst `gameMetalView`. Kein Import von `metal_common.h`. `copyMetalLayer` und jeder neue Kopieweg rufen `nextDrawable` und `currentDrawable` nicht auf. `LibretroCore.snapshot` bleibt ungenutzt. Größen-Guard `> 1` für Quelle und Fläche bleibt. Citra-`MTKView` bleibt über denselben Suchweg findbar; Citra-Sitzung startet den Present-Mitschnitt nicht, solange Weg 4 läuft. Weg 5 bleibt die Fensterkopie mit Weg 1, unverändert im Citra-Zweig. `PlayViewController.updateAirPlay` hängt `gameMetalView` weiter nicht um. Noch keinen ausgelieferten Weg umstellen; T-003 setzt den Erstweg.
- Abhängigkeiten: T-001
- Abnahmekriterium: Die Suche findet eine verschachtelte `MetalView`, eine verschachtelte View mit `CAMetalLayer` und eine `gameMetalView`, deren Layer `CAMetalLayer` ist. `AirPlayPictureCopy.swift` enthält keinen Aufruf von `currentDrawable` und keinen Aufruf von `nextDrawable`. `Dependencies/` ist unverändert. `gameMetalView` wird nicht umgehängt.

### T-003: Reparierten Weg 2 bauen und als Code-Stand ausliefern

- [ ] Beschreibung: Neue Datei `Business/AirPlay/AirPlayMetalFrameTap.swift`, Kopfzeile `// SPDX-License-Identifier: AGPL-3.0-or-later`, Kommentare Englisch. Eintrag in `project.pbxproj` als Dateieintrag, Gruppe `Business/AirPlay`, Sources der fünf iOS-Targets `ManicEmuDebug`, `ManicEmuRelease`, `ManicEmuSideload`, `ManicEmuSideloadWithWatch`, `ManicEmuSimulator`. Dateiname an `TV_EXCLUDED_BASE` anhängen. Lokale Signierungszeilen nicht anfassen. Die Datei startet und stoppt den Present-Mitschnitt für genau eine Spiel-`CAMetalLayer`, merkt und setzt `framebufferOnly`, blittet vor dem Original-Present in eine eigene Textur, ruft für die Kopie kein `nextDrawable` und kein `currentDrawable` auf, präsentiert das Spiel-Drawable nicht selbst, blockiert den Hauptthread nicht mit `waitUntilCompleted`. Hook nur an öffentlichen Selektoren; Laufzeitklasse des Befehlspuffers wie oben ermitteln; Hook nur wenn die Selektoren Objective-C-Methoden sind; Filter auf die gemerkte Layer, damit fremde Metal-Views unberührt bleiben. `AirPlayPictureCopy` bzw. die Sitzung nutzt für den ausgelieferten Nicht-Citra-Weg diesen Mitschnitt, sobald die gefundene Fläche eine `CAMetalLayer` hat. `AirPlayPictureDisplay` zeigt die eigene Textur auf einer eigenen Fernseher-`MTKView` über `addPictureCopyView`. Ohne `CAMetalLayer` in dieser Sitzung Weg 1 (`asImage()` der gefundenen Fläche) als Rückfall, damit OpenGL und eine Nicht-Metal-View weiter ein Bild liefern. Citra bleibt Weg 4, sonst Weg 5 mit Weg 1. `copy.candidate` für Release und Sideload ist der reparierte Weg 2, nicht der heutige `metalLayer`-Zweig. Der heutige Zweig mit `currentDrawable` kommt nicht zurück. Wiederholtes `updateAirPlay` startet den Mitschnitt nicht doppelt und lässt `gameMetalView` in der Spielszene. Stopp löst den Hook und setzt `framebufferOnly` zurück. E-7 bleibt. Kann der Hook im Code nicht gesetzt werden: Rückfall Weg 1 für Metal-Sitzungen, iPad behält das Bild, in diesem Plan unter „Während des Baus definieren“ den Satz „Present-Hook im Code nicht setzbar, Fork Benutzer-Schritt, Orchestrator `⏸ wartet`“ eintragen, keinen Fork anlegen, `.gitmodules` nicht ändern. `documentation.md` in T-007 trotzdem so ziehen, dass der Langsamer-Satz nur entfällt, wenn der ausgelieferte Metal-Weg der reparierte Weg ist und der Code Weg 1 nicht mehr als Regelweg behauptet.
- Abhängigkeiten: T-002
- Abnahmekriterium, Code: Der ausgelieferte Nicht-Citra-Weg ist der Present-Mitschnitt, sobald eine `CAMetalLayer` gefunden ist. Der Code enthält keinen Aufruf, mit dem die Kopie `nextDrawable` oder `currentDrawable` holt. Der heutige `copyMetalLayer`-Zweig mit `currentDrawable` ist nicht der ausgelieferte Weg. Ohne `CAMetalLayer` nutzt die Sitzung Weg 1. Citra startet weiter den Zweit-Layer bzw. die Fensterkopie. `AirPlayMetalFrameTap.swift` steht in den fünf iOS-Targets und in `TV_EXCLUDED_BASE`. `gameMetalView` wird nicht umgehängt. `Dependencies/` und `Cores/Citra.framework` sind unverändert. Ist der Hook im Code nicht setzbar, steht der Satz dazu in diesem Plan und der Code fällt auf Weg 1 zurück, ohne Fork.
- Abnahmekriterium, Gerät: `? wartet` auf T-006. Fernseher zeigt jedes Bild neu, friert nicht ein.

### T-004: DEBUG-Messhilfe unterscheidet Erfolg und Fehlschlag

- [ ] Beschreibung: In `AirPlayCopyMetrics.swift` und den Aufrufern, nur `#if DEBUG`: erfolgreiche Kopien und fehlgeschlagene Versuche getrennt zählen. `onCopyAttempt` ohne Bild zählt als Fehlschlag, nicht als Kopie. Ein Present ohne gelungenen Blit zählt als Fehlschlag. Die Einblendung zeigt nur Zahlen: erfolgreiche Kopien je Sekunde, fehlgeschlagene Versuche je Sekunde, Dauer der letzten erfolgreichen Kopie in Millisekunden oder `0` wenn keine gelang, Wegnummer. Fehlgeschlagene Versuche dürfen die Erfolgszahl nicht erhöhen. `Log.debug` schreibt dieselben Zahlen, keine Secrets. Tippen wechselt in `ManicEmuDebug` weiter den Weg: reparierter Weg 2, Weg 1, Weg 3; Citra weiter 4 und 5. Wegnummer des reparierten Wegs bleibt `2`. Release und Sideload ohne Einblendung, ohne Umschalter, ohne Speicherung in Realm. Kein Anwendertext, keine Übersetzung. Die Einblendung bleibt oben links auf der Spielansicht, Tippen bleibt der Umschalter. Nach dem Wechsel auf den reparierten Weg darf ein stehengebliebenes Weg-1-Bild nicht als laufender Weg 2 gelten: die Erfolgszahl bleibt bei fehlendem neuem Bild bei 0.
- Abhängigkeiten: T-003
- Abnahmekriterium, Code: In `ManicEmuDebug` zeigt die Einblendung Erfolg und Fehlschlag getrennt. Ein `nil`-Ergebnis von `copyCurrentFrame` erhöht die Erfolgszahl nicht. `Log.debug` unterscheidet Erfolg und Fehlschlag. In nicht-DEBUG-Builds erscheint keine neue Einblendung. Kein neuer Schlüssel in `de.lproj` oder `en.lproj`.
- Abnahmekriterium, Gerät: `? wartet` auf T-006. Die eigentlichen Messwerte.

### T-005: 1.1, 1.2, E-7 und Citra-Kopieweg nicht zurückdrehen

- [ ] Beschreibung: Nach T-002 bis T-004 am Code prüfen: ohne Vollbildmodus gilt weiter die 1.1-Spiegelung; 1.2 holt das Bild ohne schwachen Controller zurück; unter der Vollbild-Bedingung bleibt `gameMetalView` in der Spielszene; `updateNDSCursor` schaltet den melonDS-Cursor nicht allein wegen `isAirPlaying`, solange das Bild auf dem iPad liegt; `viewDidDisappear` entfernt `gameMetalView` nicht; Citra versucht weiter den Zweit-Layer und fällt bei gescheitertem Anlegen auf die Fensterkopie; Bug 8 wird nicht „behoben“. Kein Produktverhalten über 2.4 hinaus ändern.
- Abhängigkeiten: T-004
- Abnahmekriterium: Die genannten Stellen erfüllen 1.1, 1.2, E-7 und den Citra-Code aus 2.3 weiter. Es gibt keinen Umzug von `gameMetalView` auf den Fernseher. Bug 8 ist unverändert offen.

### T-006: Geräteprüfung und Tempo-Messung

- [ ] Beschreibung: Nach T-003 bis T-005 die Anleitung nach `.ai/manual-tasks/device-checks.md` schreiben, sobald T-007 die Doku zieht; bis zur Messung bleiben die Ergebnisse `? wartet`. Der Agent misst nicht selbst. Ohne Gerät gilt diese Aufgabe nicht als bestätigt. `plan-run` lässt T-006 `- [ ]` und `? wartet` und setzt T-007 fort. Schema `ManicEmuDebug`. iPad, AirPlay zum Fernseher, Stift. Systeme der Abnahme: ein DS-Spiel (melonDS, `defaultCore == 0`), ein 3DS-Spiel mit Azahar, je ein Spiel für PS1, PS2 und PSP. Citra nur beobachten, Absturz bleibt Bug 8 und ist kein Fehlschlag von 2.4. Zuerst den ausgelieferten reparierten Weg 2 prüfen, ohne Umschalten. Die Messhilfe muss Erfolg und Fehlschlag zeigen.
- Abhängigkeiten: T-005
- Abnahmekriterium: `? wartet` bis der Benutzer misst. Danach: DS, Azahar, PS1, PS2 und PSP im Vollbildmodus, iPad und Fernseher zeigen das laufende Spielbild, der Fernseher friert nicht ein. Beim DS trifft der Stift den Touchscreen. Das Tempo mit Vollbildkopie ist nicht schlechter als ohne AirPlay, notiert je geprüftem System. Fehlt das Gerät, bleibt die Aufgabe `- [ ]` und `? wartet`. Der übrige Plan darf die Code-Seite von T-007 trotzdem ausführen, ohne Messwerte zu erfinden.

Geräteprüfung 2.4, zur späteren Übernahme nach `device-checks.md`. Jeder Schritt, soweit nicht anders gesagt: iPad nicht schwarz, beide DS- bzw. 3DS-Bildschirme auf dem iPad sichtbar. Vollbildmodus in der Voreinstellung an. Schema `ManicEmuDebug`.

1. Vollbildmodus an. DS-Spiel starten, AirPlay verbinden. iPad zeigt Skin und beide Bildschirme. Stift trifft den Touchscreen. `? wartet`: Fernseher zeigt jedes Bild neu und friert nicht ein. Ausgelieferter Weg, ohne Umschalten. Messhilfe: Erfolgszahl folgt dem laufenden Bild, Fehlschläge stehen getrennt.
2. Tempo ohne AirPlay: dasselbe DS-Spiel etwa 30 Sekunden spielen, gefühlt flüssig ja/nein notieren. `? wartet`.
3. Tempo mit Vollbild und Kopie: dasselbe Spiel, dieselben 30 Sekunden. Vergleich zu Schritt 2 notieren. Zahlen der Messhilfe notieren. `? wartet`.
4. Schritte 1 bis 3 mit Azahar, PS1, PS2 und PSP wiederholen. `? wartet`: laufendes Fernseherbild, kein Einfrieren, Tempo.
5. In derselben gebauten App die DEBUG-Einblendung antippen, Weg 1, dann Weg 3, dann zurück auf den ausgelieferten Weg. `? wartet`: Weg 1 weiter laufend, Weg 3 schwarz oder unverändert unbrauchbar, ausgelieferter Weg danach wieder jedes Bild neu. Kein neuer Bau.
6. Vollbildmodus aus, AirPlay verbunden, DS-Spiel: Fernseher spiegelt das iPad wie 1.1. `? wartet`.
7. Verbinden, Trennen, Hintergrund wie 1.2, Vollbild an: iPad bleibt mit Bild, kein schwarzer Spielbereich. `? wartet`: Fernseher nach dem erneuten Verbinden, Bild läuft weiter.
8. Citra bei AirPlay nur als FYI: Absturz bleibt Bug 8, kein Abnahmekriterium von 2.4.

### T-007: Weg festhalten, Doku, Geräteabschnitt 2.4

- [ ] Beschreibung: `.ai/architecture.md` → AirPlay auf den 2.4-Stand bringen: Bild bleibt auf dem iPad, ausgelieferter Nicht-Citra-Weg ist der reparierte Present-Mitschnitt, heutiger Weg 2 und Weg 3 sind kein Vollbildweg, `snapshot` ist kein Live-Weg, Weg 1 bleibt DEBUG und Rückfall ohne `CAMetalLayer`. Überholte Sätze ersetzen, keine Chronik. Unter Entscheidungen die nächste freie Kennung ergänzen. Zum Zeitpunkt dieses Plans ist `E-12` die letzte Kennung; die neue Kennung ist `E-13`. `E-12` bekommt den Vermerk `**Abgelöst JJJJ-MM-TT durch E-13**` und bleibt stehen, wird nicht gelöscht. `E-13` Inhalt: reparierter Weg 2 als Code-Stand, Grund aus dem Code-Befund und E-12, verworfen heutiger Weg 2, Weg 1 als Dauerweg, Weg 3, sofortiger Fork, `currentDrawable`/`nextDrawable` in der Kopie. Vorläufig kennzeichnen, solange T-006 `? wartet`: ausgeliefert ist der reparierte Weg, Gerätewerte zu laufendem Fernseherbild und Tempo fehlen. Citra bleibt bei E-9, soweit 2.4 Citra nicht umstellt; Bug 8 bleibt. `.ai/features.md`: den Satz, die Kopie bremse das Spiel, ersetzen. Neuer Ist-Stand: Im Vollbildmodus bleibt das Spiel auf dem iPad sichtbar und bedienbar. Der Fernseher erhält eine Kopie. Nicht schreiben, das Tempo sei gemessen gut. Nicht schreiben, der Fernseher sei am Gerät als jedes Bild neu bestätigt, solange T-006 fehlt. `documentation.md` Abschnitt „AirPlay-Vollbildmodus“ als Neueinrichtung, festgelegter Wortlaut nach der Code-Änderung, genau diese Sätze im Vollbild-Absatz, der heute den Langsamer-Satz trägt:

  „Mit eingeschaltetem Vollbildmodus bleibt das Spiel auf dem iPhone oder iPad sichtbar. Finger und Stift treffen den Touchscreen weiter auf dem Gerät. Bei DS und 3DS sind beide Bildschirme auf dem Gerät sichtbar. Der Fernseher zeigt das Spielbild. Skalierung und, bei zwei Bildschirmen, das Layout wählen Sie im Spielmenü; sie gelten für den Vollbildmodus.“

  Den Satz „Das Spiel läuft dabei langsamer als ohne diese Übertragung.“ entfernen, sobald T-003 den reparierten Weg als Code-Stand setzt. Nicht ersetzen durch einen Satz, das Tempo sei gleich oder gemessen gut. „dasselbe laufende Spielbild“ nicht stehen lassen, solange T-006 den neuen Weg nicht bestätigt hat. Keine Code-Namen, keine Upgrade-Sätze. Ist der Present-Hook im Code nicht setzbar und bleibt Weg 1 der ausgelieferte Metal-Weg, den Langsamer-Satz stehen lassen und den Orchestrator-Hinweis auf `⏸ wartet` in diesem Plan belassen. In `device-checks.md` den Abschnitt „2.4 Vollbildkopie bremst das Spiel nicht“ mit den Schritten aus T-006 anlegen. Abschnitt 2.3 unverändert lassen, außer ein Satz dort widerspricht dem neuen ausgelieferten Weg; dann nur diesen Satz an den Code-Stand anpassen, ohne Messwerte zu erfinden. 1.1- und 1.2-Abschnitte nur ändern, wenn ein Satz nach 2.4 falsch wäre. `.ai/roadmap.md` in dieser Aufgabe nicht ändern. `.ai/autonomous-decisions.md` in dieser Aufgabe nicht ändern.
- Abhängigkeiten: T-003, T-004, T-005. T-006 liefert die Messwerte; solange T-006 `? wartet`, schreibt T-007 den vorläufigen Stand und erfindet keine Messwerte. T-006 blockiert T-007 nicht.
- Abnahmekriterium: `architecture.md` → AirPlay nennt den Bildort auf dem iPad und den reparierten Present-Mitschnitt als Code-Stand. `E-13` steht unter Entscheidungen, `E-12` ist als abgelöst markiert und nicht gelöscht, keine schon vergebene Kennung ist überschrieben. `documentation.md` enthält den festgelegten Vollbild-Absatz ohne den Langsamer-Satz, sofern der reparierte Weg der Code-Stand ist, und behauptet kein gemessen gutes Tempo. `features.md` sagt nicht mehr, die Kopie bremse das Spiel, und behauptet kein gemessen gutes Tempo. `device-checks.md` enthält die Schritte 2.4. `.ai/roadmap.md` ist unverändert. Solange T-006 `? wartet`, bleiben Messwerte und die Gerätebestätigung `? wartet`.

## Nach 2.4

Diesen Abschnitt ändert T-007 nicht in der Roadmap. Nur Hinweis für den Orchestrator:

- **2.2** legt die iPad-Anordnung auf den Vollbildweg, nachdem 2.4 ein laufendes Fernseherbild trägt. Gerätebestätigung von 2.4 bleibt `? wartet`.
- **2.1** betrifft die Auflösung der Quelle oder eine schärfere Aufnahme, nach 2.4. Sie darf ein laufendes Bild und das Tempo nicht verlieren.
- **Benutzer:** Fork nur, wenn der Present-Hook im Code scheitert oder T-006 zeigt, dass der reparierte Weg kein laufendes Fernseherbild liefert. Bug 8 bleibt eigene Arbeit.

## Während des Baus definieren

- **Laufzeitklasse von `MTLCommandBuffer` und Ob `presentDrawable:` dort hookbar ist.** Ohne gebauten Lauf nicht sichtbar. T-003 ermittelt die Klasse über einen eigenen Befehlspuffer und hängt den Hook nur bei Objective-C-Methode. Scheitert das, gilt der Rückfall und der Orchestrator-Hinweis in T-003.
- **Ob `PCSX2MetalView` und `Vita3KMetalView` zur Laufzeit `CAMetalLayer` tragen.** Header-Kommentar ja, `layerClass` ungelesen. T-002 prüft `layer as? CAMetalLayer`. Ist die Antwort nein, greift der Weg-1-Rückfall für diese Sitzung.
- **Welcher Libretro-Videotreiber bei PS1, DS, Azahar und PSP-auto läuft.** Die Suche deckt Metal, Vulkan und OpenGL ES ab. Der einzelne Treiber muss vor dem Code nicht feststehen.
- **Ob `MTKView.currentDrawable` intern `nextDrawable` holt.** Header unbelegt. Die reparierte Kopie ruft die Eigenschaft nicht auf. Keine Entscheidung während des Baus nötig.
- **Gerätebefunde Fernseherbild, Einfrieren, Tempo, DS-Stift.** `? wartet` auf T-006.

## Autonome Entscheidungen zu diesem Plan

Protokoll durch den Orchestrator, nicht in dieser Datei und nicht in `.ai/autonomous-decisions.md`. Kurz:

- Zuerst Code-Prüfung, dann Umbau. Heutigen Weg 2 nicht ausliefern.
- Ausgelieferter Code-Stand ist der reparierte Weg 2, Present-Mitschnitt, damit 2.4 das Tempo-Soll überhaupt anstreben kann. Gerätebestätigung `? wartet`.
- Flächensuche über `MTKView` und `CAMetalLayer`, einschließlich Unteransichten.
- Kopie ruft `nextDrawable` und `currentDrawable` nicht auf.
- Weg 1 bleibt DEBUG und Sitzungsrückfall ohne `CAMetalLayer`.
- Eine neue Datei `AirPlayMetalFrameTap.swift`, iOS-Targets, `TV_EXCLUDED_BASE`.
- DEBUG-Messhilfe trennt Erfolg und Fehlschlag.
- Citra und Bug 8 unverändert. 1.1, 1.2, E-7 bleiben.
- Fork nicht jetzt verlangen. Benutzer-Schritt nur bei gescheitertem Hook oder gescheiterter Geräteprüfung.
- `documentation.md` verliert den Langsamer-Satz, sobald der reparierte Weg Code-Stand ist, und behauptet kein gemessen gutes Tempo.
- `E-13` löst `E-12` ab. `E-12` bleibt stehen.
- T-006 bleibt Geräteaufgabe `? wartet` und blockiert plan-run nicht.
- `plan-run` markiert erledigte Aufgaben mit `- [✅] (JJJJ-MM-TT)`.
- `.ai/roadmap.md` bleibt unverändert.
