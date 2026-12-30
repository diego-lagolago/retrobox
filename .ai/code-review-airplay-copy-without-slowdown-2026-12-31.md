# Code-Review 2.4 — Vollbildkopie bremst das Spiel nicht

> **Inhalt:** Findings und Abgleich der Roadmap-Aufgabe 2.4 gegen den Umsetzungsstand, einschließlich Plan-Aufgaben T-001 bis T-005 und T-007, Abnahmekriterien, Übersetzbarkeit, Review-Entscheidungen und ungeprüfter Punkte.

**Baseline:** Commit `22f2290f967b85ab18fe76b9763784ac641ae18a` (`feat(airplay): tap presented frames for fullscreen copy`, Refs: 2.4). Geprüfte Task-Datei: `.ai/feature-tasks/airplay-copy-without-slowdown.md`. Zusätzlich Roadmap-Abnahme `.ai/roadmap.md` Abschnitt 2.4. Working Tree danach: uncommittete lokale Signatur-, Bundle- und Team-Änderungen sowie fremde Dateien; sie gehören nicht zu 2.4. Der 2.4-Produktcode in den AirPlay-Dateien, `documentation.md`, `.ai/architecture.md`, `.ai/features.md`, `.ai/manual-tasks/device-checks.md` und `Config-TV.xcconfig` entspricht `22f2290f`. Soll-Stand von `project.pbxproj`: `git show HEAD:ManicEmu/ManicEmu.xcodeproj/project.pbxproj`. Nur Plan-Aufgaben mit `- [✅]` geprüft: T-001 bis T-005 und T-007. T-006 bleibt `- [ ]` mit `? wartet` und ist kein Finding.

| ID | Kategorie | Schweregrad | Status | Kurzbeschreibung |
|----|-----------|-------------|--------|------------------|
| CR-001 | Runtime-Risiken | mittel | offen | Fernseher-`nextDrawable` ohne Present, wenn nach dem Holen Encoder oder Größe scheitert |
| CR-002 | Runtime-Risiken | mittel | offen | Dieselbe Zieltextur wird gelesen, während der nächste Spiel-Blit sie beschreibt |
| CR-003 | Runtime-Risiken | mittel | offen | `drawable.present` präsentiert, bevor der eigene Blit die Drawable-Textur fertig gelesen hat |
| CR-004 | Aufgaben-Abgleich | mittel | offen | Fernseher-`MTKView` streckt das Spielbild statt Seitenverhältnis wie die 2.3-`UIImageView` |
| CR-005 | Toter Code | niedrig | offen | `gameMetalView` im Mitschnitt wird gesetzt und geleert, aber nie gelesen |

## Abgleich der Plan-Aufgaben

Geprüft am Code in `22f2290f`, nicht am Gerät. Pfade relativ zu `ManicEmu/ManicEmu/Sources/`.

| Aufgabe | Ergebnis aus dem Code |
|---|---|
| T-001 Code-Befund erneut festziehen | Erfüllt als Leseaufgabe im späteren Code. Der alte Leser `copyMetalLayer` mit `contents` und `currentDrawable` ist aus `AirPlayPictureCopy.swift` entfernt. `LibretroCore.snapshot` bleibt ungenutzt. `MTLDrawable` wird nicht mit einer Layer-Eigenschaft angesprochen. `Dependencies/` und `Cores/Citra.framework` sind im 2.4-Commit unverändert. |
| T-002 Zeichenfläche finden, Drawable-Diebstahl nehmen | Erfüllt. `drawingSurface(in:)` nimmt `gameMetalView` als `MTKView`, sonst die erste verschachtelte `MTKView`, sonst `gameMetalView` mit `CAMetalLayer`, sonst die erste verschachtelte View mit `CAMetalLayer`, sonst `gameMetalView`. Kein Import von `metal_common.h`. `AirPlayPictureCopy.swift` enthält weder `currentDrawable` noch `nextDrawable`. Größen-Guard `> 1` für Quelle und Fläche. Citra startet den Mitschnitt nicht. `updateAirPlay` hängt `gameMetalView` nicht um. |
| T-003 Reparierten Weg 2 bauen | Teilweise. Neue Datei `AirPlayMetalFrameTap.swift` mit SPDX-Kopf, Gruppe `Business/AirPlay`, Sources der fünf iOS-Targets, Eintrag in `TV_EXCLUDED_BASE`. Ausgelieferter Nicht-Citra-Start ist `candidate = .metalLayer`. Die Kopie holt kein Spiel-`nextDrawable` und liest kein `currentDrawable`. Mithören von `-[CAMetalLayer nextDrawable]` ruft das Original und gibt das Drawable unverändert zurück. Zuordnung zuerst `CAMetalDrawable.layer`, sonst gemerkte Identität. Ohne `CAMetalLayer` Weg 1. Citra bleibt Zweit-Layer bzw. Fensterkopie. Findings CR-001 bis CR-004 gegen Fernseheranzeige, Zieltextur und den Drawable-Present-Pfad. Gerätewirkung `? wartet`. |
| T-004 DEBUG-Messhilfe | Erfüllt am Code. Erfolg und Fehlschlag getrennt. Zugeordneter Present ohne gelungenen Encode erhöht die Erfolgszahl nicht; Erfolg der Einblendung kommt erst nach dem GPU-Abschluss. Fremde Presents zählen nicht. `copyCurrentFrame` liefert für Weg 2 `nil` und ist keine Erfolgsquelle. Tippen: reparierter Weg 2, Weg 1, Weg 3. `#if DEBUG`. Kein neuer Schlüssel in `de.lproj` oder `en.lproj`. Messwerte `? wartet`. |
| T-005 1.1, 1.2, E-7, Citra nicht zurückdrehen | Erfüllt am Code. Ohne Vollbildmodus bleibt `usesCustomLayout` falsch, Skin-Anordnung. 1.2 holt das Bild ohne schwachen Controller zurück. Unter der Vollbild-Bedingung bleibt `gameMetalView` in der Spielszene. `updateNDSCursor` schaltet den melonDS-Cursor nicht allein wegen `isAirPlaying`, solange das Bild in der Spielszene liegt. `viewDidDisappear` stoppt die Sitzung und entfernt `gameMetalView` nicht. Citra versucht den Zweit-Layer, Größe unter 1 gilt als Fehlschlag, sonst Fensterkopie mit Weg 1. Bug 8 unverändert. |
| T-007 Weg festhalten, Doku | Erfüllt. `architecture.md` → AirPlay nennt Bildort iPad und den Present-Mitschnitt. `E-13` steht, `E-12` ist als abgelöst markiert und nicht gelöscht. `documentation.md` Abschnitt „AirPlay-Vollbildmodus“ trägt genau den festgelegten Vollbild-Absatz, ohne Langsamer-Satz, ohne gemessen gutes Tempo, ohne „dasselbe laufende Spielbild“. Die Absätze davor und danach sind unverändert. `features.md` sagt nicht mehr, die Kopie bremse, und behauptet kein gemessen gutes Tempo. `device-checks.md` enthält 2.4. `.ai/roadmap.md` hat der Umsetzungs-Commit nur um die Prozesszelle ergänzt; dieses Review ändert sie nicht. Messwerte bleiben `? wartet`. |

## Abgleich der Roadmap-Abnahme 2.4

| Kriterium | Ergebnis aus dem Code |
|---|---|
| DS, Azahar, PS1, PS2 und PSP im Vollbildmodus: iPad und Fernseher zeigen das laufende Spielbild, der Fernseher friert nicht ein. Beim DS trifft der Stift den Touchscreen. | iPad-Seite im Code: Bild bleibt in der Spielszene, Skin-Anordnung, Cursor nicht allein wegen AirPlay. Fernseherbild, Einfrieren und Stift `? wartet` auf T-006. CR-001 bis CR-004 betreffen die Fernseheranzeige im Code, ohne die fehlende Messung als eigenes Finding. |
| Das Tempo mit Vollbildkopie ist nicht schlechter als ohne AirPlay. | DEBUG-Messhilfe ist gebaut. Tempo `? wartet`. Kein Finding nur wegen der fehlenden Messung. |
| Der gewählte Weg steht in `architecture.md` → Entscheidungen. | `E-13` vorläufig, `E-12` abgelöst. |
| `documentation.md` sagt nicht mehr, das Spiel laufe im Vollbildmodus langsamer. | Der Langsamer-Satz fehlt. Kein Ersatzsatz über gleiches oder gemessen gutes Tempo. |

E-7 gilt: kein Umhängen von `gameMetalView`. E-12 gilt: der heutige Weg 2 mit `contents` oder `currentDrawable` ist weder Erstweg noch DEBUG-Weg 2. 2.2 und 2.1 sind nicht Teil dieses Reviews.

## Findings

### CR-001

- **Fundstelle:** `Business/AirPlay/AirPlayMetalFrameTap.swift`, `AirPlayMetalTextureView.presentLatestTexture()`, Zeilen 562–593
- **Kategorie:** Runtime-Risiken
- **Schweregrad:** mittel
- **Bezug (Task-ID):** T-003
- **Beschreibung:** Die Fernseher-View holt ihr eigenes Drawable mit `layer.nextDrawable()`. Das ist erlaubt und trifft nicht die Spiel-Layer. Scheitert danach `destination.width/height > 0` oder `makeCommandBuffer` bzw. `makeBlitCommandEncoder`, kehrt die Methode zurück, ohne `commandBuffer.present(drawable)`. Das SDK von `CAMetalLayer.nextDrawable` sagt: höchstens drei Drawables, der Aufruf blockiert, bis eines frei ist, sonst nach einer Sekunde `nil`. Drei nicht präsentierte Drawables lassen den nächsten `nextDrawable` auf dem Hauptthread warten. `handleTapSuccess` läuft auf dem Hauptthread. Libretro zeichnet dort ebenfalls. Die Kopie darf das Spiel-Drawable nicht stehlen; die Fernseher-View darf ihr eigenes nicht unveröffentlicht halten.
- **Empfehlung:** Nach erfolgreichem `nextDrawable` jedes Fehlerende so beenden, dass dasselbe Drawable präsentiert oder der Layer es zurückbekommt. Encoder nur anlegen, wenn danach sicher präsentiert wird. `waitUntilCompleted` auf dem Hauptthread bleibt verboten.
- **Abnahmekriterium:** Jeder Pfad in `presentLatestTexture()`, der nach `layer.nextDrawable()` ein Drawable hält, ruft vor dem Verlassen `present` auf diesem Drawable auf oder gibt es frei, ohne den Drawable-Pool dauerhaft zu belegen. Ein simulierter Encoder-Fehlschlag lässt den folgenden `nextDrawable` derselben Fernseher-Layer nicht am vollen Pool hängen.

### CR-002

- **Fundstelle:** `Business/AirPlay/AirPlayMetalFrameTap.swift`, `destinationTexture(matching:)`, `encodeBlit`, `latestTexture`; `Business/AirPlay/AirPlayPictureDisplay.swift`, `handleTapSuccess`; `AirPlayMetalTextureView.presentLatestTexture()`
- **Kategorie:** Runtime-Risiken
- **Schweregrad:** mittel
- **Bezug (Task-ID):** T-003
- **Beschreibung:** Es gibt eine einzige `destinationTexture`. Der Spiel-Present kopiert die Drawable-Textur dorthin. Nach dem GPU-Abschluss legt `handleTapSuccess` dieselbe Textur auf die Fernseher-View, die sie in ihr eigenes Drawable blitt. Der nächste Spiel-Present darf denselben Speicher schon beschreiben, während der Fernseher-Blit noch liest oder der Hauptthread `show` noch nicht beendet hat. `publishTextureIfCurrent` prüft nur die Generation, es gibt keinen zweiten Puffer und keine Warteschlange zwischen Spiel-Schreiben und Fernseher-Lesen. Folge am Code: mögliches Zerreißen oder ein Fernseherbild aus zwei Spielbildern. Ob das am Gerät sichtbar wird, `? wartet`. Der Plan verlangt, dass die Fernseher-View nur die eigene Textur zeichnet, nicht dass eine einzige Textur ohne Wechselpuffer auskommt.
- **Empfehlung:** Zwei Zieltexturen im Wechsel, oder die Fernseher-View eine fertige Textur halten lassen, die der nächste Spiel-Blit nicht beschreibt. Spiel-Present und Hauptthread weiter nicht mit `waitUntilCompleted` blockieren.
- **Abnahmekriterium:** Während die Fernseher-View eine Zieltextur liest, beschreibt der nächste zugeordnete Spiel-Blit eine andere Textur, oder das Lesen ist abgeschlossen, bevor dieselbe Textur erneut beschrieben wird. `latestTexture` liefert nur eine Textur, deren letzter Blit abgeschlossen ist und die nicht gleichzeitig Ziel des laufenden Spiel-Blits ist.

### CR-003

- **Fundstelle:** `Business/AirPlay/AirPlayMetalFrameTap.swift`, `handleDrawablePresent`, `blitIfGameDrawable` mit `commandBuffer == nil`, `encodeBlitOnOwnQueue`, Drawable-Hooks `present` / `presentAtTime:` / `presentAfterMinimumDuration`
- **Kategorie:** Runtime-Risiken
- **Schweregrad:** mittel
- **Bezug (Task-ID):** T-003
- **Beschreibung:** Sitzt der Hook auf `drawable.present…` und fehlt der Befehlspuffer des Kerns, encodiert der Mitschnitt den Blit auf einer eigenen Queue, ruft `commit` und kehrt zurück. Der Hook ruft danach sofort das Original-Present. Die Textur eines `CAMetalDrawable` gilt nur bis zum Present. Ohne Abschluss des eigenen Blits kann der Layer dieselbe Textur für das nächste `nextDrawable` wiederverwenden, während die GPU noch liest. Der Plan erlaubt, im Present-Ersatz nicht auf dem Hauptthread zu warten; er verlangt trotzdem, die Drawable-Textur vor dem Present zu kopieren. Der Befehlspuffer-Pfad von Libretro (`endEncoding`, dann `presentDrawable:`, dann `commit` in `metal_renderer.m`) legt den Blit auf denselben Puffer und ist davon nicht betroffen. PS2, Vulkan und andere Kerne können `drawable.present` nutzen; welcher Selektor dort läuft, ist ohne Lauf unbelegt. T-003 hängt beide Familien.
- **Empfehlung:** Im Drawable-Present-Pfad den eigenen Befehlspuffer committen und auf dessen Abschluss warten, aber nicht auf dem Hauptthread, zum Beispiel mit einem Wait auf der Kopier-Queue oder einem Present erst nach `addCompletedHandler`, ohne den Spiel-Thread mit `waitUntilCompleted` auf Main zu legen. Den Original-Present des Spiels nicht ein zweites Mal selbst auslösen.
- **Abnahmekriterium:** Wenn der Mitschnitt über `drawable.present` ohne Kern-Befehlspuffer kopiert, beginnt das Original-Present erst, nachdem der eigene Blit die Quelltextur fertig gelesen hat. Der Hauptthread wartet dabei nicht. Der Befehlspuffer-Pfad bleibt: Blit auf demselben Puffer, danach Original-`presentDrawable…`.

### CR-004

- **Fundstelle:** `Business/AirPlay/AirPlayMetalFrameTap.swift`, `AirPlayMetalTextureView.configure` und `presentLatestTexture`; `Business/AirPlay/AirPlayPictureDisplay.swift`, `imageView.contentMode = .scaleAspectFit` gegenüber `showTextureView`
- **Kategorie:** Aufgaben-Abgleich
- **Schweregrad:** mittel
- **Bezug (Task-ID):** T-003, T-007
- **Beschreibung:** Weg 1 und der Sitzungsrückfall zeigen weiter die `UIImageView` mit `scaleAspectFit`. Der ausgelieferte Mitschnitt setzt eine `MTKView` kantenfüllend in denselben Container. `presentLatestTexture` setzt `drawableSize` auf die Pixelgröße der Spieltextur. `UIView`/`CALayer` strecken dieses Drawable auf die Fernseherfläche (`scaleToFill` bzw. Standard-`contentsGravity`). Ein 4:3-Spielbild auf einem 16:9-Fernseher wird in die Breite gezogen. 2.3 hat dasselbe Spielbild mit `scaleAspectFit` und schwarzem Rand gezeigt. 2.2 (Anordnung vom iPad) ist nicht Teil von 2.4; das Seitenverhältnis eines einzelnen kopierten Bildes ist es. `documentation.md` nennt weiter die Skalierung im Spielmenü.
- **Empfehlung:** Die Fernseher-`MTKView` so legen oder zeichnen, dass das kopierte Bild dasselbe Seitenverhältnis behält wie die bisherige `UIImageView` mit `scaleAspectFit`, mit schwarzem Rand. 2.2 nicht vorziehen. `gameMetalView` nicht umhängen.
- **Abnahmekriterium:** Im ausgelieferten Mitschnitt erscheint ein Spielbild, dessen Seitenverhältnis vom Fernseher abweicht, unverzerrt und mittig, mit Rand. Dieselbe Sitzung auf Weg 1 behält `scaleAspectFit`. Die View bleibt kantenfüllend im Container oder der Rand entsteht in der View.

### CR-005

- **Fundstelle:** `Business/AirPlay/AirPlayMetalFrameTap.swift`, `gameMetalView`, Zeilen 26, 97, 123
- **Kategorie:** Toter Code
- **Schweregrad:** niedrig
- **Bezug (Task-ID):** T-003
- **Beschreibung:** `arm(layer:metalView:)` speichert die `MTKView` in `gameMetalView`. `disarm()` setzt sie auf `nil`. Gelesen wird die Eigenschaft nirgends. `framebufferOnly` der View läuft über `framebufferView`. Der ungelesene Speicher täuscht eine Nutzung der Spiel-`MTKView` vor, die der Mitschnitt nicht hat.
- **Empfehlung:** `gameMetalView` entfernen. `arm` braucht die View weiter nur für `applyFramebufferOnly`.
- **Abnahmekriterium:** `AirPlayMetalFrameTap` enthält kein Feld `gameMetalView`. `arm(layer:metalView:)` setzt `framebufferOnly` weiter auf Layer und, falls übergeben, auf der `MTKView`.

## Prüfbereiche

1. **Sicherheit:** Keine neuen Eingaben aus dem Netz, keine Secrets, keine neue Abhängigkeit. DEBUG-Protokoll nur Zahlen. Prozessweite Hooks sind Laufzeitrisiko, kein Rechteproblem.
2. **Runtime-Risiken:** CR-001 bis CR-003. Start und Stopp: `arm` bei derselben Layer bleibt scharf; `disarm` setzt `framebufferOnly` zurück; wiederholtes `updateAirPlay` mit derselben Quelle ruft `applyCurrentPath` und startet den Mitschnitt nicht doppelt. `NSLock` schützt Mitschnitt-Zustand; Erfolg, Fehlschlag und Rückfall gehen per `DispatchQueue.main.async`. `waitUntilCompleted` fehlt im Mitschnitt. Fallback nach dem ersten Spiel-Present plus 30 weitere ohne erfolgreichen Encode. Größe der Fläche `> 1`, sonst Weg 1 in dieser Sitzung.
3. **Toter Code:** CR-005. Der heutige `copyMetalLayer`-Zweig ist entfernt, nicht tot liegengelassen. `addLibretroView` bleibt ohne Aufrufer, wie nach 2.3.
4. **Duplizierung:** Drei Befehlspuffer-Hooks und drei Drawable-Hooks wiederholen dasselbe Muster. Für die kleinen Selektoren kein eigenes Finding.
5. **Bad Practices:** Eigene Datei, englische Kommentare, SPDX. Swizzle siehe Entscheidungen: auf diesem Mac trifft der Befehlspuffer-Hook die Superklasse `_MTLCommandBuffer`; das ist der prozessweite Metal-Present und kein eigenes Finding, solange jeder Ersatz das Original ruft.
6. **Lesbarkeit:** Namen `AirPlayMetalFrameTap` und `AirPlayMetalTextureView` passen. `publishTextureIfCurrent` veröffentlicht die Textur nicht, sie gibt nur zurück, ob die Generation noch gilt; CR-002 hängt an der einen Zieltextur, nicht am Namen.
7. **Fehlerbehandlung:** Fehlgeschlagener Blit zählt und behält das letzte Fernseherbild. Hook nicht setzbar: `arm` liefert `false`, Sitzung Weg 1. CR-001 ist der unbehandelte Fehler nach Fernseher-`nextDrawable`. Leere `catch`-Blöcke gibt es nicht.
8. **Performance:** Kein `asImage()` je Bild auf dem Mitschnitt-Weg. Ob das Tempo hält, `? wartet`. CR-002 kann Fernseher- und Spielarbeit an derselben Textur koppeln.
9. **Testabdeckung:** Tests sind im Projekt ausgesetzt, kein Test-Target. Kein Finding.
10. **Aufgaben-Abgleich:** T-001, T-002, T-004, T-005 und T-007 sind am Code bzw. in der Doku umgesetzt. T-003 hat CR-001 bis CR-004. T-006 fehlt absichtlich. Citra und Bug 8 unverändert. 2.2 und 2.1 nicht verlangt.

## Übersetzbarkeit

Die App wurde nicht gebaut. Statische Prüfung:

- `AirPlayMetalFrameTap.swift` steht in HEAD-`project.pbxproj` als Dateieintrag, in Gruppe `AirPlay` und in Sources von `ManicEmuDebug`, `ManicEmuRelease`, `ManicEmuSideload`, `ManicEmuSideloadWithWatch`, `ManicEmuSimulator`. `ManicEmuTV` und `ManicEmuTVSideload` enthalten die Datei nicht. `TV_EXCLUDED_BASE` nennt `AirPlayMetalFrameTap.swift`.
- Die Datei importiert Metal, MetalKit, ObjectiveC, QuartzCore und UIKit. Auf tvOS wird sie über `EXCLUDED_SOURCE_FILE_NAMES` nicht gebaut. `PlayViewController`-Anschlüsse bleiben hinter `#if !os(tvOS)`.
- Selektoren als `NSSelectorFromString`: `nextDrawable`, `presentDrawable:`, `presentDrawable:atTime:`, `presentDrawable:afterMinimumDuration:`, `present`, `presentAtTime:`, `presentAfterMinimumDuration:`. Das sind die öffentlichen SDK-Selektoren.
- `CAMetalDrawable.layer` und `.texture` sind im iOS-SDK dieses Macs öffentlich. `MTLDrawable` wird nicht nach `layer` gefragt.
- `#if DEBUG` umschließt Overlay, Tippen und `cycleDebugPath`. Citra-Aufrufe bleiben `#if !SIMULATOR && !os(tvOS)`.
- `class_getInstanceMethod`, `method_setImplementation`, `imp_implementationWithBlock`, `object_getClass` sind öffentliche Runtime.
- Übersetzungsrisiko der Änderung: mittel, weil die Laufzeitklassen von Befehlspuffer und Drawable erst im gebauten iOS-Lauf feststehen. Offenes Risiko unabhängig vom Compiler: CR-001 bis CR-004 und die Gerätewirkung.

## Entscheidungen dieses Reviews

Maßstab: `project-autonomy.md`, Plan 2.4, E-7, E-12, E-13, Roadmap-Abnahme 2.4.

- **T-006 und fehlende Messung nicht als Finding.** T-006 ist `- [ ]` mit `? wartet`. Fernseherbild, Einfrieren, Stift und Tempo stehen unter Ungeprüft.
- **Tests und fehlender App-Build nicht als Finding.** `AGENTS.md` setzt Tests aus. Die Übersetzbarkeit ist statisch geprüft.
- **Citra-Absturz Bug 8 nicht als Finding.** Der Citra-Code aus 2.3 ist nicht zurückgedreht. Citra startet den Mitschnitt nicht.
- **2.2 und 2.1 nicht verlangt.** CR-004 betrifft nur das Seitenverhältnis der einen kopierten Textur, nicht die iPad-Anordnung auf dem Fernseher.
- **Kopie stiehlt kein Spiel-`nextDrawable` und liest kein `currentDrawable`.** Mithören von `nextDrawable` gibt das Original-Drawable zurück. Die Fernseher-View ruft `nextDrawable` nur auf ihrer eigenen `CAMetalLayer`. Kein Finding dazu. CR-001 ist das fehlende Present dieses eigenen Drawables.
- **Geerbter Befehlspuffer-Swizzle kein Finding.** Auf diesem Mac ist die Laufzeitklasse `AGXG16XFamilyCommandBuffer`; `presentDrawable:` gehört `_MTLCommandBuffer`. `class_getInstanceMethod` plus `method_setImplementation` ändert die Superklasse. Der Plan verlangt prozessweite Hooks und Filter auf die Spiel-Layer. Jeder Ersatz ruft das Original. `CAMetalLayer.nextDrawable` und die drei `CAMetalDrawable.present…` gehören auf diesem Mac der jeweiligen Klasse selbst. Verworfen: CR nur wegen des geerbten Swizzles, ohne Bruch fremder Presents im Code. iOS-Klassen bleiben Ungeprüft.
- **Fremde Metal-Presents und die Fernseher-`MTKView`.** Ohne gemerkte Spiel-Layer oder bei anderer Layer folgt nur das Original, kein Blit. Die Fernseher-View präsentiert über `commandBuffer.present(drawable)` auf ihrer Layer. Kein Finding, dass der Hook die Fernseher-Presents absichtlich auf die Spiel-Layer legt. Ob iOS dieselben Klassen trifft, Ungeprüft.
- **Working Tree:** Signatur, Bundle und Team gehören nicht zu 2.4. Maßgeblich ist `22f2290f`.
- **`documentation.md` und `features.md`:** Langsamer-Satz und Brems-Satz sind weg, gemessen gutes Tempo wird nicht behauptet. Kein Finding.
- **Größe 0 der Zeichenfläche:** `startMetalTapIfPossible` liefert `false`, die Sitzung fällt auf Weg 1. `updateAirPlay` legt vorher das Layout. Kein Finding nur deshalb, analog zur Citra-Größe aus 2.3 nach dem dortigen Fix. Ob der erste Aufruf die Fläche noch ohne Größe trifft, Ungeprüft.

## Prioritäten

1. CR-001 — Fernseher-Drawable nach `nextDrawable` immer präsentieren oder freigeben
2. CR-003 — Drawable-Present erst nach abgeschlossenem eigenen Blit
3. CR-002 — Zieltextur nicht gleichzeitig schreiben und auf dem Fernseher lesen
4. CR-004 — Seitenverhältnis der Fernseher-`MTKView` wie `scaleAspectFit`
5. CR-005 — ungelesenes `gameMetalView` entfernen

## Ungeprüft

- Kein Build der App, keine Typprüfung durch den Compiler, kein Lauf auf Simulator oder iOS-Gerät. Eine Metal-Laufzeitprobe lief nur auf diesem Mac (Befehlspuffer- und Drawable-Klassen, Swizzle der Superklasse).
- Laufzeitklasse von `MTLCommandBuffer` und `CAMetalDrawable` auf iPhone/iPad, und ob dieselben Present-Selektoren dort Objective-C-Methoden sind.
- Ob PS2, PCSX2, MoltenVK/Vulkan, Vita und PSP-Renderer über `presentDrawable:` oder über `drawable.present` zeigen.
- Ob `PCSX2MetalView` und `Vita3KMetalView` zur Laufzeit `CAMetalLayer` tragen.
- Ob der Fernseher jedes Bild neu zeigt und nicht einfriert. T-006.
- Tempo mit und ohne Vollbildkopie. T-006.
- DS-Stift, 1.1-Spiegelung und 1.2-Wechsel am Gerät nach 2.4.
- Ob der erste `updateAirPlay` die Zeichenfläche noch mit Größe `≤ 1` sieht und die Sitzung deshalb auf Weg 1 bleibt.
- Ob `MTKView.currentDrawable` intern `nextDrawable` holt. Die reparierte Kopie ruft die Eigenschaft nicht auf.
- Tests: ausgesetzt, kein Test-Target.
- Working Tree enthält fremde uncommittete Änderungen außerhalb des 2.4-Codes; die wurden nicht als 2.4-Stand gewertet.
